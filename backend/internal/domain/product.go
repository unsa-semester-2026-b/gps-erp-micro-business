package domain

import (
	"fmt"
	"strings"
	"time"
)

// Product represents an inventory SKU in the micro-merchant catalog.
type Product struct {
	ID         string    `json:"id"`
	MerchantID string    `json:"merchant_id"`
	SKU        string    `json:"sku"`
	Name       string    `json:"name"`
	Category   string    `json:"category"`
	PriceCents int64     `json:"price_cents"`
	CostCents  int64     `json:"cost_cents"`
	Stock      int       `json:"stock"`
	MinStock   int       `json:"min_stock"`
	UpdatedAt  time.Time `json:"updated_at"`
}

func (p Product) Validate() error {
	if strings.TrimSpace(p.Name) == "" {
		return fmt.Errorf("%w: nombre del producto requerido", ErrValidation)
	}
	if p.PriceCents <= 0 {
		return fmt.Errorf("%w: el precio debe ser mayor a 0", ErrValidation)
	}
	if p.Stock < 0 || p.MinStock < 0 {
		return fmt.Errorf("%w: el stock no puede ser negativo", ErrValidation)
	}
	return nil
}

func (p Product) IsLowStock() bool {
	return p.Stock <= p.MinStock
}

func (p *Product) Deduct(qty int) error {
	if qty <= 0 {
		return fmt.Errorf("%w: cantidad debe ser mayor a 0", ErrValidation)
	}
	if p.Stock < qty {
		return fmt.Errorf("%w: %s (disponible %d, solicitado %d)", ErrInsufficientStock, p.Name, p.Stock, qty)
	}
	p.Stock -= qty
	return nil
}
