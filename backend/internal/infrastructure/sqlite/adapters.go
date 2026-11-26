package sqlite

import (
	"context"
	"time"

	"github.com/unsa-semester-2026-b/gps-erp-micro-business/backend/internal/domain"
)

type MerchantAdapter struct{ *Store }

func (a MerchantAdapter) Create(ctx context.Context, m domain.Merchant) error {
	return a.CreateMerchant(ctx, m)
}
func (a MerchantAdapter) GetByID(ctx context.Context, id string) (domain.Merchant, error) {
	return a.GetMerchantByID(ctx, id)
}
func (a MerchantAdapter) UpdateBalance(ctx context.Context, id string, deltaCents int64) (int64, error) {
	return a.UpdateMerchantBalance(ctx, id, deltaCents)
}

type UserAdapter struct{ *Store }

func (a UserAdapter) Create(ctx context.Context, u domain.User) error { return a.CreateUser(ctx, u) }
func (a UserAdapter) GetByUsername(ctx context.Context, username string) (domain.User, error) {
	return a.GetUserByUsername(ctx, username)
}
func (a UserAdapter) GetByID(ctx context.Context, id string) (domain.User, error) {
	return a.GetUserByID(ctx, id)
}
func (a UserAdapter) ListOperatorsByMerchant(ctx context.Context, merchantID string) ([]domain.User, error) {
	return a.Store.ListOperatorsByMerchant(ctx, merchantID)
}
func (a UserAdapter) CountOperatorsByMerchant(ctx context.Context, merchantID string) (int, error) {
	return a.Store.CountOperatorsByMerchant(ctx, merchantID)
}

type ProductAdapter struct{ *Store }

func (a ProductAdapter) Create(ctx context.Context, p domain.Product) error {
	return a.CreateProduct(ctx, p)
}
func (a ProductAdapter) Update(ctx context.Context, p domain.Product) error {
	return a.UpdateProduct(ctx, p)
}
func (a ProductAdapter) GetByID(ctx context.Context, merchantID, id string) (domain.Product, error) {
	return a.GetProductByID(ctx, merchantID, id)
}
func (a ProductAdapter) ListByMerchant(ctx context.Context, merchantID string) ([]domain.Product, error) {
	return a.ListProductsByMerchant(ctx, merchantID)
}

type CustomerAdapter struct{ *Store }

func (a CustomerAdapter) Create(ctx context.Context, c domain.Customer) error {
	return a.CreateCustomer(ctx, c)
}
func (a CustomerAdapter) Update(ctx context.Context, c domain.Customer) error {
	return a.UpdateCustomer(ctx, c)
}
func (a CustomerAdapter) GetByID(ctx context.Context, merchantID, id string) (domain.Customer, error) {
	return a.GetCustomerByID(ctx, merchantID, id)
}
func (a CustomerAdapter) ListByMerchant(ctx context.Context, merchantID string) ([]domain.Customer, error) {
	return a.ListCustomersByMerchant(ctx, merchantID)
}

type ShiftAdapter struct{ *Store }

func (a ShiftAdapter) Create(ctx context.Context, s domain.Shift) error {
	return a.CreateShift(ctx, s)
}
func (a ShiftAdapter) GetOpenByMerchant(ctx context.Context, merchantID string) (domain.Shift, error) {
	return a.GetOpenShiftByMerchant(ctx, merchantID)
}
func (a ShiftAdapter) Close(ctx context.Context, s domain.Shift) error {
	return a.CloseShift(ctx, s)
}
func (a ShiftAdapter) ListByMerchant(ctx context.Context, merchantID string) ([]domain.Shift, error) {
	return a.ListShiftsByMerchant(ctx, merchantID)
}

type SaleAdapter struct{ *Store }

func (a SaleAdapter) Create(ctx context.Context, s domain.Sale) error { return a.CreateSale(ctx, s) }
func (a SaleAdapter) GetByID(ctx context.Context, id string) (domain.Sale, error) {
	return a.GetSaleByID(ctx, id)
}
func (a SaleAdapter) GetByIdempotencyKey(ctx context.Context, merchantID, key string) (domain.Sale, error) {
	return a.GetSaleByIdempotencyKey(ctx, merchantID, key)
}
func (a SaleAdapter) GetByQRTransactionID(ctx context.Context, txID string) (domain.Sale, error) {
	return a.GetSaleByQRTransactionID(ctx, txID)
}
func (a SaleAdapter) MarkPaid(ctx context.Context, saleID string, paidAt time.Time) error {
	return a.MarkSalePaid(ctx, saleID, paidAt)
}
func (a SaleAdapter) ListByShift(ctx context.Context, merchantID, shiftID string) ([]domain.Sale, error) {
	return a.ListSalesByShift(ctx, merchantID, shiftID)
}
func (a SaleAdapter) ListByMerchant(ctx context.Context, merchantID string) ([]domain.Sale, error) {
	return a.ListSalesByMerchant(ctx, merchantID)
}
func (a SaleAdapter) SumCashSalesByShift(ctx context.Context, shiftID string) (int64, error) {
	return a.Store.SumCashSalesByShift(ctx, shiftID)
}
func (a SaleAdapter) SumMonthlyPaidSales(ctx context.Context, merchantID string, year int, month time.Month) (int64, error) {
	return a.Store.SumMonthlyPaidSales(ctx, merchantID, year, month)
}

type AuditAdapter struct{ *Store }

func (a AuditAdapter) Log(ctx context.Context, ev domain.AuditEvent) error {
	return a.LogAudit(ctx, ev)
}
func (a AuditAdapter) ListByMerchant(ctx context.Context, merchantID string, limit int) ([]domain.AuditEvent, error) {
	return a.ListAuditByMerchant(ctx, merchantID, limit)
}
func (a AuditAdapter) CreatePayOut(ctx context.Context, p domain.PayOutRecord) error {
	return a.Store.CreatePayOut(ctx, p)
}
func (a AuditAdapter) ListPayOuts(ctx context.Context, merchantID string) ([]domain.PayOutRecord, error) {
	return a.Store.ListPayOuts(ctx, merchantID)
}
