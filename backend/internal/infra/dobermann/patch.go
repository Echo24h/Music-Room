package dobermanninfra

import (
	"context"
	"encoding/json"
	"fmt"
	"strings"
	"sync"

	db "example.com/music-app/db/sqlc"
	"example.com/music-app/internal/authz"
	gooddogsv1 "github.com/TomWeimer/GoodDogs/gen/go/gooddogs/v1"
	"github.com/jackc/pgx/v5/pgxpool"
	"google.golang.org/protobuf/types/known/structpb"
)

// DatabasePatchProvider implements Dobermann's sync.PatchProvider dynamically
// querying PostgreSQL tables without hardcoded entity-specific mappings, and
// applying OpenFGA permission checks and field-level role filtering.
type DatabasePatchProvider struct {
	pool     *pgxpool.Pool
	fga      *authz.Client
	queries  *db.Queries
	schemaMu sync.RWMutex
	hasPubID map[string]bool
}

// NewDatabasePatchProvider initializes a dynamic patch provider.
func NewDatabasePatchProvider(pool *pgxpool.Pool, fga *authz.Client) *DatabasePatchProvider {
	return &DatabasePatchProvider{
		pool:     pool,
		fga:      fga,
		queries:  db.New(pool),
		hasPubID: make(map[string]bool),
	}
}

// FetchPatch handles dynamic entity retrieval from the underlying database
// filtered by OpenFGA user permissions and roles.
func (p *DatabasePatchProvider) FetchPatch(
	ctx context.Context,
	userID string,
	clientID string,
	req *gooddogsv1.FetchPatchRequest,
) (*gooddogsv1.FetchPatchResponse, error) {
	table := strings.ToLower(strings.TrimSpace(req.GetTable()))
	ids := req.GetIds()

	if len(ids) == 0 || table == "" {
		return &gooddogsv1.FetchPatchResponse{}, nil
	}

	// 1. Validate table exists in public schema to avoid SQL injection
	if !p.isValidTable(ctx, table) {
		return &gooddogsv1.FetchPatchResponse{}, nil
	}

	// 2. Fetch latest sequence ID & author client ID per aggregate from event_log
	logMeta := make(map[string]struct {
		SequenceID int64
		ClientID   string
	})
	if logs, err := p.queries.GetLatestEventLogsForAggregates(ctx, ids); err == nil {
		for _, l := range logs {
			cid := ""
			if l.ClientID.Valid {
				cid = l.ClientID.String
			}
			logMeta[l.AggregateID] = struct {
				SequenceID int64
				ClientID   string
			}{
				SequenceID: l.SequenceID,
				ClientID:   cid,
			}
		}
	}
	globalSeq, _ := p.queries.GetLatestGlobalSequenceID(ctx)

	// 3. Dynamic database query to fetch rows as jsonb
	rowsMap, isDeletedMap, err := p.queryEntitiesAsJSON(ctx, table, ids)
	if err != nil {
		return nil, fmt.Errorf("failed to query database for table %s: %w", table, err)
	}

	fieldMaskSet := make(map[string]bool)
	for _, f := range req.GetFieldMask() {
		fieldMaskSet[f] = true
	}

	var entities []*gooddogsv1.EntityPatchDTO

	for _, id := range ids {
		meta, hasMeta := logMeta[id]
		seqID := globalSeq
		if hasMeta && meta.SequenceID > 0 {
			seqID = meta.SequenceID
		}

		// Echo cancellation: if the last event on this aggregate was emitted by this client, skip
		if clientID != "" && hasMeta && meta.ClientID != "" && meta.ClientID == clientID {
			continue
		}

		data, exists := rowsMap[id]
		isDeleted := isDeletedMap[id] || !exists

		// If entity is soft-deleted or does not exist, emit authoritative tombstone
		if isDeleted {
			fieldsStruct, _ := structpb.NewStruct(map[string]any{
				"id":         id,
				"is_deleted": true,
			})
			entities = append(entities, &gooddogsv1.EntityPatchDTO{
				AggregateId: id,
				SequenceId:  seqID,
				Fields:      fieldsStruct,
			})
			continue
		}

		// 4. OpenFGA Permission Evaluation and Filtering
		grantedPerms, allowed := p.evaluatePermissions(ctx, table, id, userID)
		if !allowed {
			// Caller does not have view permission on this aggregate -> filtered out
			continue
		}

		// 5. Apply Field-level role filtering (strip sensitive columns)
		p.sanitizeFields(table, data, userID, grantedPerms)

		// 6. Apply field_mask if specified
		if len(fieldMaskSet) > 0 {
			maskedData := make(map[string]any)
			for k, v := range data {
				if fieldMaskSet[k] || k == "id" || k == "public_id" {
					maskedData[k] = v
				}
			}
			data = maskedData
		}

		fieldsStruct, err := structpb.NewStruct(data)
		if err != nil {
			continue
		}

		entities = append(entities, &gooddogsv1.EntityPatchDTO{
			AggregateId: id,
			SequenceId:  seqID,
			Fields:      fieldsStruct,
			Permissions: grantedPerms,
		})
	}

	return &gooddogsv1.FetchPatchResponse{
		Entities: entities,
	}, nil
}

