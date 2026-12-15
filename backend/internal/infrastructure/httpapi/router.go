package httpapi

import (
	"context"
	"encoding/json"
	"errors"
	"io"
	"net/http"
	"strings"
	"time"

	"github.com/unsa-semester-2026-b/gps-erp-micro-business/backend/internal/application"
	"github.com/unsa-semester-2026-b/gps-erp-micro-business/backend/internal/domain"
	"github.com/unsa-semester-2026-b/gps-erp-micro-business/backend/internal/infrastructure/ws"
)

type Server struct {
	authUC      *application.AuthUseCase
	posUC       *application.POSUseCase
	invFiadosUC *application.InventoryFiadosUseCase
	shiftRusUC  *application.ShiftTreasuryRUSUseCase
	tokens      domain.TokenService
	verifier    domain.WebhookVerifier
	hub         *ws.Hub
	resetFn     func(context.Context) error
}

func NewServer(
	authUC *application.AuthUseCase,
	posUC *application.POSUseCase,
	invFiadosUC *application.InventoryFiadosUseCase,
	shiftRusUC *application.ShiftTreasuryRUSUseCase,
	tokens domain.TokenService,
	verifier domain.WebhookVerifier,
	hub *ws.Hub,
	resetFn ...func(context.Context) error,
) http.Handler {
	var rf func(context.Context) error
	if len(resetFn) > 0 {
		rf = resetFn[0]
	}
	s := &Server{
		authUC:      authUC,
		posUC:       posUC,
		invFiadosUC: invFiadosUC,
		shiftRusUC:  shiftRusUC,
		tokens:      tokens,
		verifier:    verifier,
		hub:         hub,
		resetFn:     rf,
	}

	mux := http.NewServeMux()
	mux.HandleFunc("GET /health", s.handleHealth)
	mux.HandleFunc("GET /ws", s.handleWS)

	mux.HandleFunc("POST /api/v1/onboarding/register", s.handleRegister)
	mux.HandleFunc("POST /api/v1/auth/login", s.handleLogin)

	mux.HandleFunc("GET /api/v1/staff", s.withAuth(s.handleListOperators))
	mux.HandleFunc("POST /api/v1/staff", s.withAuth(s.handleCreateOperator))

	mux.HandleFunc("GET /api/v1/products", s.withAuth(s.handleListProducts))
	mux.HandleFunc("POST /api/v1/products", s.withAuth(s.handleCreateProduct))
	mux.HandleFunc("PATCH /api/v1/products/{id}", s.withAuth(s.handleUpdateProduct))
	mux.HandleFunc("GET /api/v1/products/alerts", s.withAuth(s.handleLowStockAlerts))

	mux.HandleFunc("GET /api/v1/customers", s.withAuth(s.handleListCustomers))
	mux.HandleFunc("POST /api/v1/customers", s.withAuth(s.handleCreateCustomer))
	mux.HandleFunc("POST /api/v1/customers/{id}/payments", s.withAuth(s.handleCustomerPayment))

	mux.HandleFunc("GET /api/v1/shifts/current", s.withAuth(s.handleCurrentShift))
	mux.HandleFunc("POST /api/v1/shifts/open", s.withAuth(s.handleOpenShift))
	mux.HandleFunc("POST /api/v1/shifts/close", s.withAuth(s.handleCloseShift))
	mux.HandleFunc("GET /api/v1/shifts/history", s.withAuth(s.handleShiftHistory))

	mux.HandleFunc("POST /api/v1/sales", s.withAuth(s.handleCreateSale))
	mux.HandleFunc("GET /api/v1/sales/current-shift", s.withAuth(s.handleCurrentShiftSales))
	mux.HandleFunc("POST /api/v1/sync/batch", s.withAuth(s.handleSyncBatch))

	mux.HandleFunc("POST /api/v1/webhooks/ligo", s.handleLigoWebhook)
	mux.HandleFunc("POST /api/v1/sandbox/ligo/simulate-pay", s.withAuth(s.handleSimulatePay))
	mux.HandleFunc("POST /api/v1/sandbox/ligo/simulate-fraud", s.withAuth(s.handleSimulateFraud))
	mux.HandleFunc("POST /api/v1/sandbox/reset", func(w http.ResponseWriter, r *http.Request) {
		if s.resetFn == nil {
			writeError(w, domain.ErrNotFound)
			return
		}
		if err := s.resetFn(r.Context()); err != nil {
			writeError(w, err)
			return
		}
		writeJSON(w, http.StatusOK, map[string]bool{"reset": true})
	})

	mux.HandleFunc("GET /api/v1/treasury", s.withAuth(s.handleTreasury))
	mux.HandleFunc("POST /api/v1/treasury/payout", s.withAuth(s.handlePayOut))
	mux.HandleFunc("GET /api/v1/tax/rus-status", s.withAuth(s.handleRUSStatus))

	return withCORS(mux)
}

