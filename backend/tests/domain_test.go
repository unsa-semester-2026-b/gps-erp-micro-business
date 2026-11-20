package tests

import (
	"errors"
	"testing"
	"time"

	"github.com/unsa-semester-2026-b/gps-erp-micro-business/backend/internal/domain"
)

func TestNuevoRUSThresholdAlerts(t *testing.T) {
	cat1Safe := domain.EvaluateRUSStatus(domain.RUSCategory1, 399_900)
	if cat1Safe.AlertTriggered {
		t.Fatalf("expected no alert below 80%% (S/ 3,999.00)")
	}

	cat1Alert := domain.EvaluateRUSStatus(domain.RUSCategory1, 400_000)
	if !cat1Alert.AlertTriggered || cat1Alert.LimitExceeded {
		t.Fatalf("expected 80%% alert at S/ 4,000.00 without exceeding cap")
	}

	cat2Alert := domain.EvaluateRUSStatus(domain.RUSCategory2, 650_000)
	if !cat2Alert.AlertTriggered {
		t.Fatalf("expected alert for Cat 2 at S/ 6,500.00 (>= S/ 6,400.00)")
	}
}

func TestProductStockAndFiadoInvariants(t *testing.T) {
	p := domain.Product{Name: "Arroz 1kg", PriceCents: 480, Stock: 3, MinStock: 2}
	if err := p.Deduct(2); err != nil {
		t.Fatalf("unexpected deduct error: %v", err)
	}
	if !p.IsLowStock() {
		t.Fatalf("expected low stock alert when stock=1 <= min=2")
	}
	if err := p.Deduct(5); !errors.Is(err, domain.ErrInsufficientStock) {
		t.Fatalf("expected ErrInsufficientStock, got %v", err)
	}

	c := domain.Customer{Name: "Carmen", CreditLimitCents: 5000, DebtCents: 3000}
	if err := c.AddDebt(2500); !errors.Is(err, domain.ErrCreditLimitExceeded) {
		t.Fatalf("expected ErrCreditLimitExceeded, got %v", err)
	}
	if err := c.AddDebt(2000); err != nil {
		t.Fatalf("unexpected credit error: %v", err)
	}
	if err := c.ApplyPayment(1500); err != nil || c.DebtCents != 3500 {
		t.Fatalf("expected debt=3500 after payment, got %d (err=%v)", c.DebtCents, err)
	}
}

func TestBlindShiftVariance(t *testing.T) {
	sh := domain.Shift{OpeningCashCents: 10000, Status: domain.ShiftOpen, OpenedAt: time.Now()}
	sh.BlindClose(14500, 5000, time.Now())
	if sh.ExpectedCashCents != 15000 || sh.VarianceCents != -500 {
		t.Fatalf("unexpected blind close math: expected=15000 variance=-500, got expected=%d variance=%d",
			sh.ExpectedCashCents, sh.VarianceCents)
	}
}
