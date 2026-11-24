package application

import (
	"context"
	"encoding/json"
	"errors"
	"fmt"
	"time"

	"github.com/unsa-semester-2026-b/gps-erp-micro-business/backend/internal/domain"
)

type POSUseCase struct {
	merchants domain.MerchantRepo
	products  domain.ProductRepo
	customers domain.CustomerRepo
	shifts    domain.ShiftRepo
	sales     domain.SaleRepo
	audits    domain.AuditRepo
	baas      domain.LigoBaaSClient
	verifier  domain.WebhookVerifier
	hub       domain.EventHub
}

func NewPOSUseCase(
	merchants domain.MerchantRepo,
	products domain.ProductRepo,
	customers domain.CustomerRepo,
	shifts domain.ShiftRepo,
	sales domain.SaleRepo,
	audits domain.AuditRepo,
	baas domain.LigoBaaSClient,
	verifier domain.WebhookVerifier,
	hub domain.EventHub,
) *POSUseCase {
	return &POSUseCase{
		merchants: merchants,
		products:  products,
		customers: customers,
		shifts:    shifts,
		sales:     sales,
		audits:    audits,
		baas:      baas,
		verifier:  verifier,
		hub:       hub,
	}
}

type SaleItemInput struct {
	ProductID string `json:"product_id"`
	Quantity  int    `json:"quantity"`
}

type CreateSaleInput struct {
	IdempotencyKey string               `json:"idempotency_key"`
	Method         domain.PaymentMethod `json:"method"`
	AmountCents    int64                `json:"amount_cents"`
	CustomerID     string               `json:"customer_id,omitempty"`
	OfflineQueued  bool                 `json:"offline_queued,omitempty"`
	Items          []SaleItemInput      `json:"items,omitempty"`
}

func (uc *POSUseCase) CreateSale(ctx context.Context, claims domain.AuthClaims, in CreateSaleInput) (domain.Sale, error) {
	if in.IdempotencyKey != "" {
		if existing, err := uc.sales.GetByIdempotencyKey(ctx, claims.MerchantID, in.IdempotencyKey); err == nil {
			return existing, nil
		}
	} else {
		in.IdempotencyKey = newID("idem")
	}

	shift, err := uc.shifts.GetOpenByMerchant(ctx, claims.MerchantID)
	if err != nil {
		return domain.Sale{}, domain.ErrNoOpenShift
	}

	var totalCents int64
	var saleItems []domain.SaleItem
	var updatedProducts []domain.Product

	if len(in.Items) > 0 {
		for _, itemIn := range in.Items {
			prod, err := uc.products.GetByID(ctx, claims.MerchantID, itemIn.ProductID)
			if err != nil {
				return domain.Sale{}, err
			}
			if err := prod.Deduct(itemIn.Quantity); err != nil {
				return domain.Sale{}, err
			}
			sub := prod.PriceCents * int64(itemIn.Quantity)
			totalCents += sub
			saleItems = append(saleItems, domain.SaleItem{
				ProductID:      prod.ID,
				ProductName:    prod.Name,
				Quantity:       itemIn.Quantity,
				UnitPriceCents: prod.PriceCents,
				SubtotalCents:  sub,
			})
			prod.UpdatedAt = time.Now().UTC()
			updatedProducts = append(updatedProducts, prod)
		}
	} else {
		totalCents = in.AmountCents
	}

	if totalCents <= 0 {
		return domain.Sale{}, fmt.Errorf("%w: el monto de la venta debe ser mayor a 0", domain.ErrValidation)
	}

	now := time.Now().UTC()
	sale := domain.Sale{
		ID:             newID("sal"),
		MerchantID:     claims.MerchantID,
		ShiftID:        shift.ID,
		OperatorID:     claims.UserID,
		CustomerID:     in.CustomerID,
		IdempotencyKey: in.IdempotencyKey,
		TotalCents:     totalCents,
		Method:         in.Method,
		OfflineQueued:  in.OfflineQueued,
		CreatedAt:      now,
		Items:          saleItems,
	}

	switch in.Method {
	case domain.MethodCash:
		sale.Status = domain.SalePaid
		sale.PaidAt = &now
	case domain.MethodFiado:
		if in.CustomerID == "" {
			return domain.Sale{}, fmt.Errorf("%w: seleccione un cliente para venta al fiado", domain.ErrValidation)
		}
		cust, err := uc.customers.GetByID(ctx, claims.MerchantID, in.CustomerID)
		if err != nil {
			return domain.Sale{}, err
		}
		if err := cust.AddDebt(totalCents); err != nil {
			return domain.Sale{}, err
		}
		cust.UpdatedAt = now
		if err := uc.customers.Update(ctx, cust); err != nil {
			return domain.Sale{}, err
		}
		sale.Status = domain.SalePaid
		sale.PaidAt = &now
	case domain.MethodQRDynamic:
		m, err := uc.merchants.GetByID(ctx, claims.MerchantID)
		if err != nil {
			return domain.Sale{}, err
		}
		qrRes, err := uc.baas.CreateDynamicQR(ctx, m.SegregatedCCI, sale.ID, totalCents)
		if err != nil {
			return domain.Sale{}, err
		}
		sale.Status = domain.SalePending
		sale.QRTransactionID = qrRes.TransactionID
		sale.QRPayload = qrRes.Payload
	default:
		return domain.Sale{}, fmt.Errorf("%w: método de pago no soportado", domain.ErrValidation)
	}

	for _, p := range updatedProducts {
		if err := uc.products.Update(ctx, p); err != nil {
			return domain.Sale{}, err
		}
	}

	if err := uc.sales.Create(ctx, sale); err != nil {
		return domain.Sale{}, err
	}

	if sale.Status == domain.SalePaid {
		uc.checkAndNotifyRUS(ctx, claims.MerchantID)
	}

	return sale, nil
}

