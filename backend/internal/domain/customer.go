package domain

import (
	"fmt"
	"strings"
	"time"
)

// Customer represents a micro-merchant credit-line ("fiado") account.
type Customer struct {
	ID               string    `json:"id"`
	MerchantID       string    `json:"merchant_id"`
	Name             string    `json:"name"`
	Phone            string    `json:"phone"`
	CreditLimitCents int64     `json:"credit_limit_cents"`
	DebtCents        int64     `json:"debt_cents"`
	UpdatedAt        time.Time `json:"updated_at"`
}

func (c Customer) Validate() error {
	if strings.TrimSpace(c.Name) == "" {
		return fmt.Errorf("%w: nombre del cliente requerido", ErrValidation)
	}
	if c.CreditLimitCents < 0 {
		return fmt.Errorf("%w: límite de crédito inválido", ErrValidation)
	}
	return nil
}

func (c Customer) AvailableCreditCents() int64 {
	avail := c.CreditLimitCents - c.DebtCents
	if avail < 0 {
		return 0
	}
	return avail
}

func (c *Customer) AddDebt(amountCents int64) error {
	if amountCents <= 0 {
		return fmt.Errorf("%w: monto de fiado inválido", ErrValidation)
	}
	if c.DebtCents+amountCents > c.CreditLimitCents {
		return fmt.Errorf("%w: disponible S/ %.2f, solicitado S/ %.2f",
			ErrCreditLimitExceeded,
			float64(c.AvailableCreditCents())/100.0,
			float64(amountCents)/100.0,
		)
	}
	c.DebtCents += amountCents
	return nil
}

func (c *Customer) ApplyPayment(amountCents int64) error {
	if amountCents <= 0 {
		return fmt.Errorf("%w: el abono debe ser mayor a 0", ErrValidation)
	}
	if amountCents > c.DebtCents {
		return fmt.Errorf("%w: el abono (S/ %.2f) supera la deuda actual (S/ %.2f)",
			ErrValidation,
			float64(amountCents)/100.0,
			float64(c.DebtCents)/100.0,
		)
	}
	c.DebtCents -= amountCents
	return nil
}
