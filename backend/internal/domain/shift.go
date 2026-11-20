package domain

import "time"

type ShiftStatus string

const (
	ShiftOpen   ShiftStatus = "OPEN"
	ShiftClosed ShiftStatus = "CLOSED"
)

// Shift models a cash-register shift supporting blind cash reconciliation (arqueo ciego).
type Shift struct {
	ID                string      `json:"id"`
	MerchantID        string      `json:"merchant_id"`
	OperatorID        string      `json:"operator_id"`
	OperatorName      string      `json:"operator_name"`
	OpeningCashCents  int64       `json:"opening_cash_cents"`
	ExpectedCashCents int64       `json:"expected_cash_cents,omitempty"`
	CountedCashCents  int64       `json:"counted_cash_cents,omitempty"`
	VarianceCents     int64       `json:"variance_cents,omitempty"`
	Status            ShiftStatus `json:"status"`
	OpenedAt          time.Time   `json:"opened_at"`
	ClosedAt          *time.Time  `json:"closed_at,omitempty"`
}

// BlindClose closes the shift without exposing expected cash to operators beforehand.
func (s *Shift) BlindClose(countedCents, cashSalesCents int64, closedAt time.Time) {
	expected := s.OpeningCashCents + cashSalesCents
	s.ExpectedCashCents = expected
	s.CountedCashCents = countedCents
	s.VarianceCents = countedCents - expected
	s.Status = ShiftClosed
	s.ClosedAt = &closedAt
}
