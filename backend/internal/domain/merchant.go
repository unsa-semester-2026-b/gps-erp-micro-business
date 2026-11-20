package domain

import (
	"fmt"
	"strings"
	"time"
)

// RUSCategory represents the Nuevo RUS tax tier in Peru.
type RUSCategory int

const (
	RUSCategory1 RUSCategory = 1 // Up to S/ 5,000/month
	RUSCategory2 RUSCategory = 2 // Up to S/ 8,000/month
)

// Merchant represents a micro-commerce stall with its segregated EEDE Ligo account.
type Merchant struct {
	ID                string      `json:"id"`
	BusinessName      string      `json:"business_name"`
	OwnerName         string      `json:"owner_name"`
	OwnerDNI          string      `json:"owner_dni"`
	Phone             string      `json:"phone"`
	Email             string      `json:"email"`
	RUSCategory       RUSCategory `json:"rus_category"`
	KYCStatus         string      `json:"kyc_status"`
	SegregatedCCI     string      `json:"segregated_cci"`
	BalanceCents      int64       `json:"balance_cents"`
	WithdrawalPINHash string      `json:"-"`
	CreatedAt         time.Time   `json:"created_at"`
}

// RUSStatus summarizes monthly gross sales relative to the Nuevo RUS ceiling.
type RUSStatus struct {
	Category           RUSCategory `json:"category"`
	MonthlySalesCents  int64       `json:"monthly_sales_cents"`
	LimitCents         int64       `json:"limit_cents"`
	ThresholdCents     int64       `json:"threshold_cents"`
	UsagePercent       float64     `json:"usage_percent"`
	AlertTriggered     bool        `json:"alert_triggered"`
	LimitExceeded      bool        `json:"limit_exceeded"`
	RecommendationText string      `json:"recommendation_text"`
}

// Validate checks core invariants for merchant registration.
func (m Merchant) Validate() error {
	if strings.TrimSpace(m.BusinessName) == "" {
		return fmt.Errorf("%w: nombre de negocio requerido", ErrValidation)
	}
	if len(strings.TrimSpace(m.OwnerDNI)) != 8 {
		return fmt.Errorf("%w: el DNI debe tener 8 dígitos", ErrValidation)
	}
	if m.RUSCategory != RUSCategory1 && m.RUSCategory != RUSCategory2 {
		return fmt.Errorf("%w: categoría Nuevo RUS debe ser 1 o 2", ErrValidation)
	}
	return nil
}

// MonthlyLimitCents returns the Nuevo RUS monthly gross cap in centavos.
func (c RUSCategory) MonthlyLimitCents() int64 {
	if c == RUSCategory2 {
		return 800_000 // S/ 8,000.00
	}
	return 500_000 // S/ 5,000.00
}

// EvaluateRUSStatus computes current Nuevo RUS utilization and triggers alerts at >= 80%.
func EvaluateRUSStatus(category RUSCategory, monthlySalesCents int64) RUSStatus {
	limit := category.MonthlyLimitCents()
	threshold := (limit * 80) / 100
	pct := (float64(monthlySalesCents) / float64(limit)) * 100.0
	alert := monthlySalesCents >= threshold
	exceeded := monthlySalesCents > limit

	rec := "Operación dentro del rango seguro del Nuevo RUS."
	if exceeded {
		rec = "ALERTA CRÍTICA: Superó el tope mensual del Nuevo RUS. Consulte a un contador para evaluar migración a RER o RMT."
	} else if alert {
		rec = fmt.Sprintf("ATENCIÓN: Alcanzó %.1f%% del tope mensual (Categoría %d). Considere asesoría contable antes de recategorización SUNAT.", pct, category)
	}

	return RUSStatus{
		Category:           category,
		MonthlySalesCents:  monthlySalesCents,
		LimitCents:         limit,
		ThresholdCents:     threshold,
		UsagePercent:       pct,
		AlertTriggered:     alert,
		LimitExceeded:      exceeded,
		RecommendationText: rec,
	}
}
