package sqlite

import (
	"context"
	"database/sql"
	"errors"
	"fmt"
	"time"

	"github.com/unsa-semester-2026-b/gps-erp-micro-business/backend/internal/domain"
)

type Store struct {
	db *sql.DB
}

func NewStore(db *sql.DB) *Store {
	return &Store{db: db}
}

func parseTime(s string) time.Time {
	t, err := time.Parse(time.RFC3339Nano, s)
	if err != nil {
		return time.Now().UTC()
	}
	return t
}

// --- MerchantRepo ---

func (s *Store) CreateMerchant(ctx context.Context, m domain.Merchant) error {
	_, err := s.db.ExecContext(ctx, `
		INSERT INTO merchants (id, business_name, owner_name, owner_dni, phone, email, rus_category, kyc_status, segregated_cci, balance_cents, withdrawal_pin_hash, created_at)
		VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)`,
		m.ID, m.BusinessName, m.OwnerName, m.OwnerDNI, m.Phone, m.Email, int(m.RUSCategory), m.KYCStatus, m.SegregatedCCI, m.BalanceCents, m.WithdrawalPINHash, m.CreatedAt.UTC().Format(time.RFC3339Nano))
	return err
}

func (s *Store) GetMerchantByID(ctx context.Context, id string) (domain.Merchant, error) {
	row := s.db.QueryRowContext(ctx, `
		SELECT id, business_name, owner_name, owner_dni, phone, email, rus_category, kyc_status, segregated_cci, balance_cents, withdrawal_pin_hash, created_at
		FROM merchants WHERE id = ?`, id)
	var m domain.Merchant
	var rusCat int
	var created string
	err := row.Scan(&m.ID, &m.BusinessName, &m.OwnerName, &m.OwnerDNI, &m.Phone, &m.Email, &rusCat, &m.KYCStatus, &m.SegregatedCCI, &m.BalanceCents, &m.WithdrawalPINHash, &created)
	if errors.Is(err, sql.ErrNoRows) {
		return domain.Merchant{}, domain.ErrNotFound
	}
	if err != nil {
		return domain.Merchant{}, err
	}
	m.RUSCategory = domain.RUSCategory(rusCat)
	m.CreatedAt = parseTime(created)
	return m, nil
}

func (s *Store) UpdateMerchantBalance(ctx context.Context, id string, deltaCents int64) (int64, error) {
	res, err := s.db.ExecContext(ctx, `UPDATE merchants SET balance_cents = balance_cents + ? WHERE id = ?`, deltaCents, id)
	if err != nil {
		return 0, err
	}
	n, _ := res.RowsAffected()
	if n == 0 {
		return 0, domain.ErrNotFound
	}
	m, err := s.GetMerchantByID(ctx, id)
	if err != nil {
		return 0, err
	}
	return m.BalanceCents, nil
}

// --- UserRepo ---

func (s *Store) CreateUser(ctx context.Context, u domain.User) error {
	active := 0
	if u.Active {
		active = 1
	}
	_, err := s.db.ExecContext(ctx, `
		INSERT INTO users (id, merchant_id, username, full_name, role, password_hash, active, created_at)
		VALUES (?, ?, ?, ?, ?, ?, ?, ?)`,
		u.ID, u.MerchantID, u.Username, u.FullName, string(u.Role), u.PasswordHash, active, u.CreatedAt.UTC().Format(time.RFC3339Nano))
	if err != nil {
		return fmt.Errorf("%w: %v", domain.ErrConflict, err)
	}
	return nil
}

func scanUser(scanner interface{ Scan(...any) error }) (domain.User, error) {
	var u domain.User
	var role, created string
	var active int
	err := scanner.Scan(&u.ID, &u.MerchantID, &u.Username, &u.FullName, &role, &u.PasswordHash, &active, &created)
	if errors.Is(err, sql.ErrNoRows) {
		return domain.User{}, domain.ErrNotFound
	}
	if err != nil {
		return domain.User{}, err
	}
	u.Role = domain.Role(role)
	u.Active = active == 1
	u.CreatedAt = parseTime(created)
	return u, nil
}

