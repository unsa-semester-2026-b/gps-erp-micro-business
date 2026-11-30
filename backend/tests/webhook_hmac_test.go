package tests

import (
	"context"
	"encoding/json"
	"errors"
	"path/filepath"
	"testing"

	"github.com/unsa-semester-2026-b/gps-erp-micro-business/backend/internal/app"
	"github.com/unsa-semester-2026-b/gps-erp-micro-business/backend/internal/application"
	"github.com/unsa-semester-2026-b/gps-erp-micro-business/backend/internal/domain"
)

func TestWebhookHMACAntiFraudAndIdempotency(t *testing.T) {
	dbPath := filepath.Join(t.TempDir(), "hmac_test.db")
	c, err := app.BuildContainer(dbPath, "jwt-test", "hmac-test-secret")
	if err != nil {
		t.Fatalf("build container: %v", err)
	}
	defer c.DB.Close()

	ctx := context.Background()
	if err := app.SeedDemoData(ctx, c); err != nil {
		t.Fatalf("seed: %v", err)
	}

	sess, err := c.AuthUC.Login(ctx, "cajero1", "1234")
	if err != nil {
		t.Fatalf("login clerk: %v", err)
	}
	claims := domain.AuthClaims{
		UserID:     sess.User.ID,
		MerchantID: sess.User.MerchantID,
		Role:       sess.User.Role,
		FullName:   sess.User.FullName,
	}

	sale, err := c.POSUC.CreateSale(ctx, claims, application.CreateSaleInput{
		IdempotencyKey: "qr-sale-001",
		Method:         domain.MethodQRDynamic,
		AmountCents:    2500,
	})
	if err != nil {
		t.Fatalf("create QR sale: %v", err)
	}
	if sale.Status != domain.SalePending || sale.QRTransactionID == "" {
		t.Fatalf("expected pending QR sale with tx ID, got %+v", sale)
	}

	payloadBytes, _ := json.Marshal(application.LigoWebhookPayload{
		TransactionID: sale.QRTransactionID,
		Status:        "PAID",
		AmountCents:   2500,
		PayerWallet:   "Yape",
		Timestamp:     "2026-12-10T10:00:00Z",
	})

	// 1. Fraud ("Yapazo") attempt with tampered signature must fail.
	_, err = c.POSUC.ProcessLigoWebhook(ctx, payloadBytes, "sha256=badsignature")
	if !errors.Is(err, domain.ErrInvalidSignature) {
		t.Fatalf("expected ErrInvalidSignature on forged webhook, got %v", err)
	}

	// 2. Valid HMAC signature confirms payment and credits segregated EEDE balance once.
	validSig := c.LigoClient.SignPayload(payloadBytes)
	paidSale, err := c.POSUC.ProcessLigoWebhook(ctx, payloadBytes, validSig)
	if err != nil || paidSale.Status != domain.SalePaid {
		t.Fatalf("expected PAID sale, got status=%s err=%v", paidSale.Status, err)
	}

	mBefore, _ := c.Store.GetMerchantByID(ctx, sess.User.MerchantID)
	// Replay same webhook must be idempotent (balance stays unchanged).
	_, err = c.POSUC.ProcessLigoWebhook(ctx, payloadBytes, validSig)
	if err != nil {
		t.Fatalf("replay webhook should be idempotent, got %v", err)
	}
	mAfter, _ := c.Store.GetMerchantByID(ctx, sess.User.MerchantID)
	if mBefore.BalanceCents != mAfter.BalanceCents {
		t.Fatalf("double credit detected on webhook replay: %d vs %d", mBefore.BalanceCents, mAfter.BalanceCents)
	}
}
