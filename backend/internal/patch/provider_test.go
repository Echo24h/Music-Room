package patch

import (
	"context"
	"testing"

	gooddogsv1 "github.com/TomWeimer/GoodDogs/gen/go/gooddogs/v1"
	"github.com/stretchr/testify/assert"
)

func TestDatabasePatchProvider_TableValidation(t *testing.T) {
	provider := NewDatabasePatchProvider(nil, nil)

	assert.True(t, provider.isValidTable(context.Background(), "playlists"))
	assert.True(t, provider.isValidTable(context.Background(), "songs"))
	assert.True(t, provider.isValidTable(context.Background(), "users"))
	assert.True(t, provider.isValidTable(context.Background(), "events"))
	assert.False(t, provider.isValidTable(context.Background(), "non_existent_table"))
	assert.False(t, provider.isValidTable(context.Background(), "drop table users;"))
}

func TestDatabasePatchProvider_SanitizeFields(t *testing.T) {
	provider := NewDatabasePatchProvider(nil, nil)

	data := map[string]any{
		"id":            "1",
		"public_id":     "uuid-123",
		"display_name":  "Alice",
		"email":         "alice@example.com",
		"password_hash": "secret_hash",
		"totp_secret":   "secret_totp",
	}

	// Caller is a different user
	provider.sanitizeFields("users", data, "uuid-different", []string{"can_view_profile"})

	assert.NotContains(t, data, "password_hash")
	assert.NotContains(t, data, "totp_secret")
	assert.NotContains(t, data, "email")
	assert.Equal(t, "Alice", data["display_name"])

	// Caller is the same user
	dataSelf := map[string]any{
		"public_id":     "uuid-123",
		"email":         "alice@example.com",
		"password_hash": "secret_hash",
	}
	provider.sanitizeFields("users", dataSelf, "uuid-123", []string{"can_view_profile", "can_edit_profile"})
	assert.NotContains(t, dataSelf, "password_hash")
	assert.Equal(t, "alice@example.com", dataSelf["email"])
}

func TestDatabasePatchProvider_EmptyRequests(t *testing.T) {
	provider := NewDatabasePatchProvider(nil, nil)

	res, err := provider.FetchPatch(context.Background(), "user-1", "client-1", &gooddogsv1.FetchPatchRequest{
		Table: "playlists",
		Ids:   []string{},
	})
	assert.NoError(t, err)
	assert.Empty(t, res.GetEntities())

	resInvalidTable, err := provider.FetchPatch(context.Background(), "user-1", "client-1", &gooddogsv1.FetchPatchRequest{
		Table: "unauthorized_table",
		Ids:   []string{"id-1"},
	})
	assert.NoError(t, err)
	assert.Empty(t, resInvalidTable.GetEntities())
}
