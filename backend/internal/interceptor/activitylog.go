package interceptor

import (
	"context"
	"encoding/json"
	"log"
	"time"

	sqlc "example.com/music-app/db/sqlc"
	"example.com/music-app/internal/auth/authn"
	"github.com/jackc/pgx/v5/pgtype"
	"google.golang.org/grpc/metadata"
	"google.golang.org/grpc/status"
)

// ActivityLogger writes one row to activity_logs. The part of *sqlc.Queries
// used here, as an interface for the same reason Authenticator/Checker are:
// so a test can exercise Unary() without a database.
type ActivityLogger interface {
	CreateActivityLog(ctx context.Context, arg sqlc.CreateActivityLogParams) (sqlc.ActivityLog, error)
}

// activityHeaders are the request headers V.6 asks to be captured. Read
// straight into the JSONB `metadata` column rather than into
// platform_snapshot/app_version_snapshot: those two columns are derived from
// device_id (db/query/activity_logs.sql), and resolving *which* of a caller's
// devices made this particular call is a bigger feature (device identifiers
// aren't sent per-request today) than this one asks for.
var activityHeaders = []string{"x-platform", "x-device-model", "x-app-version"}

// requestMetadata collects activityHeaders present on the incoming call.
// Absent headers are simply omitted, not recorded as empty strings.
func requestMetadata(ctx context.Context) []byte {
	md, _ := metadata.FromIncomingContext(ctx)
	found := map[string]string{}
	for _, key := range activityHeaders {
		if values := md.Get(key); len(values) > 0 {
			found[key] = values[0]
		}
	}
	encoded, err := json.Marshal(found)
	if err != nil {
		return []byte("{}")
	}
	return encoded
}

// logActivity records one call's outcome. Fire-and-forget: an audit log must
// never make the request it is describing slower or less reliable, so this
// runs in its own goroutine against its own timeout, detached from ctx
// (which is likely cancelled the moment the RPC returns to its caller).
//
// identity's zero value (ok=false) logs user_id as NULL -- itself the point
// for a rejected call, per activity_logs' own schema comment: "a failed
// login or an expired-token call has no authenticated user yet, and those
// are precisely the events worth logging."
func (i *Interceptor) logActivity(ctx context.Context, method string, identity authn.Identity, ok bool, rpcErr error) {
	if i.activityLog == nil {
		return
	}
	params := sqlc.CreateActivityLogParams{
		Action:     method,
		ResultCode: pgtype.Int2{Int16: int16(status.Code(rpcErr)), Valid: true},
		Metadata:   requestMetadata(ctx),
	}
	if ok {
		params.UserID = pgtype.Int8{Int64: identity.UserID, Valid: true}
	}

	go func() {
		bgCtx, cancel := context.WithTimeout(context.Background(), 5*time.Second)
		defer cancel()
		if _, err := i.activityLog.CreateActivityLog(bgCtx, params); err != nil {
			log.Printf("activity log: %s: %v", method, err)
		}
	}()
}
