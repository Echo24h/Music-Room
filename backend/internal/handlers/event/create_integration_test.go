//go:build integration

// CreateEventSimple against a real Postgres: the planned times reach the row
// and come back in the DTO. Run with `make docker-backend-test-integration`.
//
// Everything happens in one transaction that is rolled back, so the run leaves
// no account or event behind.
package event

import (
	"context"
	"database/sql"
	"fmt"
	"os"
	"testing"
	"time"

	appdb "example.com/music-app/db"
	db "example.com/music-app/db/sqlc"
	eventcmd "example.com/music-app/internal/handlers/event/commands"
	"github.com/jackc/pgx/v5/pgxpool"
	_ "github.com/jackc/pgx/v5/stdlib"
	"github.com/pressly/goose/v3"
)

func testQueries(t *testing.T) *db.Queries {
	t.Helper()
	url := os.Getenv("APP_DATABASE_URL")
	if url == "" {
		url = "postgres://postgres:secret@localhost:5432/music_room?sslmode=disable"
	}

	std, err := sql.Open("pgx", url)
	if err != nil {
		t.Fatalf("open %s: %v", url, err)
	}
	defer std.Close()
	goose.SetBaseFS(appdb.MigrationsFS)
	goose.SetLogger(goose.NopLogger())
	if err := goose.SetDialect("postgres"); err != nil {
		t.Fatalf("goose dialect: %v", err)
	}
	if err := goose.Up(std, "schema"); err != nil {
		t.Fatalf("migrations: %v", err)
	}

	ctx := context.Background()
	pool, err := pgxpool.New(ctx, url)
	if err != nil {
		t.Fatalf("pool: %v", err)
	}
	t.Cleanup(pool.Close)
	tx, err := pool.Begin(ctx)
	if err != nil {
		t.Fatalf("begin: %v", err)
	}
	t.Cleanup(func() { _ = tx.Rollback(ctx) })
	return db.New(tx)
}

func TestCreateEventStoresItsTimes(t *testing.T) {
	ctx := context.Background()
	queries := testQueries(t)

	stamp := time.Now().UnixNano()
	host, err := queries.CreateUser(ctx, db.CreateUserParams{
		DisplayName: fmt.Sprintf("event-it-%d", stamp),
		Email:       fmt.Sprintf("event-it-%d@example.test", stamp),
	})
	if err != nil {
		t.Fatalf("create user: %v", err)
	}

	start := time.Now().Add(24 * time.Hour).Truncate(time.Second)
	startsAt, endsAt, err := eventcmd.EventWindow(start.Unix(), start.Add(3*time.Hour).Unix(), time.Now())
	if err != nil {
		t.Fatalf("eventWindow: %v", err)
	}
	insert := func(params db.CreateEventSimpleParams) db.Event {
		t.Helper()
		params.HostID = host.ID
		params.Visibility = db.ResourceVisibilityPublic
		params.VoteLicense = db.VoteLicenseEveryone
		created, err := queries.CreateEventSimple(ctx, params)
		if err != nil {
			t.Fatalf("insert: %v", err)
		}
		return created
	}

	dto := eventcmd.EventDTO(insert(db.CreateEventSimpleParams{Name: "Planned", StartsAt: startsAt, EndsAt: endsAt}))
	if dto.GetStartsAt() != start.Unix() || dto.GetEndsAt() != start.Add(3*time.Hour).Unix() {
		t.Errorf("got starts_at=%d ends_at=%d, want %d %d",
			dto.GetStartsAt(), dto.GetEndsAt(), start.Unix(), start.Add(3*time.Hour).Unix())
	}

	// Without times, as every event created before this field existed.
	dto = eventcmd.EventDTO(insert(db.CreateEventSimpleParams{Name: "Undated"}))
	if dto.GetStartsAt() != 0 || dto.GetEndsAt() != 0 {
		t.Errorf("undated: got starts_at=%d ends_at=%d, want 0", dto.GetStartsAt(), dto.GetEndsAt())
	}
}