func withCORS(next http.Handler) http.Handler {
	return http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		w.Header().Set("Access-Control-Allow-Origin", "*")
		w.Header().Set("Access-Control-Allow-Headers", "Authorization, Content-Type, X-Ligo-Signature")
		w.Header().Set("Access-Control-Allow-Methods", "GET, POST, PATCH, PUT, DELETE, OPTIONS")
		if r.Method == http.MethodOptions {
			w.WriteHeader(http.StatusNoContent)
			return
		}
		next.ServeHTTP(w, r)
	})
}

func (s *Server) withAuth(fn func(http.ResponseWriter, *http.Request, domain.AuthClaims)) http.HandlerFunc {
	return func(w http.ResponseWriter, r *http.Request) {
		authz := r.Header.Get("Authorization")
		if !strings.HasPrefix(authz, "Bearer ") {
			writeError(w, domain.ErrUnauthorized)
			return
		}
		claims, err := s.tokens.Verify(strings.TrimPrefix(authz, "Bearer "))
		if err != nil {
			writeError(w, err)
			return
		}
		fn(w, r, claims)
	}
}

func writeJSON(w http.ResponseWriter, status int, data any) {
	w.Header().Set("Content-Type", "application/json")
	w.WriteHeader(status)
	_ = json.NewEncoder(w).Encode(data)
}

func writeError(w http.ResponseWriter, err error) {
	status := http.StatusInternalServerError
	switch {
	case errors.Is(err, domain.ErrUnauthorized), errors.Is(err, domain.ErrInvalidSignature):
		status = http.StatusUnauthorized
	case errors.Is(err, domain.ErrForbidden):
		status = http.StatusForbidden
	case errors.Is(err, domain.ErrNotFound):
		status = http.StatusNotFound
	case errors.Is(err, domain.ErrConflict), errors.Is(err, domain.ErrShiftAlreadyOpen):
		status = http.StatusConflict
	case errors.Is(err, domain.ErrValidation),
		errors.Is(err, domain.ErrInsufficientStock),
		errors.Is(err, domain.ErrCreditLimitExceeded),
		errors.Is(err, domain.ErrMaxOperatorsReached),
		errors.Is(err, domain.ErrNoOpenShift):
		status = http.StatusBadRequest
	}
	writeJSON(w, status, map[string]string{"error": err.Error()})
}

func decodeJSON(r *http.Request, dst any) error {
	defer r.Body.Close()
	if err := json.NewDecoder(r.Body).Decode(dst); err != nil {
		return domain.ErrValidation
	}
	return nil
}

func (s *Server) handleHealth(w http.ResponseWriter, _ *http.Request) {
	writeJSON(w, http.StatusOK, map[string]string{"status": "ok", "service": "microerp-fintech-go"})
}

func (s *Server) handleWS(w http.ResponseWriter, r *http.Request) {
	tok := r.URL.Query().Get("token")
	claims, err := s.tokens.Verify(tok)
	if err != nil {
		writeError(w, err)
		return
	}
	s.hub.ServeWS(w, r, claims.MerchantID)
}

func (s *Server) handleRegister(w http.ResponseWriter, r *http.Request) {
	var in application.OnboardingInput
	if err := decodeJSON(r, &in); err != nil {
		writeError(w, err)
		return
	}
	res, err := s.authUC.OnboardingRegister(r.Context(), in)
	if err != nil {
		writeError(w, err)
		return
	}
	writeJSON(w, http.StatusCreated, res)
}

func (s *Server) handleLogin(w http.ResponseWriter, r *http.Request) {
	var in struct {
		Username string `json:"username"`
		Password string `json:"password"`
	}
	if err := decodeJSON(r, &in); err != nil {
		writeError(w, err)
		return
	}
	res, err := s.authUC.Login(r.Context(), in.Username, in.Password)
	if err != nil {
		writeError(w, err)
		return
	}
	writeJSON(w, http.StatusOK, res)
}

func (s *Server) handleListOperators(w http.ResponseWriter, r *http.Request, claims domain.AuthClaims) {
	ops, err := s.authUC.ListOperators(r.Context(), claims)
	if err != nil {
		writeError(w, err)
		return
	}
	writeJSON(w, http.StatusOK, ops)
}

func (s *Server) handleCreateOperator(w http.ResponseWriter, r *http.Request, claims domain.AuthClaims) {
	var in application.CreateOperatorInput
	if err := decodeJSON(r, &in); err != nil {
		writeError(w, err)
		return
	}
	op, err := s.authUC.CreateOperator(r.Context(), claims, in)
	if err != nil {
		writeError(w, err)
		return
	}
	writeJSON(w, http.StatusCreated, op)
}

