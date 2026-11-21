package application

import (
	"context"
	"errors"
	"fmt"
	"strings"
	"time"

	"github.com/unsa-semester-2026-b/gps-erp-micro-business/backend/internal/domain"
)

type ShiftTreasuryRUSUseCase struct {
	merchants domain.MerchantRepo
	shifts    domain.ShiftRepo
	sales     domain.SaleRepo
	audits    domain.AuditRepo
	baas      domain.LigoBaaSClient
	hasher    domain.PasswordHasher
	pos       *POSUseCase
}

func NewShiftTreasuryRUSUseCase(
	merchants domain.MerchantRepo,
	shifts domain.ShiftRepo,
	sales domain.SaleRepo,
	audits domain.AuditRepo,
	baas domain.LigoBaaSClient,
	hasher domain.PasswordHasher,
	pos *POSUseCase,
) *ShiftTreasuryRUSUseCase {
	return &ShiftTreasuryRUSUseCase{
		merchants: merchants,
		shifts:    shifts,
		sales:     sales,
		audits:    audits,
		baas:      baas,
		hasher:    hasher,
		pos:       pos,
	}
}

func (uc *ShiftTreasuryRUSUseCase) OpenShift(ctx context.Context, claims domain.AuthClaims, openingCashCents int64) (domain.Shift, error) {
	if openingCashCents < 0 {
		return domain.Shift{}, fmt.Errorf("%w: el fondo inicial no puede ser negativo", domain.ErrValidation)
	}
	if _, err := uc.shifts.GetOpenByMerchant(ctx, claims.MerchantID); err == nil {
		return domain.Shift{}, domain.ErrShiftAlreadyOpen
	}
	s := domain.Shift{
		ID:               newID("shf"),
		MerchantID:       claims.MerchantID,
		OperatorID:       claims.UserID,
		OperatorName:     claims.FullName,
		OpeningCashCents: openingCashCents,
		Status:           domain.ShiftOpen,
		OpenedAt:         time.Now().UTC(),
	}
	if err := uc.shifts.Create(ctx, s); err != nil {
		return domain.Shift{}, err
	}
	return s, nil
}

func (uc *ShiftTreasuryRUSUseCase) GetCurrentShift(ctx context.Context, claims domain.AuthClaims) (domain.Shift, error) {
	s, err := uc.shifts.GetOpenByMerchant(ctx, claims.MerchantID)
	if err != nil {
		if errors.Is(err, domain.ErrNotFound) {
			return domain.Shift{}, domain.ErrNoOpenShift
		}
		return domain.Shift{}, err
	}
	return s, nil
}

func (uc *ShiftTreasuryRUSUseCase) BlindCloseShift(ctx context.Context, claims domain.AuthClaims, countedCashCents int64) (domain.Shift, error) {
	if countedCashCents < 0 {
		return domain.Shift{}, fmt.Errorf("%w: monto contado inválido", domain.ErrValidation)
	}
	s, err := uc.shifts.GetOpenByMerchant(ctx, claims.MerchantID)
	if err != nil {
		return domain.Shift{}, domain.ErrNoOpenShift
	}
	cashSales, err := uc.sales.SumCashSalesByShift(ctx, s.ID)
	if err != nil {
		return domain.Shift{}, err
	}
	now := time.Now().UTC()
	s.BlindClose(countedCashCents, cashSales, now)
	if err := uc.shifts.Close(ctx, s); err != nil {
		return domain.Shift{}, err
	}

	_ = uc.audits.Log(ctx, domain.AuditEvent{
		ID:         newID("aud"),
		MerchantID: claims.MerchantID,
		ActorID:    claims.UserID,
		ActorRole:  claims.Role,
		Action:     "BLIND_SHIFT_CLOSED",
		Details:    fmt.Sprintf("Arqueo ciego cerrado por %s. Contado S/ %.2f, Varianza S/ %.2f", claims.FullName, float64(s.CountedCashCents)/100.0, float64(s.VarianceCents)/100.0),
		CreatedAt:  now,
	})

	// Asymmetric RBAC: hide expected cash and variance from clerks upon close.
	if claims.Role != domain.RoleOwner {
		s.ExpectedCashCents = 0
		s.VarianceCents = 0
	}
	return s, nil
}

func (uc *ShiftTreasuryRUSUseCase) ListShiftHistory(ctx context.Context, claims domain.AuthClaims) ([]domain.Shift, error) {
	if claims.Role != domain.RoleOwner {
		return nil, domain.ErrForbidden
	}
	return uc.shifts.ListByMerchant(ctx, claims.MerchantID)
}

type TreasurySummary struct {
	SegregatedCCI string                `json:"segregated_cci"`
	BalanceCents  int64                 `json:"balance_cents"`
	KYCStatus     string                `json:"kyc_status"`
	PayOuts       []domain.PayOutRecord `json:"payouts"`
	AuditEvents   []domain.AuditEvent   `json:"audit_events"`
}

