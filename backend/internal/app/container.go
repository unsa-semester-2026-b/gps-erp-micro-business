package app

import (
	"context"
	"database/sql"
	"net/http"
	"time"

	"github.com/unsa-semester-2026-b/gps-erp-micro-business/backend/internal/application"
	"github.com/unsa-semester-2026-b/gps-erp-micro-business/backend/internal/domain"
	"github.com/unsa-semester-2026-b/gps-erp-micro-business/backend/internal/infrastructure/auth"
	"github.com/unsa-semester-2026-b/gps-erp-micro-business/backend/internal/infrastructure/httpapi"
	"github.com/unsa-semester-2026-b/gps-erp-micro-business/backend/internal/infrastructure/ligo"
	"github.com/unsa-semester-2026-b/gps-erp-micro-business/backend/internal/infrastructure/sqlite"
	"github.com/unsa-semester-2026-b/gps-erp-micro-business/backend/internal/infrastructure/ws"
)

type Container struct {
	DB          *sql.DB
	Handler     http.Handler
	Store       *sqlite.Store
	AuthUC      *application.AuthUseCase
	POSUC       *application.POSUseCase
	InvFiadosUC *application.InventoryFiadosUseCase
	ShiftRusUC  *application.ShiftTreasuryRUSUseCase
	LigoClient  *ligo.SandboxClient
}

func BuildContainer(dbPath, jwtSecret, hmacSecret string) (*Container, error) {
	db, err := sqlite.Open(dbPath)
	if err != nil {
		return nil, err
	}

	store := sqlite.NewStore(db)
	merchants := sqlite.MerchantAdapter{Store: store}
	users := sqlite.UserAdapter{Store: store}
	products := sqlite.ProductAdapter{Store: store}
	customers := sqlite.CustomerAdapter{Store: store}
	shifts := sqlite.ShiftAdapter{Store: store}
	sales := sqlite.SaleAdapter{Store: store}
	audits := sqlite.AuditAdapter{Store: store}

	authSvc := auth.NewService(jwtSecret)
	ligoSvc := ligo.NewSandboxClient(hmacSecret)
	hub := ws.NewHub()

	authUC := application.NewAuthUseCase(merchants, users, audits, ligoSvc, authSvc, authSvc)
	posUC := application.NewPOSUseCase(merchants, products, customers, shifts, sales, audits, ligoSvc, ligoSvc, hub)
	invFiadosUC := application.NewInventoryFiadosUseCase(products, customers, audits)
	shiftRusUC := application.NewShiftTreasuryRUSUseCase(merchants, shifts, sales, audits, ligoSvc, authSvc, posUC)

	c := &Container{
		DB:          db,
		Store:       store,
		AuthUC:      authUC,
		POSUC:       posUC,
		InvFiadosUC: invFiadosUC,
		ShiftRusUC:  shiftRusUC,
		LigoClient:  ligoSvc,
	}
	c.Handler = httpapi.NewServer(authUC, posUC, invFiadosUC, shiftRusUC, authSvc, ligoSvc, hub, func(ctx context.Context) error {
		return ResetDemoData(ctx, c)
	})
	return c, nil
}

// ResetDemoData wipes sandbox tables and re-seeds clean initial demo state.
func ResetDemoData(ctx context.Context, c *Container) error {
	tables := []string{
		"sale_items", "sales", "shifts", "audit_events",
		"payouts", "customers", "products", "users", "merchants",
	}
	for _, t := range tables {
		if _, err := c.DB.ExecContext(ctx, "DELETE FROM "+t); err != nil {
			return err
		}
	}
	return SeedDemoData(ctx, c)
}

