package ws

import (
	"net/http"
	"sync"

	"github.com/gorilla/websocket"
	"github.com/unsa-semester-2026-b/gps-erp-micro-business/backend/internal/domain"
)

var upgrader = websocket.Upgrader{
	CheckOrigin: func(r *http.Request) bool { return true },
}

// Hub broadcasts real-time payment & compliance events to connected store terminals.
type Hub struct {
	mu      sync.RWMutex
	clients map[string]map[*websocket.Conn]struct{}
}

func NewHub() *Hub {
	return &Hub{
		clients: make(map[string]map[*websocket.Conn]struct{}),
	}
}

func (h *Hub) ServeWS(w http.ResponseWriter, r *http.Request, merchantID string) {
	conn, err := upgrader.Upgrade(w, r, nil)
	if err != nil {
		return
	}
	h.mu.Lock()
	if h.clients[merchantID] == nil {
		h.clients[merchantID] = make(map[*websocket.Conn]struct{})
	}
	h.clients[merchantID][conn] = struct{}{}
	h.mu.Unlock()

	defer func() {
		h.mu.Lock()
		delete(h.clients[merchantID], conn)
		h.mu.Unlock()
		_ = conn.Close()
	}()

	for {
		if _, _, err := conn.ReadMessage(); err != nil {
			break
		}
	}
}

func (h *Hub) Broadcast(merchantID string, event domain.RealtimeEvent) {
	h.mu.RLock()
	conns := make([]*websocket.Conn, 0, len(h.clients[merchantID]))
	for c := range h.clients[merchantID] {
		conns = append(conns, c)
	}
	h.mu.RUnlock()

	for _, c := range conns {
		if err := c.WriteJSON(event); err != nil {
			_ = c.Close()
			h.mu.Lock()
			delete(h.clients[merchantID], c)
			h.mu.Unlock()
		}
	}
}
