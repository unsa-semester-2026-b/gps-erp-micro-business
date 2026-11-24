package application

import (
	"context"
	"fmt"
	"strings"
	"time"

	"github.com/unsa-semester-2026-b/gps-erp-micro-business/backend/internal/domain"
)

type InventoryFiadosUseCase struct {
	products  domain.ProductRepo
	customers domain.CustomerRepo
	audits    domain.AuditRepo
}

func NewInventoryFiadosUseCase(
	products domain.ProductRepo,
	customers domain.CustomerRepo,
	audits domain.AuditRepo,
) *InventoryFiadosUseCase {
	return &InventoryFiadosUseCase{
		products:  products,
		customers: customers,
		audits:    audits,
	}
}

type ProductInput struct {
	SKU        string `json:"sku"`
	Name       string `json:"name"`
	Category   string `json:"category"`
	PriceCents int64  `json:"price_cents"`
	CostCents  int64  `json:"cost_cents"`
	Stock      int    `json:"stock"`
	MinStock   int    `json:"min_stock"`
}

func (uc *InventoryFiadosUseCase) CreateProduct(ctx context.Context, claims domain.AuthClaims, in ProductInput) (domain.Product, error) {
	p := domain.Product{
		ID:         newID("prd"),
		MerchantID: claims.MerchantID,
		SKU:        strings.TrimSpace(in.SKU),
		Name:       strings.TrimSpace(in.Name),
		Category:   strings.TrimSpace(in.Category),
		PriceCents: in.PriceCents,
		CostCents:  in.CostCents,
		Stock:      in.Stock,
		MinStock:   in.MinStock,
		UpdatedAt:  time.Now().UTC(),
	}
	if p.Category == "" {
		p.Category = "Abarrotes"
	}
	if err := p.Validate(); err != nil {
		return domain.Product{}, err
	}
	if err := uc.products.Create(ctx, p); err != nil {
		return domain.Product{}, err
	}
	return p, nil
}

func (uc *InventoryFiadosUseCase) UpdateProduct(ctx context.Context, claims domain.AuthClaims, id string, in ProductInput) (domain.Product, error) {
	p, err := uc.products.GetByID(ctx, claims.MerchantID, id)
	if err != nil {
		return domain.Product{}, err
	}
	if strings.TrimSpace(in.Name) != "" {
		p.Name = strings.TrimSpace(in.Name)
	}
	if strings.TrimSpace(in.Category) != "" {
		p.Category = strings.TrimSpace(in.Category)
	}
	if in.PriceCents > 0 {
		p.PriceCents = in.PriceCents
	}
	if in.CostCents >= 0 {
		p.CostCents = in.CostCents
	}
	p.Stock = in.Stock
	p.MinStock = in.MinStock
	p.UpdatedAt = time.Now().UTC()

	if err := p.Validate(); err != nil {
		return domain.Product{}, err
	}
	if err := uc.products.Update(ctx, p); err != nil {
		return domain.Product{}, err
	}
	return p, nil
}

func (uc *InventoryFiadosUseCase) ListProducts(ctx context.Context, claims domain.AuthClaims) ([]domain.Product, error) {
	return uc.products.ListByMerchant(ctx, claims.MerchantID)
}

func (uc *InventoryFiadosUseCase) ListLowStockAlerts(ctx context.Context, claims domain.AuthClaims) ([]domain.Product, error) {
	all, err := uc.products.ListByMerchant(ctx, claims.MerchantID)
	if err != nil {
		return nil, err
	}
	alerts := make([]domain.Product, 0)
	for _, p := range all {
		if p.IsLowStock() {
			alerts = append(alerts, p)
		}
	}
	return alerts, nil
}

type CustomerInput struct {
	Name             string `json:"name"`
	Phone            string `json:"phone"`
	CreditLimitCents int64  `json:"credit_limit_cents"`
}

func (uc *InventoryFiadosUseCase) CreateCustomer(ctx context.Context, claims domain.AuthClaims, in CustomerInput) (domain.Customer, error) {
	c := domain.Customer{
		ID:               newID("cus"),
		MerchantID:       claims.MerchantID,
		Name:             strings.TrimSpace(in.Name),
		Phone:            strings.TrimSpace(in.Phone),
		CreditLimitCents: in.CreditLimitCents,
		DebtCents:        0,
		UpdatedAt:        time.Now().UTC(),
	}
	if err := c.Validate(); err != nil {
		return domain.Customer{}, err
	}
	if err := uc.customers.Create(ctx, c); err != nil {
		return domain.Customer{}, err
	}
	return c, nil
}

func (uc *InventoryFiadosUseCase) ListCustomers(ctx context.Context, claims domain.AuthClaims) ([]domain.Customer, error) {
	return uc.customers.ListByMerchant(ctx, claims.MerchantID)
}

func (uc *InventoryFiadosUseCase) RecordPayment(ctx context.Context, claims domain.AuthClaims, customerID string, amountCents int64) (domain.Customer, error) {
	c, err := uc.customers.GetByID(ctx, claims.MerchantID, customerID)
	if err != nil {
		return domain.Customer{}, err
	}
	if err := c.ApplyPayment(amountCents); err != nil {
		return domain.Customer{}, err
	}
	c.UpdatedAt = time.Now().UTC()
	if err := uc.customers.Update(ctx, c); err != nil {
		return domain.Customer{}, err
	}
	_ = uc.audits.Log(ctx, domain.AuditEvent{
		ID:         newID("aud"),
		MerchantID: claims.MerchantID,
		ActorID:    claims.UserID,
		ActorRole:  claims.Role,
		Action:     "FIADO_PAYMENT_RECEIVED",
		Details:    fmt.Sprintf("Abono de S/ %.2f registrado para cliente %s", float64(amountCents)/100.0, c.Name),
		CreatedAt:  time.Now().UTC(),
	})
	return c, nil
}