func (s *Store) GetUserByUsername(ctx context.Context, username string) (domain.User, error) {
	return scanUser(s.db.QueryRowContext(ctx, `SELECT id, merchant_id, username, full_name, role, password_hash, active, created_at FROM users WHERE username = ?`, username))
}

func (s *Store) GetUserByID(ctx context.Context, id string) (domain.User, error) {
	return scanUser(s.db.QueryRowContext(ctx, `SELECT id, merchant_id, username, full_name, role, password_hash, active, created_at FROM users WHERE id = ?`, id))
}

func (s *Store) ListOperatorsByMerchant(ctx context.Context, merchantID string) ([]domain.User, error) {
	rows, err := s.db.QueryContext(ctx, `SELECT id, merchant_id, username, full_name, role, password_hash, active, created_at FROM users WHERE merchant_id = ? AND role = 'CLERK' ORDER BY created_at ASC`, merchantID)
	if err != nil {
		return nil, err
	}
	defer rows.Close()
	out := make([]domain.User, 0)
	for rows.Next() {
		u, err := scanUser(rows)
		if err != nil {
			return nil, err
		}
		out = append(out, u)
	}
	return out, rows.Err()
}

func (s *Store) CountOperatorsByMerchant(ctx context.Context, merchantID string) (int, error) {
	var c int
	err := s.db.QueryRowContext(ctx, `SELECT COUNT(*) FROM users WHERE merchant_id = ? AND role = 'CLERK'`, merchantID).Scan(&c)
	return c, err
}

// --- ProductRepo ---

func (s *Store) CreateProduct(ctx context.Context, p domain.Product) error {
	_, err := s.db.ExecContext(ctx, `
		INSERT INTO products (id, merchant_id, sku, name, category, price_cents, cost_cents, stock, min_stock, updated_at)
		VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?)`,
		p.ID, p.MerchantID, p.SKU, p.Name, p.Category, p.PriceCents, p.CostCents, p.Stock, p.MinStock, p.UpdatedAt.UTC().Format(time.RFC3339Nano))
	return err
}

func (s *Store) UpdateProduct(ctx context.Context, p domain.Product) error {
	res, err := s.db.ExecContext(ctx, `
		UPDATE products SET sku=?, name=?, category=?, price_cents=?, cost_cents=?, stock=?, min_stock=?, updated_at=?
		WHERE id=? AND merchant_id=?`,
		p.SKU, p.Name, p.Category, p.PriceCents, p.CostCents, p.Stock, p.MinStock, p.UpdatedAt.UTC().Format(time.RFC3339Nano), p.ID, p.MerchantID)
	if err != nil {
		return err
	}
	if n, _ := res.RowsAffected(); n == 0 {
		return domain.ErrNotFound
	}
	return nil
}

func scanProduct(scanner interface{ Scan(...any) error }) (domain.Product, error) {
	var p domain.Product
	var updated string
	err := scanner.Scan(&p.ID, &p.MerchantID, &p.SKU, &p.Name, &p.Category, &p.PriceCents, &p.CostCents, &p.Stock, &p.MinStock, &updated)
	if errors.Is(err, sql.ErrNoRows) {
		return domain.Product{}, domain.ErrNotFound
	}
	if err != nil {
		return domain.Product{}, err
	}
	p.UpdatedAt = parseTime(updated)
	return p, nil
}

func (s *Store) GetProductByID(ctx context.Context, merchantID, id string) (domain.Product, error) {
	return scanProduct(s.db.QueryRowContext(ctx, `SELECT id, merchant_id, sku, name, category, price_cents, cost_cents, stock, min_stock, updated_at FROM products WHERE merchant_id=? AND id=?`, merchantID, id))
}

func (s *Store) ListProductsByMerchant(ctx context.Context, merchantID string) ([]domain.Product, error) {
	rows, err := s.db.QueryContext(ctx, `SELECT id, merchant_id, sku, name, category, price_cents, cost_cents, stock, min_stock, updated_at FROM products WHERE merchant_id=? ORDER BY name ASC`, merchantID)
	if err != nil {
		return nil, err
	}
	defer rows.Close()
	out := make([]domain.Product, 0)
	for rows.Next() {
		p, err := scanProduct(rows)
		if err != nil {
			return nil, err
		}
		out = append(out, p)
	}
	return out, rows.Err()
}