// SeedDemoData populates a realistic Peruvian micro-commerce store if empty.
func SeedDemoData(ctx context.Context, c *Container) error {
	if _, err := c.Store.GetUserByUsername(ctx, "titular"); err == nil {
		return nil // Already seeded
	}

	session, err := c.AuthUC.OnboardingRegister(ctx, application.OnboardingInput{
		BusinessName:  "Bodega Don Pepe - Puesto 14",
		OwnerName:     "Pepe Quispe Mamani",
		OwnerDNI:      "29654321",
		Phone:         "959123456",
		Email:         "pepe@bodegadonpepe.pe",
		RUSCategory:   domain.RUSCategory1,
		Username:      "titular",
		Password:      "1234",
		WithdrawalPIN: "4321",
		KYCSelfieAck:  true,
	})
	if err != nil {
		return err
	}

	ownerClaims := domain.AuthClaims{
		UserID:     session.User.ID,
		MerchantID: session.Merchant.ID,
		Role:       domain.RoleOwner,
		FullName:   session.User.FullName,
	}

	clerk, err := c.AuthUC.CreateOperator(ctx, ownerClaims, application.CreateOperatorInput{
		Username: "cajero1",
		FullName: "Rosa Mendoza (Mostrador)",
		Password: "1234",
	})
	if err != nil {
		return err
	}
	clerkClaims := domain.AuthClaims{
		UserID:     clerk.ID,
		MerchantID: session.Merchant.ID,
		Role:       domain.RoleClerk,
		FullName:   clerk.FullName,
	}

	_, err = c.ShiftRusUC.OpenShift(ctx, clerkClaims, 10000) // S/ 100.00 opening float
	if err != nil {
		return err
	}

	demoProducts := []application.ProductInput{
		{SKU: "ARR-01", Name: "Arroz Extra 1kg", Category: "Abarrotes", PriceCents: 480, CostCents: 390, Stock: 25, MinStock: 5},
		{SKU: "ACE-01", Name: "Aceite Vegetal 1L", Category: "Abarrotes", PriceCents: 950, CostCents: 810, Stock: 4, MinStock: 3},
		{SKU: "AZU-01", Name: "Azúcar Rubia 1kg", Category: "Abarrotes", PriceCents: 420, CostCents: 350, Stock: 18, MinStock: 5},
		{SKU: "LEC-01", Name: "Leche Evaporada Tarro", Category: "Lácteos", PriceCents: 430, CostCents: 370, Stock: 30, MinStock: 8},
		{SKU: "GAS-01", Name: "Gaseosa Inka 1.5L", Category: "Bebidas", PriceCents: 750, CostCents: 600, Stock: 12, MinStock: 4},
		{SKU: "PAN-01", Name: "Bolsa 10 Panes", Category: "Panadería", PriceCents: 300, CostCents: 220, Stock: 20, MinStock: 5},
	}
	for _, p := range demoProducts {
		if _, err := c.InvFiadosUC.CreateProduct(ctx, ownerClaims, p); err != nil {
			return err
		}
	}

	_, _ = c.InvFiadosUC.CreateCustomer(ctx, ownerClaims, application.CustomerInput{
		Name:             "Sra. Carmen Flores (Puesto 22)",
		Phone:            "987654321",
		CreditLimitCents: 15000, // S/ 150.00
	})
	_, _ = c.InvFiadosUC.CreateCustomer(ctx, ownerClaims, application.CustomerInput{
		Name:             "Sr. Luis Torres (Estibador)",
		Phone:            "951222333",
		CreditLimitCents: 8000, // S/ 80.00
	})

	// Seed prior monthly paid sales totaling S/ 3,850.00 (77% of S/ 5,000 Cat 1 cap)
	// so live sales totaling >= S/ 150.00 cross the 80% Nuevo RUS alert threshold (S/ 4,000)!
	now := time.Now().UTC()
	seedSale := domain.Sale{
		ID:             "sal_seed_month_base",
		MerchantID:     session.Merchant.ID,
		ShiftID:        "shf_seed_prior",
		OperatorID:     session.User.ID,
		IdempotencyKey: "seed-monthly-volume-01",
		TotalCents:     385000,
		Method:         domain.MethodQRDynamic,
		Status:         domain.SalePaid,
		CreatedAt:      now,
		PaidAt:         &now,
	}
	if err := c.Store.CreateSale(ctx, seedSale); err != nil {
		return err
	}
	_, err = c.Store.UpdateMerchantBalance(ctx, session.Merchant.ID, 125000) // S/ 1,250.00 in EEDE account
	return err
}
