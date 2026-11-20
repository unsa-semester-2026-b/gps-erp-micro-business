package domain

import (
	"context"
	"time"
)

type MerchantRepo interface {
	Create(ctx context.Context, m Merchant) error
	GetByID(ctx context.Context, id string) (Merchant, error)
	UpdateBalance(ctx context.Context, id string, deltaCents int64) (int64, error)
}

type UserRepo interface {
	Create(ctx context.Context, u User) error
	GetByUsername(ctx context.Context, username string) (User, error)
	GetByID(ctx context.Context, id string) (User, error)
	ListOperatorsByMerchant(ctx context.Context, merchantID string) ([]User, error)
	CountOperatorsByMerchant(ctx context.Context, merchantID string) (int, error)
}

type ProductRepo interface {
	Create(ctx context.Context, p Product) error
	Update(ctx context.Context, p Product) error
	GetByID(ctx context.Context, merchantID, id string) (Product, error)
	ListByMerchant(ctx context.Context, merchantID string) ([]Product, error)
}

type CustomerRepo interface {
	Create(ctx context.Context, c Customer) error
	Update(ctx context.Context, c Customer) error
	GetByID(ctx context.Context, merchantID, id string) (Customer, error)
	ListByMerchant(ctx context.Context, merchantID string) ([]Customer, error)
}

type ShiftRepo interface {
	Create(ctx context.Context, s Shift) error
	GetOpenByMerchant(ctx context.Context, merchantID string) (Shift, error)
	Close(ctx context.Context, s Shift) error
	ListByMerchant(ctx context.Context, merchantID string) ([]Shift, error)
}

type SaleRepo interface {
	Create(ctx context.Context, s Sale) error
	GetByID(ctx context.Context, id string) (Sale, error)
	GetByIdempotencyKey(ctx context.Context, merchantID, key string) (Sale, error)
	GetByQRTransactionID(ctx context.Context, txID string) (Sale, error)
	MarkPaid(ctx context.Context, saleID string, paidAt time.Time) error
	ListByShift(ctx context.Context, merchantID, shiftID string) ([]Sale, error)
	ListByMerchant(ctx context.Context, merchantID string) ([]Sale, error)
	SumCashSalesByShift(ctx context.Context, shiftID string) (int64, error)
	SumMonthlyPaidSales(ctx context.Context, merchantID string, year int, month time.Month) (int64, error)
}

type AuditRepo interface {
	Log(ctx context.Context, ev AuditEvent) error
	ListByMerchant(ctx context.Context, merchantID string, limit int) ([]AuditEvent, error)
	CreatePayOut(ctx context.Context, p PayOutRecord) error
	ListPayOuts(ctx context.Context, merchantID string) ([]PayOutRecord, error)
}

type DynamicQRResult struct {
	TransactionID string
	Payload       string
	ExpiresAt     time.Time
}

type LigoBaaSClient interface {
	ProvisionSegregatedAccount(ctx context.Context, ownerDNI, businessName string) (cci string, err error)
	CreateDynamicQR(ctx context.Context, cci, saleID string, amountCents int64) (DynamicQRResult, error)
	ExecutePayOut(ctx context.Context, cci, destination string, amountCents int64) (referenceID string, err error)
}

type WebhookVerifier interface {
	VerifySignature(payload []byte, signatureHeader string) bool
	SignPayload(payload []byte) string
}

type RealtimeEvent struct {
	Type       string `json:"type"`
	MerchantID string `json:"merchant_id"`
	Payload    any    `json:"payload"`
}

type EventHub interface {
	Broadcast(merchantID string, event RealtimeEvent)
}

type AuthClaims struct {
	UserID     string `json:"user_id"`
	MerchantID string `json:"merchant_id"`
	Role       Role   `json:"role"`
	FullName   string `json:"full_name"`
}

type TokenService interface {
	Issue(claims AuthClaims) (string, error)
	Verify(token string) (AuthClaims, error)
}

type PasswordHasher interface {
	Hash(raw string) (string, error)
	Compare(hashed, raw string) bool
}