// --- CustomerRepo ---

func (s *Store) CreateCustomer(ctx context.Context, c domain.Customer) error {
	_, err := s.db.ExecContext(ctx, `
		INSERT INTO customers (id, merchant_id, name, phone, credit_limit_cents, debt_cents, updated_at)
		VALUES (?, ?, ?, ?, ?, ?, ?)`,
		c.ID, c.MerchantID, c.Name, c.Phone, c.CreditLimitCents, c.DebtCents, c.UpdatedAt.UTC().Format(time.RFC3339Nano))
	return err
}

func (s *Store) UpdateCustomer(ctx context.Context, c domain.Customer) error {
	res, err := s.db.ExecContext(ctx, `
		UPDATE customers SET name=?, phone=?, credit_limit_cents=?, debt_cents=?, updated_at=?
		WHERE id=? AND merchant_id=?`,
		c.Name, c.Phone, c.CreditLimitCents, c.DebtCents, c.UpdatedAt.UTC().Format(time.RFC3339Nano), c.ID, c.MerchantID)
	if err != nil {
		return err
	}
	if n, _ := res.RowsAffected(); n == 0 {
		return domain.ErrNotFound
	}
	return nil
}

func scanCustomer(scanner interface{ Scan(...any) error }) (domain.Customer, error) {
	var c domain.Customer
	var updated string
	err := scanner.Scan(&c.ID, &c.MerchantID, &c.Name, &c.Phone, &c.CreditLimitCents, &c.DebtCents, &updated)
	if errors.Is(err, sql.ErrNoRows) {
		return domain.Customer{}, domain.ErrNotFound
	}
	if err != nil {
		return domain.Customer{}, err
	}
	c.UpdatedAt = parseTime(updated)
	return c, nil
}

func (s *Store) GetCustomerByID(ctx context.Context, merchantID, id string) (domain.Customer, error) {
	return scanCustomer(s.db.QueryRowContext(ctx, `SELECT id, merchant_id, name, phone, credit_limit_cents, debt_cents, updated_at FROM customers WHERE merchant_id=? AND id=?`, merchantID, id))
}

func (s *Store) ListCustomersByMerchant(ctx context.Context, merchantID string) ([]domain.Customer, error) {
	rows, err := s.db.QueryContext(ctx, `SELECT id, merchant_id, name, phone, credit_limit_cents, debt_cents, updated_at FROM customers WHERE merchant_id=? ORDER BY name ASC`, merchantID)
	if err != nil {
		return nil, err
	}
	defer rows.Close()
	out := make([]domain.Customer, 0)
	for rows.Next() {
		c, err := scanCustomer(rows)
		if err != nil {
			return nil, err
		}
		out = append(out, c)
	}
	return out, rows.Err()
}

// --- ShiftRepo ---

func (s *Store) CreateShift(ctx context.Context, sh domain.Shift) error {
	_, err := s.db.ExecContext(ctx, `
		INSERT INTO shifts (id, merchant_id, operator_id, operator_name, opening_cash_cents, expected_cash_cents, counted_cash_cents, variance_cents, status, opened_at)
		VALUES (?, ?, ?, ?, ?, 0, 0, 0, ?, ?)`,
		sh.ID, sh.MerchantID, sh.OperatorID, sh.OperatorName, sh.OpeningCashCents, string(sh.Status), sh.OpenedAt.UTC().Format(time.RFC3339Nano))
	return err
}

func scanShift(scanner interface{ Scan(...any) error }) (domain.Shift, error) {
	var sh domain.Shift
	var status, opened string
	var closed sql.NullString
	err := scanner.Scan(&sh.ID, &sh.MerchantID, &sh.OperatorID, &sh.OperatorName, &sh.OpeningCashCents, &sh.ExpectedCashCents, &sh.CountedCashCents, &sh.VarianceCents, &status, &opened, &closed)
	if errors.Is(err, sql.ErrNoRows) {
		return domain.Shift{}, domain.ErrNotFound
	}
	if err != nil {
		return domain.Shift{}, err
	}
	sh.Status = domain.ShiftStatus(status)
	sh.OpenedAt = parseTime(opened)
	if closed.Valid && closed.String != "" {
		t := parseTime(closed.String)
		sh.ClosedAt = &t
	}
	return sh, nil
}