func (uc *ShiftTreasuryRUSUseCase) GetTreasurySummary(ctx context.Context, claims domain.AuthClaims) (TreasurySummary, error) {
	if claims.Role != domain.RoleOwner {
		return TreasurySummary{}, domain.ErrForbidden
	}
	m, err := uc.merchants.GetByID(ctx, claims.MerchantID)
	if err != nil {
		return TreasurySummary{}, err
	}
	payouts, err := uc.audits.ListPayOuts(ctx, claims.MerchantID)
	if err != nil {
		return TreasurySummary{}, err
	}
	events, err := uc.audits.ListByMerchant(ctx, claims.MerchantID, 25)
	if err != nil {
		return TreasurySummary{}, err
	}
	return TreasurySummary{
		SegregatedCCI: m.SegregatedCCI,
		BalanceCents:  m.BalanceCents,
		KYCStatus:     m.KYCStatus,
		PayOuts:       payouts,
		AuditEvents:   events,
	}, nil
}

type PayOutInput struct {
	Destination string `json:"destination"`
	AmountCents int64  `json:"amount_cents"`
	PIN         string `json:"pin"`
}

func (uc *ShiftTreasuryRUSUseCase) ExecutePayOut(ctx context.Context, claims domain.AuthClaims, in PayOutInput) (domain.PayOutRecord, error) {
	if claims.Role != domain.RoleOwner {
		return domain.PayOutRecord{}, domain.ErrForbidden
	}
	if in.AmountCents <= 0 || strings.TrimSpace(in.Destination) == "" {
		return domain.PayOutRecord{}, fmt.Errorf("%w: destino y monto válidos requeridos", domain.ErrValidation)
	}
	m, err := uc.merchants.GetByID(ctx, claims.MerchantID)
	if err != nil {
		return domain.PayOutRecord{}, err
	}
	if !uc.hasher.Compare(m.WithdrawalPINHash, in.PIN) {
		return domain.PayOutRecord{}, fmt.Errorf("%w: PIN de autorización incorrecto", domain.ErrUnauthorized)
	}
	if m.BalanceCents < in.AmountCents {
		return domain.PayOutRecord{}, fmt.Errorf("%w: saldo EEDE insuficiente", domain.ErrValidation)
	}
	refID, err := uc.baas.ExecutePayOut(ctx, m.SegregatedCCI, in.Destination, in.AmountCents)
	if err != nil {
		return domain.PayOutRecord{}, err
	}
	if _, err := uc.merchants.UpdateBalance(ctx, m.ID, -in.AmountCents); err != nil {
		return domain.PayOutRecord{}, err
	}
	rec := domain.PayOutRecord{
		ID:          refID,
		MerchantID:  m.ID,
		AmountCents: in.AmountCents,
		Destination: strings.TrimSpace(in.Destination),
		Status:      "SETTLED_24H",
		CreatedAt:   time.Now().UTC(),
	}
	if err := uc.audits.CreatePayOut(ctx, rec); err != nil {
		return domain.PayOutRecord{}, err
	}
	_ = uc.audits.Log(ctx, domain.AuditEvent{
		ID:         newID("aud"),
		MerchantID: m.ID,
		ActorID:    claims.UserID,
		ActorRole:  claims.Role,
		Action:     "EEDE_PAYOUT_EXECUTED",
		Details:    fmt.Sprintf("Retiro PayOut %s por S/ %.2f hacia %s", rec.ID, float64(rec.AmountCents)/100.0, rec.Destination),
		CreatedAt:  time.Now().UTC(),
	})
	return rec, nil
}

func (uc *ShiftTreasuryRUSUseCase) GetRUSStatus(ctx context.Context, claims domain.AuthClaims) (domain.RUSStatus, error) {
	if claims.Role != domain.RoleOwner {
		return domain.RUSStatus{}, domain.ErrForbidden
	}
	m, err := uc.merchants.GetByID(ctx, claims.MerchantID)
	if err != nil {
		return domain.RUSStatus{}, err
	}
	now := time.Now().UTC()
	monthly, err := uc.sales.SumMonthlyPaidSales(ctx, claims.MerchantID, now.Year(), now.Month())
	if err != nil {
		return domain.RUSStatus{}, err
	}
	return domain.EvaluateRUSStatus(m.RUSCategory, monthly), nil
}

type SyncBatchInput struct {
	Sales []CreateSaleInput `json:"sales"`
}

type SyncBatchResult struct {
	SyncedCount int           `json:"synced_count"`
	Sales       []domain.Sale `json:"sales"`
}

func (uc *ShiftTreasuryRUSUseCase) SyncOfflineBatch(ctx context.Context, claims domain.AuthClaims, in SyncBatchInput) (SyncBatchResult, error) {
	out := SyncBatchResult{Sales: make([]domain.Sale, 0, len(in.Sales))}
	for _, s := range in.Sales {
		s.OfflineQueued = true
		created, err := uc.pos.CreateSale(ctx, claims, s)
		if err != nil {
			return out, err
		}
		out.Sales = append(out.Sales, created)
		out.SyncedCount++
	}
	return out, nil
}