// evaluatePermissions checks OpenFGA permissions for the caller on this aggregate.
// Returns the list of granted permissions, and whether the caller has basic read access.
func (p *DatabasePatchProvider) evaluatePermissions(
	ctx context.Context,
	table string,
	aggID string,
	userID string,
) ([]string, bool) {
	if p.fga == nil {
		// OpenFGA not configured -> permissive fallback
		return []string{"can_view"}, true
	}

	subject := "user:*"
	if userID != "" {
		subject = "user:" + userID
	}

	singularType := strings.TrimSuffix(table, "s")
	object := fmt.Sprintf("%s:%s", singularType, aggID)

	var permsToCheck []authz.Permission
	switch singularType {
	case "playlist":
		permsToCheck = []authz.Permission{
			authz.PermPlaylistView,
			authz.PermPlaylistEditSongs,
			authz.PermPlaylistSetCover,
			authz.PermPlaylistChangeVisibility,
			authz.PermPlaylistInvite,
		}
	case "event":
		permsToCheck = []authz.Permission{
			authz.PermEventView,
			authz.PermEventVote,
			authz.PermEventSuggestSong,
			authz.PermEventChangeSettings,
			authz.PermEventInvite,
		}
	case "user":
		permsToCheck = []authz.Permission{
			authz.PermUserViewProfile,
			authz.PermUserEditProfile,
		}
	default:
		// Unknown or public table (like songs)
		return []string{"can_view"}, true
	}

	var granted []string
	canView := false

	for _, perm := range permsToCheck {
		allowed, err := p.fga.Check(ctx, authz.CheckRequest{
			Subject:    subject,
			Permission: perm,
			Object:     object,
		})
		if err == nil && allowed {
			granted = append(granted, string(perm))
			if perm == authz.PermPlaylistView || perm == authz.PermEventView || perm == authz.PermUserViewProfile {
				canView = true
			}
		}
	}

	return granted, canView
}

// sanitizeFields removes sensitive columns according to caller role.
func (p *DatabasePatchProvider) sanitizeFields(table string, data map[string]any, userID string, perms []string) {
	// Always remove internal password hashes or secrets
	delete(data, "password_hash")
	delete(data, "totp_secret")
	delete(data, "refresh_token")

	singular := strings.TrimSuffix(table, "s")
	if singular == "user" {
		userPubID, _ := data["public_id"].(string)
		if userPubID != "" && userPubID != userID {
			delete(data, "email")
			delete(data, "last_login_at")
		}
	}
}

// queryEntitiesAsJSON dynamically queries PostgreSQL using to_jsonb(t) without hardcoding fields.
func (p *DatabasePatchProvider) queryEntitiesAsJSON(
	ctx context.Context,
	table string,
	ids []string,
) (map[string]map[string]any, map[string]bool, error) {
	hasPubID := p.tableHasPublicID(ctx, table)

	var query string
	if hasPubID {
		query = fmt.Sprintf(`
			SELECT 
				COALESCE(t.public_id::text, t.id::text) AS agg_id,
				to_jsonb(t) AS data,
				CASE WHEN t.deleted_at IS NOT NULL THEN true ELSE false END AS is_deleted
			FROM %s t
			WHERE t.public_id::text = ANY($1::text[]) OR t.id::text = ANY($1::text[])
		`, table)
	} else {
		query = fmt.Sprintf(`
			SELECT 
				t.id::text AS agg_id,
				to_jsonb(t) AS data,
				false AS is_deleted
			FROM %s t
			WHERE t.id::text = ANY($1::text[])
		`, table)
	}

	rows, err := p.pool.Query(ctx, query, ids)
	if err != nil {
		return nil, nil, err
	}
	defer rows.Close()

	dataMap := make(map[string]map[string]any)
	deletedMap := make(map[string]bool)

	for rows.Next() {
		var aggID string
		var rawJSON []byte
		var isDeleted bool

		if err := rows.Scan(&aggID, &rawJSON, &isDeleted); err != nil {
			continue
		}

		var parsed map[string]any
		if err := json.Unmarshal(rawJSON, &parsed); err == nil {
			dataMap[aggID] = parsed
			deletedMap[aggID] = isDeleted
		}
	}

	return dataMap, deletedMap, nil
}

func (p *DatabasePatchProvider) tableHasPublicID(ctx context.Context, table string) bool {
	p.schemaMu.RLock()
	has, ok := p.hasPubID[table]
	p.schemaMu.RUnlock()
	if ok {
		return has
	}

	var exists bool
	err := p.pool.QueryRow(ctx, `
		SELECT EXISTS (
			SELECT 1 FROM information_schema.columns 
			WHERE table_schema = 'public' 
			  AND table_name = $1 
			  AND column_name = 'public_id'
		)
	`, table).Scan(&exists)

	if err != nil {
		return false
	}

	p.schemaMu.Lock()
	p.hasPubID[table] = exists
	p.schemaMu.Unlock()

	return exists
}

func (p *DatabasePatchProvider) isValidTable(ctx context.Context, table string) bool {
	switch table {
	case "playlists", "songs", "users", "events":
		return true
	default:
		return false
	}
}
