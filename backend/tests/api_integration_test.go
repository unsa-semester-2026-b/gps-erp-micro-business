package tests

import (
	"bytes"
	"context"
	"encoding/json"
	"net/http"
	"net/http/httptest"
	"path/filepath"
	"strings"
	"testing"
	"time"

	"github.com/gorilla/websocket"
	"github.com/unsa-semester-2026-b/gps-erp-micro-business/backend/internal/app"
	"github.com/unsa-semester-2026-b/gps-erp-micro-business/backend/internal/domain"
)

func TestFullAPIRBACWebSocketOfflineSyncAndRUS(t *testing.T) {
	dbPath := filepath.Join(t.TempDir(), "api_e2e.db")
	c, err := app.BuildContainer(dbPath, "jwt-api-secret", "hmac-api-secret")
	if err != nil {
		t.Fatalf("container: %v", err)
	}
	defer c.DB.Close()

	if err := app.SeedDemoData(context.Background(), c); err != nil {
		t.Fatalf("seed: %v", err)
	}

	srv := httptest.NewServer(c.Handler)
	defer srv.Close()

	login := func(user, pass string) (string, domain.Merchant) {
		body, _ := json.Marshal(map[string]string{"username": user, "password": pass})
		resp, err := http.Post(srv.URL+"/api/v1/auth/login", "application/json", bytes.NewReader(body))
		if err != nil || resp.StatusCode != 200 {
			t.Fatalf("login %s failed: err=%v status=%v", user, err, resp.StatusCode)
		}
		defer resp.Body.Close()
		var out struct {
			Token    string          `json:"token"`
			Merchant domain.Merchant `json:"merchant"`
		}
		_ = json.NewDecoder(resp.Body).Decode(&out)
		return out.Token, out.Merchant
	}

	clerkTok, clerkMerchant := login("cajero1", "1234")
	if clerkMerchant.BalanceCents != 0 || clerkMerchant.SegregatedCCI != "" {
		t.Fatalf("clerk login leaked treasury balance/CCI!")
	}

	// Clerk MUST be blocked (403) from Owner Treasury & RUS endpoints
	for _, path := range []string{"/api/v1/treasury", "/api/v1/tax/rus-status", "/api/v1/shifts/history"} {
		req, _ := http.NewRequest("GET", srv.URL+path, nil)
		req.Header.Set("Authorization", "Bearer "+clerkTok)
		resp, err := http.DefaultClient.Do(req)
		if err != nil {
			t.Fatalf("request %s: %v", path, err)
		}
		resp.Body.Close()
		if resp.StatusCode != http.StatusForbidden {
			t.Fatalf("expected 403 Forbidden for clerk on %s, got %d", path, resp.StatusCode)
		}
	}

	// Connect WebSocket as clerk to verify real-time PAYMENT_CONFIRMED push
	wsURL := "ws" + strings.TrimPrefix(srv.URL, "http") + "/ws?token=" + clerkTok
	wsConn, _, err := websocket.DefaultDialer.Dial(wsURL, nil)
	if err != nil {
		t.Fatalf("ws dial: %v", err)
	}
	defer wsConn.Close()

	// Create Dynamic QR sale of S/ 160.00 (crosses S/ 4,000 80% Nuevo RUS threshold from seeded S/ 3,850!)
	saleBody, _ := json.Marshal(map[string]any{
		"idempotency_key": "e2e-qr-160",
		"method":          "QR_DYNAMIC",
		"amount_cents":    16000,
	})
	req, _ := http.NewRequest("POST", srv.URL+"/api/v1/sales", bytes.NewReader(saleBody))
	req.Header.Set("Authorization", "Bearer "+clerkTok)
	req.Header.Set("Content-Type", "application/json")
	resp, err := http.DefaultClient.Do(req)
	if err != nil || resp.StatusCode != 201 {
		t.Fatalf("create QR sale failed: %v", err)
	}
	var qrSale domain.Sale
	_ = json.NewDecoder(resp.Body).Decode(&qrSale)
	resp.Body.Close()

	// Simulate Ligo Sandbox payment -> triggers HMAC webhook + WebSocket push
	payBody, _ := json.Marshal(map[string]any{
		"transaction_id": qrSale.QRTransactionID,
		"amount_cents":   qrSale.TotalCents,
		"payer_wallet":   "Yape",
	})
	payReq, _ := http.NewRequest("POST", srv.URL+"/api/v1/sandbox/ligo/simulate-pay", bytes.NewReader(payBody))
	payReq.Header.Set("Authorization", "Bearer "+clerkTok)
	payReq.Header.Set("Content-Type", "application/json")
	payResp, err := http.DefaultClient.Do(payReq)
	if err != nil || payResp.StatusCode != 200 {
		t.Fatalf("simulate pay failed: err=%v status=%v", err, payResp.StatusCode)
	}
	payResp.Body.Close()

	_ = wsConn.SetReadDeadline(time.Now().Add(2 * time.Second))
	var wsEv domain.RealtimeEvent
	if err := wsConn.ReadJSON(&wsEv); err != nil {
		t.Fatalf("expected WS event, got %v", err)
	}
	if wsEv.Type != "PAYMENT_CONFIRMED" {
		t.Fatalf("expected PAYMENT_CONFIRMED WS event, got %s", wsEv.Type)
	}

	// Offline batch sync idempotency
	syncBody, _ := json.Marshal(map[string]any{
		"sales": []map[string]any{
			{"idempotency_key": "offline-key-1", "method": "CASH", "amount_cents": 1200},
			{"idempotency_key": "offline-key-1", "method": "CASH", "amount_cents": 1200},
		},
	})
	syncReq, _ := http.NewRequest("POST", srv.URL+"/api/v1/sync/batch", bytes.NewReader(syncBody))
	syncReq.Header.Set("Authorization", "Bearer "+clerkTok)
	syncResp, err := http.DefaultClient.Do(syncReq)
	if err != nil || syncResp.StatusCode != 200 {
		t.Fatalf("sync batch failed: err=%v", err)
	}
	syncResp.Body.Close()

	// Owner checks Nuevo RUS 80% alert & executes PayOut with PIN
	ownerTok, _ := login("titular", "1234")
	rusReq, _ := http.NewRequest("GET", srv.URL+"/api/v1/tax/rus-status", nil)
	rusReq.Header.Set("Authorization", "Bearer "+ownerTok)
	rusResp, _ := http.DefaultClient.Do(rusReq)
	var rus domain.RUSStatus
	_ = json.NewDecoder(rusResp.Body).Decode(&rus)
	rusResp.Body.Close()
	if !rus.AlertTriggered || rus.MonthlySalesCents < 400000 {
		t.Fatalf("expected Nuevo RUS 80%% alert active, got %+v", rus)
	}

	payoutBody, _ := json.Marshal(map[string]any{
		"destination":  "Yape 959123456",
		"amount_cents": 10000,
		"pin":          "4321",
	})
	poReq, _ := http.NewRequest("POST", srv.URL+"/api/v1/treasury/payout", bytes.NewReader(payoutBody))
	poReq.Header.Set("Authorization", "Bearer "+ownerTok)
	poResp, err := http.DefaultClient.Do(poReq)
	if err != nil || poResp.StatusCode != 201 {
		t.Fatalf("payout failed: err=%v status=%v", err, poResp.StatusCode)
	}
	poResp.Body.Close()
}
