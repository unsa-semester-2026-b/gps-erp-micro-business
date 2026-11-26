package ligo

import (
	"context"
	"crypto/hmac"
	"crypto/rand"
	"crypto/sha256"
	"encoding/hex"
	"fmt"
	"hash/crc32"
	"strings"
	"time"

	"github.com/unsa-semester-2026-b/gps-erp-micro-business/backend/internal/domain"
)

// SandboxClient implements Ligo Connect (EEDE SBS) and HMAC-SHA256 webhook verification.
type SandboxClient struct {
	hmacSecret []byte
}

func NewSandboxClient(hmacSecret string) *SandboxClient {
	if hmacSecret == "" {
		hmacSecret = "ligo-eede-sandbox-hmac-secret-2026"
	}
	return &SandboxClient{hmacSecret: []byte(hmacSecret)}
}

func (c *SandboxClient) ProvisionSegregatedAccount(_ context.Context, ownerDNI, businessName string) (string, error) {
	checksum := crc32.ChecksumIEEE([]byte(ownerDNI + ":" + businessName))
	// Realistic 20-digit Peruvian CCI format (EEDE segregated account)
	cci := fmt.Sprintf("002191%08s%06d", ownerDNI, checksum%1000000)
	if len(cci) > 20 {
		cci = cci[:20]
	}
	return cci, nil
}

func (c *SandboxClient) CreateDynamicQR(_ context.Context, cci, saleID string, amountCents int64) (domain.DynamicQRResult, error) {
	rnd := make([]byte, 4)
	_, _ = rand.Read(rnd)
	txID := fmt.Sprintf("LIGO-TX-%s-%s", strings.ToUpper(hex.EncodeToString(rnd)), saleID[len(saleID)-4:])
	amountStr := fmt.Sprintf("%.2f", float64(amountCents)/100.0)

	// Interoperable BCRP / EMVCo-style dynamic QR payload
	payload := fmt.Sprintf("00020101021226380010PE.BCRP.QR0120%s52045411530360454%02d%s5802PE62240520%s6304A1B2",
		cci, len(amountStr), amountStr, txID)

	return domain.DynamicQRResult{
		TransactionID: txID,
		Payload:       payload,
		ExpiresAt:     time.Now().UTC().Add(5 * time.Minute),
	}, nil
}

func (c *SandboxClient) ExecutePayOut(_ context.Context, cci, destination string, amountCents int64) (string, error) {
	rnd := make([]byte, 4)
	_, _ = rand.Read(rnd)
	return fmt.Sprintf("PAYOUT-%s-%d", strings.ToUpper(hex.EncodeToString(rnd)), amountCents), nil
}

func (c *SandboxClient) SignPayload(payload []byte) string {
	mac := hmac.New(sha256.New, c.hmacSecret)
	mac.Write(payload)
	return "sha256=" + hex.EncodeToString(mac.Sum(nil))
}

func (c *SandboxClient) VerifySignature(payload []byte, signatureHeader string) bool {
	if !strings.HasPrefix(signatureHeader, "sha256=") {
		return false
	}
	gotHex := strings.TrimPrefix(signatureHeader, "sha256=")
	gotBytes, err := hex.DecodeString(gotHex)
	if err != nil {
		return false
	}
	mac := hmac.New(sha256.New, c.hmacSecret)
	mac.Write(payload)
	expected := mac.Sum(nil)
	return hmac.Equal(gotBytes, expected)
}