func (s *Server) handleListProducts(w http.ResponseWriter, r *http.Request, claims domain.AuthClaims) {
	res, err := s.invFiadosUC.ListProducts(r.Context(), claims)
	if err != nil {
		writeError(w, err)
		return
	}
	writeJSON(w, http.StatusOK, res)
}

func (s *Server) handleCreateProduct(w http.ResponseWriter, r *http.Request, claims domain.AuthClaims) {
	var in application.ProductInput
	if err := decodeJSON(r, &in); err != nil {
		writeError(w, err)
		return
	}
	res, err := s.invFiadosUC.CreateProduct(r.Context(), claims, in)
	if err != nil {
		writeError(w, err)
		return
	}
	writeJSON(w, http.StatusCreated, res)
}

func (s *Server) handleUpdateProduct(w http.ResponseWriter, r *http.Request, claims domain.AuthClaims) {
	var in application.ProductInput
	if err := decodeJSON(r, &in); err != nil {
		writeError(w, err)
		return
	}
	res, err := s.invFiadosUC.UpdateProduct(r.Context(), claims, r.PathValue("id"), in)
	if err != nil {
		writeError(w, err)
		return
	}
	writeJSON(w, http.StatusOK, res)
}

func (s *Server) handleLowStockAlerts(w http.ResponseWriter, r *http.Request, claims domain.AuthClaims) {
	res, err := s.invFiadosUC.ListLowStockAlerts(r.Context(), claims)
	if err != nil {
		writeError(w, err)
		return
	}
	writeJSON(w, http.StatusOK, res)
}

func (s *Server) handleListCustomers(w http.ResponseWriter, r *http.Request, claims domain.AuthClaims) {
	res, err := s.invFiadosUC.ListCustomers(r.Context(), claims)
	if err != nil {
		writeError(w, err)
		return
	}
	writeJSON(w, http.StatusOK, res)
}

func (s *Server) handleCreateCustomer(w http.ResponseWriter, r *http.Request, claims domain.AuthClaims) {
	var in application.CustomerInput
	if err := decodeJSON(r, &in); err != nil {
		writeError(w, err)
		return
	}
	res, err := s.invFiadosUC.CreateCustomer(r.Context(), claims, in)
	if err != nil {
		writeError(w, err)
		return
	}
	writeJSON(w, http.StatusCreated, res)
}

func (s *Server) handleCustomerPayment(w http.ResponseWriter, r *http.Request, claims domain.AuthClaims) {
	var in struct {
		AmountCents int64 `json:"amount_cents"`
	}
	if err := decodeJSON(r, &in); err != nil {
		writeError(w, err)
		return
	}
	res, err := s.invFiadosUC.RecordPayment(r.Context(), claims, r.PathValue("id"), in.AmountCents)
	if err != nil {
		writeError(w, err)
		return
	}
	writeJSON(w, http.StatusOK, res)
}

func (s *Server) handleCurrentShift(w http.ResponseWriter, r *http.Request, claims domain.AuthClaims) {
	res, err := s.shiftRusUC.GetCurrentShift(r.Context(), claims)
	if err != nil {
		writeError(w, err)
		return
	}
	writeJSON(w, http.StatusOK, res)
}

func (s *Server) handleOpenShift(w http.ResponseWriter, r *http.Request, claims domain.AuthClaims) {
	var in struct {
		OpeningCashCents int64 `json:"opening_cash_cents"`
	}
	if err := decodeJSON(r, &in); err != nil {
		writeError(w, err)
		return
	}
	res, err := s.shiftRusUC.OpenShift(r.Context(), claims, in.OpeningCashCents)
	if err != nil {
		writeError(w, err)
		return
	}
	writeJSON(w, http.StatusCreated, res)
}

func (s *Server) handleCloseShift(w http.ResponseWriter, r *http.Request, claims domain.AuthClaims) {
	var in struct {
		CountedCashCents int64 `json:"counted_cash_cents"`
	}
	if err := decodeJSON(r, &in); err != nil {
		writeError(w, err)
		return
	}
	res, err := s.shiftRusUC.BlindCloseShift(r.Context(), claims, in.CountedCashCents)
	if err != nil {
		writeError(w, err)
		return
	}
	writeJSON(w, http.StatusOK, res)
}

func (s *Server) handleShiftHistory(w http.ResponseWriter, r *http.Request, claims domain.AuthClaims) {
	res, err := s.shiftRusUC.ListShiftHistory(r.Context(), claims)
	if err != nil {
		writeError(w, err)
		return
	}
	writeJSON(w, http.StatusOK, res)
}