type LigoWebhookPayload struct {
	TransactionID string `json:"transaction_id"`
	Status        string `json:"status"`
	AmountCents   int64  `json:"amount_cents"`
	PayerWallet   string `json:"payer_wallet"`
	Timestamp     string `json:"timestamp"`
}

func (uc *POSUseCase) ProcessLigoWebhook(ctx context.Context, rawBody []byte, signatureHeader string) (domain.Sale, error) {
	if !uc.verifier.VerifySignature(rawBody, signatureHeader) {
		var partial LigoWebhookPayload
		_ = json.Unmarshal(rawBody, &partial)
		if sale, err := uc.sales.GetByQRTransactionID(ctx, partial.TransactionID); err == nil {
			_ = uc.audits.Log(ctx, domain.AuditEvent{
				ID:         newID("aud"),
				MerchantID: sale.MerchantID,
				ActorID:    "WEBHOOK_GUARD",
				ActorRole:  domain.RoleOwner,
				Action:     "FRAUD_ATTEMPT_BLOCKED",
				Details:    fmt.Sprintf("Firma HMAC inválida bloqueada para tx %s (posible yapazo)", partial.TransactionID),
				CreatedAt:  time.Now().UTC(),
			})
			uc.hub.Broadcast(sale.MerchantID, domain.RealtimeEvent{
				Type:       "PAYMENT_FRAUD_BLOCKED",
				MerchantID: sale.MerchantID,
				Payload: map[string]any{
					"sale_id":        sale.ID,
					"transaction_id": sale.QRTransactionID,
					"reason":         "Firma criptográfica HMAC inválida (posible captura falsa / yapazo)",
				},
			})
		}
		return domain.Sale{}, domain.ErrInvalidSignature
	}

	var payload LigoWebhookPayload
	if err := json.Unmarshal(rawBody, &payload); err != nil {
		return domain.Sale{}, fmt.Errorf("%w: payload JSON inválido", domain.ErrValidation)
	}

	sale, err := uc.sales.GetByQRTransactionID(ctx, payload.TransactionID)
	if err != nil {
		return domain.Sale{}, err
	}

	// Idempotent check: if already paid, return cleanly without double crediting.
	if sale.Status == domain.SalePaid {
		return sale, nil
	}
	if payload.Status != "PAID" || payload.AmountCents != sale.TotalCents {
		return domain.Sale{}, fmt.Errorf("%w: monto o estado del webhook no coincide con la venta", domain.ErrValidation)
	}

	paidAt := time.Now().UTC()
	if err := uc.sales.MarkPaid(ctx, sale.ID, paidAt); err != nil {
		return domain.Sale{}, err
	}
	sale.Status = domain.SalePaid
	sale.PaidAt = &paidAt

	if _, err := uc.merchants.UpdateBalance(ctx, sale.MerchantID, sale.TotalCents); err != nil {
		return domain.Sale{}, err
	}

	_ = uc.audits.Log(ctx, domain.AuditEvent{
		ID:         newID("aud"),
		MerchantID: sale.MerchantID,
		ActorID:    "LIGO_WEBHOOK",
		ActorRole:  domain.RoleOwner,
		Action:     "QR_PAYMENT_CONFIRMED",
		Details:    fmt.Sprintf("Pago QR %s confirmado por S/ %.2f (%s)", sale.QRTransactionID, float64(sale.TotalCents)/100.0, payload.PayerWallet),
		CreatedAt:  paidAt,
	})

	uc.hub.Broadcast(sale.MerchantID, domain.RealtimeEvent{
		Type:       "PAYMENT_CONFIRMED",
		MerchantID: sale.MerchantID,
		Payload: map[string]any{
			"sale_id":        sale.ID,
			"transaction_id": sale.QRTransactionID,
			"amount_cents":   sale.TotalCents,
			"payer_wallet":   payload.PayerWallet,
			"paid_at":        paidAt,
		},
	})

	uc.checkAndNotifyRUS(ctx, sale.MerchantID)
	return sale, nil
}

func (uc *POSUseCase) ListCurrentShiftSales(ctx context.Context, claims domain.AuthClaims) ([]domain.Sale, error) {
	shift, err := uc.shifts.GetOpenByMerchant(ctx, claims.MerchantID)
	if err != nil {
		if errors.Is(err, domain.ErrNoOpenShift) || errors.Is(err, domain.ErrNotFound) {
			return []domain.Sale{}, nil
		}
		return nil, err
	}
	return uc.sales.ListByShift(ctx, claims.MerchantID, shift.ID)
}

func (uc *POSUseCase) checkAndNotifyRUS(ctx context.Context, merchantID string) {
	m, err := uc.merchants.GetByID(ctx, merchantID)
	if err != nil {
		return
	}
	now := time.Now().UTC()
	monthly, err := uc.sales.SumMonthlyPaidSales(ctx, merchantID, now.Year(), now.Month())
	if err != nil {
		return
	}
	status := domain.EvaluateRUSStatus(m.RUSCategory, monthly)
	if status.AlertTriggered {
		uc.hub.Broadcast(merchantID, domain.RealtimeEvent{
			Type:       "RUS_THRESHOLD_ALERT",
			MerchantID: merchantID,
			Payload:    status,
		})
	}
}
