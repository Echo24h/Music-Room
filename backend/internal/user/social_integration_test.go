//go:build integration

// GetRelationship against a real Postgres: the state a profile page reads to
// pick its buttons. Run with `make docker-backend-test-integration`.
//
// Same rolled-back transaction as profile_integration_test.go (testQueries).
package user

import (
	"context"
	"fmt"
	"testing"
	"time"

	db "example.com/music-app/db/sqlc"
)

func TestGetRelationshipReadsEachState(t *testing.T) {
	ctx := context.Background()
	queries := testQueries(t)

	stamp := time.Now().UnixNano()
	newUser := func(name string) int64 {
		t.Helper()
		created, err := queries.CreateUser(ctx, db.CreateUserParams{
			DisplayName: fmt.Sprintf("social-it-%s-%d", name, stamp),
			Email:       fmt.Sprintf("social-it-%s-%d@example.test", name, stamp),
		})
		if err != nil {
			t.Fatalf("create %s: %v", name, err)
		}
		return created.ID
	}
	me, other := newUser("me"), newUser("other")

	read := func(viewer, target int64) db.GetRelationshipRow {
		t.Helper()
		row, err := queries.GetRelationship(ctx, db.GetRelationshipParams{ViewerID: viewer, TargetID: target})
		if err != nil {
			t.Fatalf("GetRelationship: %v", err)
		}
		return row
	}

	if row := read(me, other); row != (db.GetRelationshipRow{}) {
		t.Errorf("strangers: got %+v, want all zero", row)
	}

	request, err := queries.CreateFriendRequest(ctx, db.CreateFriendRequestParams{RequesterID: me, AddresseeID: other})
	if err != nil {
		t.Fatalf("create request: %v", err)
	}
	if row := read(me, other); row.OutgoingRequestID != request.ID || row.IncomingRequestID != 0 {
		t.Errorf("requester's side: got %+v, want outgoing %d", row, request.ID)
	}
	if row := read(other, me); row.IncomingRequestID != request.ID || row.OutgoingRequestID != 0 {
		t.Errorf("addressee's side: got %+v, want incoming %d", row, request.ID)
	}

	if _, err := queries.AcceptFriendRequest(ctx, db.AcceptFriendRequestParams{ID: request.ID, AddresseeID: other}); err != nil {
		t.Fatalf("accept: %v", err)
	}
	if _, err := queries.CreateFriendship(ctx, db.CreateFriendshipParams{UserID: other, FriendID: me}); err != nil {
		t.Fatalf("friendship: %v", err)
	}
	if row := read(other, me); !row.Friends || row.IncomingRequestID != 0 {
		t.Errorf("after accept: got %+v, want friends and no pending request", row)
	}

	// RemoveFriend's half in Postgres.
	if err := queries.DeleteFriendship(ctx, db.DeleteFriendshipParams{UserID: me, OtherUserID: other}); err != nil {
		t.Fatalf("delete friendship: %v", err)
	}
	if row := read(me, other); row.Friends {
		t.Error("still friends after DeleteFriendship")
	}

	// A block is visible to the blocker only: the blocked user must not learn it.
	if err := queries.BlockUser(ctx, db.BlockUserParams{BlockerID: me, BlockedID: other}); err != nil {
		t.Fatalf("block: %v", err)
	}
	if row := read(me, other); !row.BlockedByViewer {
		t.Error("blocker's side: want blocked_by_viewer")
	}
	if row := read(other, me); row != (db.GetRelationshipRow{}) {
		t.Errorf("blocked user's side: got %+v, want nothing disclosed", row)
	}
}
