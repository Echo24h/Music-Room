package playlist

import (
	"context"
	"testing"

	"example.com/music-app/internal/auth/authn"
	dobermann "github.com/TomWeimer/Dobermann"
	"google.golang.org/grpc/metadata"
)

func TestClientIDFromContext(t *testing.T) {
	tests := []struct {
		name     string
		ctx      context.Context
		expected string
	}{
		{
			name:     "empty context",
			ctx:      context.Background(),
			expected: "",
		},
		{
			name: "untrusted metadata headers are ignored",
			ctx: metadata.NewIncomingContext(
				context.Background(),
				metadata.Pairs("x-client-id", "untrusted-client-123", "client_id", "untrusted-client-456"),
			),
			expected: "",
		},
		{
			name: "authn identity in context",
			ctx: authn.NewContext(
				context.Background(),
				authn.Identity{
					UserID:       1,
					UserPublicID: "usr-1",
					ClientID:     "session-client-123",
				},
			),
			expected: "session-client-123",
		},
		{
			name: "dobermann user identity in context",
			ctx: dobermann.WithUserIdentity(
				context.Background(),
				&dobermann.UserIdentity{
					UserID:   "usr-1",
					ClientID: "session-client-456",
				},
			),
			expected: "session-client-456",
		},
	}

	for _, tt := range tests {
		t.Run(tt.name, func(t *testing.T) {
			got := clientIDFromContext(tt.ctx)
			if got != tt.expected {
				t.Errorf("clientIDFromContext() = %v, want %v", got, tt.expected)
			}
		})
	}
}