func (s *Store) GetOpenShiftByMerchant(ctx context.Context, merchantID string) (domain.Shift, error) {
	return scanShift(s.db.QueryRowContext(ctx, `
		SELECT id, merchant_id, operator_id, operator_name, opening_cash_cents, expected_cash_cents, counted_cash_cents, variance_cents, status, opened_at, closed_at
		FROM shifts WHERE merchant_id=? AND status='OPEN' LIMIT 1`, merchantID))
}

func (s *Store) CloseShift(ctx context.Context, sh domain.Shift) error {
	closedStr := ""
	if sh.ClosedAt != nil {
		closedStr = sh.ClosedAt.UTC().Format(time.RFC3339Nano)
	}
	_, err := s.db.ExecContext(ctx, `
		UPDATE shifts SET expected_cash_cents=?, counted_cash_cents=?, variance_cents=?, status=?, closed_at=?
		WHERE id=? AND merchant_id=?`,
		sh.ExpectedCashCents, sh.CountedCashCents, sh.VarianceCents, string(sh.Status), closedStr, sh.ID, sh.MerchantID)
	return err
}

func (s *Store) ListShiftsByMerchant(ctx context.Context, merchantID string) ([]domain.Shift, error) {
	rows, err := s.db.QueryContext(ctx, `
		SELECT id, merchant_id, operator_id, operator_name, opening_cash_cents, expected_cash_cents, counted_cash_cents, variance_cents, status, opened_at, closed_at
		FROM shifts WHERE merchant_id=? ORDER BY opened_at DESC`, merchantID)
	if err != nil {
		return nil, err
	}
	defer rows.Close()
	out := make([]domain.Shift, 0)
	for rows.Next() {
		sh, err := scanShift(rows)
		if err != nil {
			return nil, err
		}
		out = append(out, sh)
	}
	return out, rows.Err()
}

// --- SaleRepo ---

func (s *Store) CreateSale(ctx context.Context, sl domain.Sale) error {
	tx, err := s.db.BeginTx(ctx, nil)
	if err != nil {
		return err
	}
	defer func() { _ = tx.Rollback() }()

	off := 0
	if sl.OfflineQueued {
		off = 1
	}
	var paidStr sql.NullString
	if sl.PaidAt != nil {
		paidStr = sql.NullString{String: sl.PaidAt.UTC().Format(time.RFC3339Nano), Valid: true}
	}
	_, err = tx.ExecContext(ctx, `
		INSERT INTO sales (id, merchant_id, shift_id, operator_id, customer_id, idempotency_key, total_cents, method, status, qr_transaction_id, qr_payload, offline_queued, created_at, paid_at)
		VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)`,
		sl.ID, sl.MerchantID, sl.ShiftID, sl.OperatorID, sl.CustomerID, sl.IdempotencyKey, sl.TotalCents, string(sl.Method), string(sl.Status), sl.QRTransactionID, sl.QRPayload, off, sl.CreatedAt.UTC().Format(time.RFC3339Nano), paidStr)
	if err != nil {
		return err
	}
	for _, it := range sl.Items {
		_, err = tx.ExecContext(ctx, `
			INSERT INTO sale_items (sale_id, product_id, product_name, quantity, unit_price_cents, subtotal_cents)
			VALUES (?, ?, ?, ?, ?, ?)`,
			sl.ID, it.ProductID, it.ProductName, it.Quantity, it.UnitPriceCents, it.SubtotalCents)
		if err != nil {
			return err
		}
	}
	return tx.Commit()
}

