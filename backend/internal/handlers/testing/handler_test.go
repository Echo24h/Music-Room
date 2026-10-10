package testing

import (
	"bytes"
	"context"
	"encoding/json"
	"net/http"
	"net/http/httptest"
	"testing"

	"example.com/music-app/internal/authz"
	"example.com/music-app/internal/security"
)

func TestHandler_RoutingAndMethodChecks(t *testing.T) {
	h := NewHandler(nil, authzConfig(), nil, nil, nil, security.SessionTokenGenerator{}, "", nil, nil)

	// GET /users should be 405 Method Not Allowed
	req := httptest.NewRequest(http.MethodGet, "/users", nil)
	rec := httptest.NewRecorder()
	h.ServeHTTP(rec, req)
	if rec.Code != http.StatusMethodNotAllowed {
		t.Errorf("got %d, want 405 Method Not Allowed", rec.Code)
	}

	// GET /unknown should be 404 Not Found
	req = httptest.NewRequest(http.MethodGet, "/unknown", nil)
	rec = httptest.NewRecorder()
	h.ServeHTTP(rec, req)
	if rec.Code != http.StatusNotFound {
		t.Errorf("got %d, want 404 Not Found", rec.Code)
	}

	// POST /outbox/status should be 405 Method Not Allowed
	req = httptest.NewRequest(http.MethodPost, "/outbox/status", nil)
	rec = httptest.NewRecorder()
	h.ServeHTTP(rec, req)
	if rec.Code != http.StatusMethodNotAllowed {
		t.Errorf("got %d, want 405 Method Not Allowed", rec.Code)
	}
}

func TestHandler_AdvanceEvent(t *testing.T) {
	var advancedID string
	onAdvance := func(ctx context.Context, itemID string) error {
		advancedID = itemID
		return nil
	}

	h := NewHandler(nil, authzConfig(), nil, nil, nil, security.SessionTokenGenerator{}, "", nil, onAdvance)

	body, _ := json.Marshal(AdvanceEventRequest{EventID: 42})
	req := httptest.NewRequest(http.MethodPost, "/advance_event", bytes.NewReader(body))
	rec := httptest.NewRecorder()
	h.ServeHTTP(rec, req)

	if rec.Code != http.StatusOK {
		t.Errorf("got %d, want 200 OK", rec.Code)
	}
	if advancedID != "42" {
		t.Errorf("got advancedID=%q, want '42'", advancedID)
	}
}

func authzConfig() authz.Config {
	return authz.Config{
		APIURL:  "http://localhost:8082",
		StoreID: "01TEST",
	}
}
