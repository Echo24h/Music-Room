package seed

import (
	"context"
	"fmt"
	"log"
	"time"

	"example.com/music-app/internal/authz"
	"example.com/music-app/internal/authz/outbox"
	"example.com/music-app/internal/infra/media"
	"github.com/jackc/pgx/v5/pgxpool"
)

// Config provides connection details and options for seeding.
type Config struct {
	Pool       *pgxpool.Pool
	FGA        authz.Config
	MediaStore *media.Store
	StorageDir string
	Offline    bool
}

// Result summarizes seed outcome.
type Result struct {
	RowsCreated       int
	PermissionChanges int
	ImagesCreated     int
	Duration          time.Duration
}

// IsSeeded returns true if the seed demo world has already been created.
func IsSeeded(ctx context.Context, pool *pgxpool.Pool) (bool, error) {
	var seeded bool
	err := pool.QueryRow(ctx, "SELECT EXISTS (SELECT 1 FROM users WHERE email = $1)",
		"alex@"+EmailDomain).Scan(&seeded)
	return seeded, err
}

// Run executes demo world seeding in a single transaction with permission outbox.
func Run(ctx context.Context, cfg Config) (*Result, error) {
	start := time.Now()
	fgaClient, err := authz.NewClient(cfg.FGA)
	if err != nil {
		return nil, fmt.Errorf("fga client: %w", err)
	}

	w := Build(time.Now())
	if cfg.Offline {
		log.Println("[Seed] Offline mode enabled, skipping Deezer preview fetch.")
	} else {
		log.Printf("[Seed] Refreshing Deezer previews for %d tracks...", len(w.Songs))
		n := refreshSongs(ctx, w)
		log.Printf("[Seed] Refreshed %d previews.", n)
	}

	sizes := map[string][3]int{}
	if cfg.MediaStore != nil {
		log.Printf("[Seed] Generating %d pictures into media store...", 2*len(w.Images))
		sizes, err = saveImages(w, cfg.MediaStore)
		if err != nil {
			return nil, fmt.Errorf("save images: %w", err)
		}
	}

	log.Println("[Seed] Writing demo world to database and queuing OpenFGA tuples...")
	ob := outbox.New(fgaClient)
	counts, changes, err := writeWorld(ctx, cfg.Pool, ob, w, sizes)
	if err != nil {
		return nil, fmt.Errorf("write world: %w", err)
	}

	left, err := drain(ctx, cfg.Pool, ob)
	if err != nil {
		return nil, fmt.Errorf("drain outbox: %w", err)
	}
	if left > 0 {
		log.Printf("[Seed] %d permission tuples queued in outbox for asynchronous delivery.", left)
	}

	totalRows := sum(counts)
	log.Printf("[Seed] Seed completed in %s: %d rows, %d permission changes.",
		time.Since(start).Round(time.Millisecond), totalRows, changes)

	return &Result{
		RowsCreated:       totalRows,
		PermissionChanges: changes,
		ImagesCreated:     2 * len(w.Images),
		Duration:          time.Since(start),
	}, nil
}

// Wipe wraps the table, tuple, and picture deletion procedure.
func Wipe(ctx context.Context, pool *pgxpool.Pool, cfg authz.Config, storageDir string) error {
	return wipe(ctx, pool, cfg, storageDir)
}

func drain(ctx context.Context, pool *pgxpool.Pool, ob *outbox.Outbox) (int, error) {
	worker := outbox.NewWorker(ob, pool, outbox.WorkerConfig{BatchSize: 200})
	last := -1
	for pass := 0; pass < 20; pass++ {
		var left int
		if err := pool.QueryRow(ctx, "SELECT COUNT(*) FROM openfga_tuple_outbox").Scan(&left); err != nil {
			return 0, err
		}
		if left == 0 || left == last {
			return left, nil
		}
		last = left
		if _, err := pool.Exec(ctx, "UPDATE openfga_tuple_outbox SET next_attempt_at = NOW()"); err != nil {
			return 0, err
		}
		if err := worker.RunOnce(ctx); err != nil {
			return 0, err
		}
	}
	return last, nil
}
