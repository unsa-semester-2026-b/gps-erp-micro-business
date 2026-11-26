package sqlite

import (
	"database/sql"
	"fmt"

	_ "modernc.org/sqlite"
)

func Open(dsn string) (*sql.DB, error) {
	db, err := sql.Open("sqlite", dsn)
	if err != nil {
		return nil, err
	}
	// Single open connection avoids SQLITE_BUSY across concurrent HTTP/WS handlers.
	db.SetMaxOpenConns(1)

	pragmas := []string{
		"PRAGMA foreign_keys = ON;",
		"PRAGMA journal_mode = WAL;",
		"PRAGMA busy_timeout = 5000;",
	}
	for _, p := range pragmas {
		if _, err := db.Exec(p); err != nil {
			_ = db.Close()
			return nil, fmt.Errorf("sqlite pragma %s: %w", p, err)
		}
	}
	if err := migrate(db); err != nil {
		_ = db.Close()
		return nil, err
	}
	return db, nil
}

func migrate(db *sql.DB) error {
	schema := `
CREATE TABLE IF NOT EXISTS merchants (
	id TEXT PRIMARY KEY,
	business_name TEXT NOT NULL,
	owner_name TEXT NOT NULL,
	owner_dni TEXT NOT NULL,
	phone TEXT NOT NULL,
	email TEXT NOT NULL,
	rus_category INTEGER NOT NULL,
	kyc_status TEXT NOT NULL,
	segregated_cci TEXT NOT NULL,
	balance_cents INTEGER NOT NULL DEFAULT 0,
	withdrawal_pin_hash TEXT NOT NULL,
	created_at TEXT NOT NULL
);

CREATE TABLE IF NOT EXISTS users (
	id TEXT PRIMARY KEY,
	merchant_id TEXT NOT NULL REFERENCES merchants(id),
	username TEXT NOT NULL UNIQUE,
	full_name TEXT NOT NULL,
	role TEXT NOT NULL,
	password_hash TEXT NOT NULL,
	active INTEGER NOT NULL DEFAULT 1,
	created_at TEXT NOT NULL
);

CREATE TABLE IF NOT EXISTS products (
	id TEXT PRIMARY KEY,
	merchant_id TEXT NOT NULL REFERENCES merchants(id),
	sku TEXT NOT NULL,
	name TEXT NOT NULL,
	category TEXT NOT NULL,
	price_cents INTEGER NOT NULL,
	cost_cents INTEGER NOT NULL,
	stock INTEGER NOT NULL,
	min_stock INTEGER NOT NULL,
	updated_at TEXT NOT NULL
);

CREATE TABLE IF NOT EXISTS customers (
	id TEXT PRIMARY KEY,
	merchant_id TEXT NOT NULL REFERENCES merchants(id),
	name TEXT NOT NULL,
	phone TEXT NOT NULL,
	credit_limit_cents INTEGER NOT NULL,
	debt_cents INTEGER NOT NULL DEFAULT 0,
	updated_at TEXT NOT NULL
);

CREATE TABLE IF NOT EXISTS shifts (
	id TEXT PRIMARY KEY,
	merchant_id TEXT NOT NULL REFERENCES merchants(id),
	operator_id TEXT NOT NULL,
	operator_name TEXT NOT NULL,
	opening_cash_cents INTEGER NOT NULL,
	expected_cash_cents INTEGER NOT NULL DEFAULT 0,
	counted_cash_cents INTEGER NOT NULL DEFAULT 0,
	variance_cents INTEGER NOT NULL DEFAULT 0,
	status TEXT NOT NULL,
	opened_at TEXT NOT NULL,
	closed_at TEXT
);

CREATE TABLE IF NOT EXISTS sales (
	id TEXT PRIMARY KEY,
	merchant_id TEXT NOT NULL REFERENCES merchants(id),
	shift_id TEXT NOT NULL,
	operator_id TEXT NOT NULL,
	customer_id TEXT NOT NULL DEFAULT '',
	idempotency_key TEXT NOT NULL,
	total_cents INTEGER NOT NULL,
	method TEXT NOT NULL,
	status TEXT NOT NULL,
	qr_transaction_id TEXT NOT NULL DEFAULT '',
	qr_payload TEXT NOT NULL DEFAULT '',
	offline_queued INTEGER NOT NULL DEFAULT 0,
	created_at TEXT NOT NULL,
	paid_at TEXT,
	UNIQUE(merchant_id, idempotency_key)
);

CREATE TABLE IF NOT EXISTS sale_items (
	id INTEGER PRIMARY KEY AUTOINCREMENT,
	sale_id TEXT NOT NULL REFERENCES sales(id),
	product_id TEXT NOT NULL,
	product_name TEXT NOT NULL,
	quantity INTEGER NOT NULL,
	unit_price_cents INTEGER NOT NULL,
	subtotal_cents INTEGER NOT NULL
);

CREATE TABLE IF NOT EXISTS audit_events (
	id TEXT PRIMARY KEY,
	merchant_id TEXT NOT NULL REFERENCES merchants(id),
	actor_id TEXT NOT NULL,
	actor_role TEXT NOT NULL,
	action TEXT NOT NULL,
	details TEXT NOT NULL,
	created_at TEXT NOT NULL
);

CREATE TABLE IF NOT EXISTS payouts (
	id TEXT PRIMARY KEY,
	merchant_id TEXT NOT NULL REFERENCES merchants(id),
	amount_cents INTEGER NOT NULL,
	destination TEXT NOT NULL,
	status TEXT NOT NULL,
	created_at TEXT NOT NULL
);
`
	_, err := db.Exec(schema)
	return err
}
