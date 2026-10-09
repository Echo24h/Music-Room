package transport

import (
	"context"
	"net/http"
	"net/http/httptest"
	"testing"

	"github.com/stretchr/testify/assert"
)

func TestSchemaUpgradePipeline_Middleware(t *testing.T) {
	pipeline := NewDefaultSchemaUpgradePipeline()

	var capturedClientVersion string
	nextHandler := http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		capturedClientVersion = ClientVersionFromContext(r.Context())
		w.WriteHeader(http.StatusOK)
		_, _ = w.Write([]byte("ok"))
	})

	handler := pipeline.Middleware(nextHandler)

	t.Run("Default client version when header absent", func(t *testing.T) {
		req := httptest.NewRequest(http.MethodGet, "/test", nil)
		rec := httptest.NewRecorder()

		handler.ServeHTTP(rec, req)

		assert.Equal(t, http.StatusOK, rec.Code)
		assert.Equal(t, CurrentServerVersion, capturedClientVersion)
		assert.Equal(t, CurrentServerVersion, rec.Header().Get("X-Server-Version"))
		assert.Equal(t, "1", rec.Header().Get("X-Server-Schema-Version"))
	})

	t.Run("Propagates custom client version from header", func(t *testing.T) {
		req := httptest.NewRequest(http.MethodGet, "/test", nil)
		req.Header.Set("x-client-version", "0.9.5")
		rec := httptest.NewRecorder()

		handler.ServeHTTP(rec, req)

		assert.Equal(t, http.StatusOK, rec.Code)
		assert.Equal(t, "0.9.5", capturedClientVersion)
	})
}

func TestSchemaUpgradePipeline_PassThrough(t *testing.T) {
	pipeline := NewDefaultSchemaUpgradePipeline()
	ctx := context.Background()

	payload := map[string]string{"foo": "bar"}
	upgraded, err := pipeline.UpgradeRequest(ctx, "1.0.0", "TestMethod", payload)
	assert.NoError(t, err)
	assert.Equal(t, payload, upgraded)

	downgraded, err := pipeline.DowngradeResponse(ctx, "1.0.0", "TestMethod", payload)
	assert.NoError(t, err)
	assert.Equal(t, payload, downgraded)
}