func (s *Server) handleCreateSale(w http.ResponseWriter, r *http.Request, claims domain.AuthClaims) {
	var in application.CreateSaleInput
	if err := decodeJSON(r, &in); err != nil {
		writeError(w, err)
		return
	}
	res, err := s.posUC.CreateSale(r.Context(), claims, in)
	if err != nil {
		writeError(w, err)
		return
	}
	writeJSON(w, http.StatusCreated, res)
}

func (s *Server) handleCurrentShiftSales(w http.ResponseWriter, r *http.Request, claims domain.AuthClaims) {
	res, err := s.posUC.ListCurrentShiftSales(r.Context(), claims)
	if err != nil {
		writeError(w, err)
		return
	}
	writeJSON(w, http.StatusOK, res)
}

func (s *Server) handleSyncBatch(w http.ResponseWriter, r *http.Request, claims domain.AuthClaims) {
	var in application.SyncBatchInput
	if err := decodeJSON(r, &in); err != nil {
		writeError(w, err)
		return
	}
	res, err := s.shiftRusUC.SyncOfflineBatch(r.Context(), claims, in)
	if err != nil {
		writeError(w, err)
		return
	}
	writeJSON(w, http.StatusOK, res)
}

func (s *Server) handleLigoWebhook(w http.ResponseWriter, r *http.Request) {
	defer r.Body.Close()
	raw, err := io.ReadAll(r.Body)
	if err != nil {
		writeError(w, domain.ErrValidation)
		return
	}
	sig := r.Header.Get("X-Ligo-Signature")
	sale, err := s.posUC.ProcessLigoWebhook(r.Context(), raw, sig)
	if err != nil {
		writeError(w, err)
		return
	}
	writeJSON(w, http.StatusOK, map[string]any{"received": true, "sale": sale})
}

func (s *Server) handleSimulatePay(w http.ResponseWriter, r *http.Request, _ domain.AuthClaims) {
	var in struct {
		TransactionID string `json:"transaction_id"`
		AmountCents   int64  `json:"amount_cents"`
		PayerWallet   string `json:"payer_wallet"`
	}
	if err := decodeJSON(r, &in); err != nil {
		writeError(w, err)
		return
	}
	if in.PayerWallet == "" {
		in.PayerWallet = "Yape"
	}
	payloadBytes, _ := json.Marshal(application.LigoWebhookPayload{
		TransactionID: in.TransactionID,
		Status:        "PAID",
		AmountCents:   in.AmountCents,
		PayerWallet:   in.PayerWallet,
		Timestamp:     time.Now().UTC().Format(time.RFC3339),
	})
	sig := s.verifier.SignPayload(payloadBytes)
	sale, err := s.posUC.ProcessLigoWebhook(r.Context(), payloadBytes, sig)
	if err != nil {
		writeError(w, err)
		return
	}
	writeJSON(w, http.StatusOK, sale)
}

func (s *Server) handleSimulateFraud(w http.ResponseWriter, r *http.Request, _ domain.AuthClaims) {
	var in struct {
		TransactionID string `json:"transaction_id"`
		AmountCents   int64  `json:"amount_cents"`
	}
	if err := decodeJSON(r, &in); err != nil {
		writeError(w, err)
		return
	}
	payloadBytes, _ := json.Marshal(application.LigoWebhookPayload{
		TransactionID: in.TransactionID,
		Status:        "PAID",
		AmountCents:   in.AmountCents,
		PayerWallet:   "FakeYapeApp",
		Timestamp:     time.Now().UTC().Format(time.RFC3339),
	})
	_, err := s.posUC.ProcessLigoWebhook(r.Context(), payloadBytes, "sha256=deadbeef00000000")
	writeError(w, err)
}

func (s *Server) handleTreasury(w http.ResponseWriter, r *http.Request, claims domain.AuthClaims) {
	res, err := s.shiftRusUC.GetTreasurySummary(r.Context(), claims)
	if err != nil {
		writeError(w, err)
		return
	}
	writeJSON(w, http.StatusOK, res)
}

func (s *Server) handlePayOut(w http.ResponseWriter, r *http.Request, claims domain.AuthClaims) {
	var in application.PayOutInput
	if err := decodeJSON(r, &in); err != nil {
		writeError(w, err)
		return
	}
	res, err := s.shiftRusUC.ExecutePayOut(r.Context(), claims, in)
	if err != nil {
		writeError(w, err)
		return
	}
	writeJSON(w, http.StatusCreated, res)
}

func (s *Server) handleRUSStatus(w http.ResponseWriter, r *http.Request, claims domain.AuthClaims) {
	res, err := s.shiftRusUC.GetRUSStatus(r.Context(), claims)
	if err != nil {
		writeError(w, err)
		return
	}
	writeJSON(w, http.StatusOK, res)
}
