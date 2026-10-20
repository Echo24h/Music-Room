package ratelimit

import (
	"net/http"
	"net/http/httptest"
	"testing"
	"time"
)

func TestBurstThenRefill(t *testing.T) {
	l := New(2, 3)
	now := time.Date(2026, 10, 20, 12, 0, 0, 0, time.UTC)
	l.now = func() time.Time { return now }

	for i := range 3 {
		if !l.Allow("198.51.100.1") {
			t.Fatalf("request %d of the burst refused", i+1)
		}
	}
	if l.Allow("198.51.100.1") {
		t.Fatal("a request past the burst was allowed")
	}
	if !l.Allow("198.51.100.2") {
		t.Fatal("another address shares the first one's bucket")
	}

	now = now.Add(500 * time.Millisecond) // 2 per second: one token back
	if !l.Allow("198.51.100.1") {
		t.Fatal("the bucket did not refill")
	}
	if l.Allow("198.51.100.1") {
		t.Fatal("refilled more than the rate")
	}
}

func TestIdleAddressesAreForgotten(t *testing.T) {
	l := New(1, 1)
	now := time.Date(2026, 10, 20, 12, 0, 0, 0, time.UTC)
	l.now = func() time.Time { return now }

	l.Allow("198.51.100.1")
	now = now.Add(idleAfter + time.Second)
	l.Allow("198.51.100.2")
	if _, ok := l.addresses["198.51.100.1"]; ok {
		t.Error("an idle address kept its bucket")
	}
}

func TestMiddlewareAnswers429(t *testing.T) {
	l := New(1, 1)
	handler := l.Middleware(http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {}))

	call := func() *httptest.ResponseRecorder {
		r := httptest.NewRequest(http.MethodGet, "/v1/events", nil)
		r.RemoteAddr = "198.51.100.1:51000"
		r.Header.Set("X-Forwarded-For", "203.0.113.9") // not trusted
		w := httptest.NewRecorder()
		handler.ServeHTTP(w, r)
		return w
	}
	if code := call().Code; code != http.StatusOK {
		t.Fatalf("first request: %d", code)
	}
	w := call()
	if w.Code != http.StatusTooManyRequests {
		t.Fatalf("second request: %d, want 429", w.Code)
	}
	if w.Header().Get("Retry-After") == "" {
		t.Error("no Retry-After")
	}
}
