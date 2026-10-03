//go:build integration

// The recap queries against a real Postgres: the played list keeps play order
// and leaves the queue out, and every total counts what it says. Run with
// `make docker-backend-test-integration`; testQueries (create_integration_test.go)
// rolls everything back.
package event

import (
	"context"
	"fmt"
	"testing"
	"time"

	db "example.com/music-app/db/sqlc"
)

func TestEventRecapQueries(t *testing.T) {
	ctx := context.Background()
	queries := testQueries(t)
	stamp := time.Now().UnixNano()

	user := func(name string) db.CreateUserRow {
		t.Helper()
		created, err := queries.CreateUser(ctx, db.CreateUserParams{
			DisplayName: fmt.Sprintf("%s-%d", name, stamp),
			Email:       fmt.Sprintf("%s-%d@example.test", name, stamp),
		})
		if err != nil {
			t.Fatalf("create user %s: %v", name, err)
		}
		return created
	}
	host, guest, voter, stranger := user("host"), user("guest"), user("voter"), user("stranger")

	event, err := queries.CreateEventSimple(ctx, db.CreateEventSimpleParams{
		HostID: host.ID, Name: "Recap", Visibility: db.ResourceVisibilityPublic,
		VoteLicense: db.VoteLicenseEveryone,
	})
	if err != nil {
		t.Fatalf("create event: %v", err)
	}
	if err := queries.AddEventOwner(ctx, db.AddEventOwnerParams{EventID: event.ID, UserID: host.ID}); err != nil {
		t.Fatalf("add owner: %v", err)
	}
	if err := queries.AddEventMember(ctx, db.AddEventMemberParams{EventID: event.ID, UserID: guest.ID}); err != nil {
		t.Fatalf("add member: %v", err)
	}

	suggest := func(n int64, by db.CreateUserRow) db.EventQueueEntry {
		t.Helper()
		song, err := queries.UpsertSongFromDeezer(ctx, db.UpsertSongFromDeezerParams{
			DeezerSongID: stamp + n, Title: fmt.Sprintf("Song %d", n), DurationSeconds: 30,
			ArtistName: "Artist",
		})
		if err != nil {
			t.Fatalf("song %d: %v", n, err)
		}
		entry, err := queries.SuggestSongToQueue(ctx, db.SuggestSongToQueueParams{
			EventID: event.ID, SongID: song.ID, SuggestedByID: by.ID,
		})
		if err != nil {
			t.Fatalf("suggest %d: %v", n, err)
		}
		return entry
	}
	first, second := suggest(1, host), suggest(2, host)
	suggest(3, stranger) // still queued: counted as suggested, not as played

	vote := func(entry db.EventQueueEntry, by db.CreateUserRow) {
		t.Helper()
		if _, err := queries.CastQueueVote(ctx, db.CastQueueVoteParams{QueueEntryID: entry.ID, UserID: by.ID}); err != nil {
			t.Fatalf("vote: %v", err)
		}
	}
	vote(first, guest)
	vote(first, voter)
	vote(second, guest)

	for _, entry := range []db.EventQueueEntry{first, second} {
		if err := queries.MarkQueueEntryPlayed(ctx, entry.ID); err != nil {
			t.Fatalf("mark played: %v", err)
		}
	}

	played, err := queries.ListEventPlayedEntries(ctx, event.ID)
	if err != nil {
		t.Fatalf("played: %v", err)
	}
	if len(played) != 2 || played[0].Song.Title != "Song 1" || played[1].Song.Title != "Song 2" {
		t.Fatalf("played = %+v, want Song 1 then Song 2", played)
	}
	if played[0].VoteCount != 2 || played[0].SuggestedByName != host.DisplayName || !played[0].PlayedAt.Valid {
		t.Errorf("first played = %+v, want 2 votes, suggested by the host, a played_at", played[0])
	}

	totals, err := queries.GetEventRecapTotals(ctx, event.ID)
	if err != nil {
		t.Fatalf("totals: %v", err)
	}
	// Participants: the host and the stranger suggested, the guest and the
	// voter voted -- the stranger counts though they are not a member.
	want := db.GetEventRecapTotalsRow{SongsSuggested: 3, VotesCast: 3, Participants: 4, Members: 2}
	if totals != want {
		t.Errorf("totals = %+v, want %+v", totals, want)
	}
}