func scanSale(scanner interface{ Scan(...any) error }) (domain.Sale, error) {
	var sl domain.Sale
	var method, status, created string
	var paid sql.NullString
	var off int
	err := scanner.Scan(&sl.ID, &sl.MerchantID, &sl.ShiftID, &sl.OperatorID, &sl.CustomerID, &sl.IdempotencyKey, &sl.TotalCents, &method, &status, &sl.QRTransactionID, &sl.QRPayload, &off, &created, &paid)
	if errors.Is(err, sql.ErrNoRows) {
		return domain.Sale{}, domain.ErrNotFound
	}
	if err != nil {
		return domain.Sale{}, err
	}
	sl.Method = domain.PaymentMethod(method)
	sl.Status = domain.SaleStatus(status)
	sl.OfflineQueued = off == 1
	sl.CreatedAt = parseTime(created)
	if paid.Valid && paid.String != "" {
		t := parseTime(paid.String)
		sl.PaidAt = &t
	}
	return sl, nil
}

func (s *Store) loadSaleItems(ctx context.Context, saleID string) ([]domain.SaleItem, error) {
	rows, err := s.db.QueryContext(ctx, `SELECT product_id, product_name, quantity, unit_price_cents, subtotal_cents FROM sale_items WHERE sale_id=?`, saleID)
	if err != nil {
		return nil, err
	}
	defer rows.Close()
	out := make([]domain.SaleItem, 0)
	for rows.Next() {
		var it domain.SaleItem
		if err := rows.Scan(&it.ProductID, &it.ProductName, &it.Quantity, &it.UnitPriceCents, &it.SubtotalCents); err != nil {
			return nil, err
		}
		out = append(out, it)
	}
	return out, rows.Err()
}

func (s *Store) GetSaleByID(ctx context.Context, id string) (domain.Sale, error) {
	sl, err := scanSale(s.db.QueryRowContext(ctx, `
		SELECT id, merchant_id, shift_id, operator_id, customer_id, idempotency_key, total_cents, method, status, qr_transaction_id, qr_payload, offline_queued, created_at, paid_at
		FROM sales WHERE id=?`, id))
	if err != nil {
		return domain.Sale{}, err
	}
	sl.Items, _ = s.loadSaleItems(ctx, sl.ID)
	return sl, nil
}

func (s *Store) GetSaleByIdempotencyKey(ctx context.Context, merchantID, key string) (domain.Sale, error) {
	return scanSale(s.db.QueryRowContext(ctx, `
		SELECT id, merchant_id, shift_id, operator_id, customer_id, idempotency_key, total_cents, method, status, qr_transaction_id, qr_payload, offline_queued, created_at, paid_at
		FROM sales WHERE merchant_id=? AND idempotency_key=?`, merchantID, key))
}

func (s *Store) GetSaleByQRTransactionID(ctx context.Context, txID string) (domain.Sale, error) {
	return scanSale(s.db.QueryRowContext(ctx, `
		SELECT id, merchant_id, shift_id, operator_id, customer_id, idempotency_key, total_cents, method, status, qr_transaction_id, qr_payload, offline_queued, created_at, paid_at
		FROM sales WHERE qr_transaction_id=?`, txID))
}

func (s *Store) MarkSalePaid(ctx context.Context, saleID string, paidAt time.Time) error {
	_, err := s.db.ExecContext(ctx, `UPDATE sales SET status='PAID', paid_at=? WHERE id=?`, paidAt.UTC().Format(time.RFC3339Nano), saleID)
	return err
}

func (s *Store) listSalesQuery(ctx context.Context, query string, args ...any) ([]domain.Sale, error) {
	rows, err := s.db.QueryContext(ctx, query, args...)
	if err != nil {
		return nil, err
	}
	defer rows.Close()
	out := make([]domain.Sale, 0)
	for rows.Next() {
		sl, err := scanSale(rows)
		if err != nil {
			return nil, err
		}
		out = append(out, sl)
	}
	return out, rows.Err()
}

func (s *Store) ListSalesByShift(ctx context.Context, merchantID, shiftID string) ([]domain.Sale, error) {
	return s.listSalesQuery(ctx, `
		SELECT id, merchant_id, shift_id, operator_id, customer_id, idempotency_key, total_cents, method, status, qr_transaction_id, qr_payload, offline_queued, created_at, paid_at
		FROM sales WHERE merchant_id=? AND shift_id=? ORDER BY created_at DESC`, merchantID, shiftID)
}

