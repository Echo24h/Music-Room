package transport

import (
	"context"
	"net/http"
	"strings"
	"sync"
)

const (
	CurrentSchemaVersion = 1
	CurrentServerVersion = "1.0.0"
)

type contextKey string

const (
	clientVersionContextKey contextKey = "client_version"
	schemaVersionContextKey contextKey = "schema_version"
)

// SchemaUpgradePipeline provides an extensible mechanism to upgrade requests from older
// clients and downgrade responses for backwards compatibility across schema iterations.
type SchemaUpgradePipeline interface {
	UpgradeRequest(ctx context.Context, clientVersion string, rpcMethod string, payload any) (any, error)
	DowngradeResponse(ctx context.Context, clientVersion string, rpcMethod string, response any) (any, error)
}

// DefaultSchemaUpgradePipeline passes requests through transparently for schema v1,
// while providing registration points for schema migration adapters.
type DefaultSchemaUpgradePipeline struct {
	mu       sync.RWMutex
	adapters map[int]SchemaAdapter
}

// SchemaAdapter transforms payloads between version N and N+1.
type SchemaAdapter interface {
	Upgrade(ctx context.Context, payload any) (any, error)
	Downgrade(ctx context.Context, payload any) (any, error)
}

// NewDefaultSchemaUpgradePipeline creates an initialized schema pipeline.
func NewDefaultSchemaUpgradePipeline() *DefaultSchemaUpgradePipeline {
	return &DefaultSchemaUpgradePipeline{
		adapters: make(map[int]SchemaAdapter),
	}
}

// RegisterAdapter registers a schema migration adapter for a specific schema version.
func (p *DefaultSchemaUpgradePipeline) RegisterAdapter(version int, adapter SchemaAdapter) {
	p.mu.Lock()
	defer p.mu.Unlock()
	p.adapters[version] = adapter
}

func (p *DefaultSchemaUpgradePipeline) UpgradeRequest(ctx context.Context, clientVersion string, rpcMethod string, payload any) (any, error) {
	// Pass-through for Schema v1; ready for upcoming version transformations
	return payload, nil
}

func (p *DefaultSchemaUpgradePipeline) DowngradeResponse(ctx context.Context, clientVersion string, rpcMethod string, response any) (any, error) {
	// Pass-through for Schema v1; ready for upcoming version transformations
	return response, nil
}

// Middleware injects client versioning and schema headers into HTTP requests and responses.
func (p *DefaultSchemaUpgradePipeline) Middleware(next http.Handler) http.Handler {
	return http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		clientVersion := strings.TrimSpace(r.Header.Get("x-client-version"))
		if clientVersion == "" {
			clientVersion = CurrentServerVersion
		}

		ctx := context.WithValue(r.Context(), clientVersionContextKey, clientVersion)
		ctx = context.WithValue(ctx, schemaVersionContextKey, CurrentSchemaVersion)

		w.Header().Set("X-Server-Version", CurrentServerVersion)
		w.Header().Set("X-Server-Schema-Version", "1")

		next.ServeHTTP(w, r.WithContext(ctx))
	})
}

// ClientVersionFromContext extracts the client version from context if present.
func ClientVersionFromContext(ctx context.Context) string {
	if v, ok := ctx.Value(clientVersionContextKey).(string); ok {
		return v
	}
	return CurrentServerVersion
}
