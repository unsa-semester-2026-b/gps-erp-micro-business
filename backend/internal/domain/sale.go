package domain

import "time"

type PaymentMethod string

const (
	MethodCash      PaymentMethod = "CASH"
	MethodQRDynamic PaymentMethod = "QR_DYNAMIC"
	MethodFiado     PaymentMethod = "FIADO"
)

type SaleStatus string

const (
	SalePending  SaleStatus = "PENDING"
	SalePaid     SaleStatus = "PAID"
	SaleRejected SaleStatus = "REJECTED"
)

type SaleItem struct {
	ProductID      string `json:"product_id"`
	ProductName    string `json:"product_name"`
	Quantity       int    `json:"quantity"`
	UnitPriceCents int64  `json:"unit_price_cents"`
	SubtotalCents  int64  `json:"subtotal_cents"`
}

type Sale struct {
	ID              string        `json:"id"`
	MerchantID      string        `json:"merchant_id"`
	ShiftID         string        `json:"shift_id"`
	OperatorID      string        `json:"operator_id"`
	CustomerID      string        `json:"customer_id,omitempty"`
	IdempotencyKey  string        `json:"idempotency_key"`
	TotalCents      int64         `json:"total_cents"`
	Method          PaymentMethod `json:"method"`
	Status          SaleStatus    `json:"status"`
	QRTransactionID string        `json:"qr_transaction_id,omitempty"`
	QRPayload       string        `json:"qr_payload,omitempty"`
	OfflineQueued   bool          `json:"offline_queued"`
	CreatedAt       time.Time     `json:"created_at"`
	PaidAt          *time.Time    `json:"paid_at,omitempty"`
	Items           []SaleItem    `json:"items,omitempty"`
}