func (s *Store) ListSalesByMerchant(ctx context.Context, merchantID string) ([]domain.Sale, error) {
	return s.listSalesQuery(ctx, `
		SELECT id, merchant_id, shift_id, operator_id, customer_id, idempotency_key, total_cents, method, status, qr_transaction_id, qr_payload, offline_queued, created_at, paid_at
		FROM sales WHERE merchant_id=? ORDER BY created_at DESC`, merchantID)
}

func (s *Store) SumCashSalesByShift(ctx context.Context, shiftID string) (int64, error) {
	var sum sql.NullInt64
	err := s.db.QueryRowContext(ctx, `SELECT COALESCE(SUM(total_cents), 0) FROM sales WHERE shift_id=? AND method='CASH' AND status='PAID'`, shiftID).Scan(&sum)
	return sum.Int64, err
}

func (s *Store) SumMonthlyPaidSales(ctx context.Context, merchantID string, year int, month time.Month) (int64, error) {
	prefix := fmt.Sprintf("%04d-%02d-", year, int(month))
	var sum sql.NullInt64
	err := s.db.QueryRowContext(ctx, `
		SELECT COALESCE(SUM(total_cents), 0)
		FROM sales
		WHERE merchant_id=? AND status='PAID' AND substr(created_at, 1, 8)=?`, merchantID, prefix).Scan(&sum)
	return sum.Int64, err
}

// --- AuditRepo ---

func (s *Store) LogAudit(ctx context.Context, ev domain.AuditEvent) error {
	_, err := s.db.ExecContext(ctx, `
		INSERT INTO audit_events (id, merchant_id, actor_id, actor_role, action, details, created_at)
		VALUES (?, ?, ?, ?, ?, ?, ?)`,
		ev.ID, ev.MerchantID, ev.ActorID, string(ev.ActorRole), ev.Action, ev.Details, ev.CreatedAt.UTC().Format(time.RFC3339Nano))
	return err
}

func (s *Store) ListAuditByMerchant(ctx context.Context, merchantID string, limit int) ([]domain.AuditEvent, error) {
	rows, err := s.db.QueryContext(ctx, `
		SELECT id, merchant_id, actor_id, actor_role, action, details, created_at
		FROM audit_events WHERE merchant_id=? ORDER BY created_at DESC LIMIT ?`, merchantID, limit)
	if err != nil {
		return nil, err
	}
	defer rows.Close()
	out := make([]domain.AuditEvent, 0)
	for rows.Next() {
		var ev domain.AuditEvent
		var role, created string
		if err := rows.Scan(&ev.ID, &ev.MerchantID, &ev.ActorID, &role, &ev.Action, &ev.Details, &created); err != nil {
			return nil, err
		}
		ev.ActorRole = domain.Role(role)
		ev.CreatedAt = parseTime(created)
		out = append(out, ev)
	}
	return out, rows.Err()
}

func (s *Store) CreatePayOut(ctx context.Context, p domain.PayOutRecord) error {
	_, err := s.db.ExecContext(ctx, `
		INSERT INTO payouts (id, merchant_id, amount_cents, destination, status, created_at)
		VALUES (?, ?, ?, ?, ?, ?)`,
		p.ID, p.MerchantID, p.AmountCents, p.Destination, p.Status, p.CreatedAt.UTC().Format(time.RFC3339Nano))
	return err
}

func (s *Store) ListPayOuts(ctx context.Context, merchantID string) ([]domain.PayOutRecord, error) {
	rows, err := s.db.QueryContext(ctx, `SELECT id, merchant_id, amount_cents, destination, status, created_at FROM payouts WHERE merchant_id=? ORDER BY created_at DESC`, merchantID)
	if err != nil {
		return nil, err
	}
	defer rows.Close()
	out := make([]domain.PayOutRecord, 0)
	for rows.Next() {
		var p domain.PayOutRecord
		var created string
		if err := rows.Scan(&p.ID, &p.MerchantID, &p.AmountCents, &p.Destination, &p.Status, &created); err != nil {
			return nil, err
		}
		p.CreatedAt = parseTime(created)
		out = append(out, p)
	}
	return out, rows.Err()
}
