package ingest

import (
	"context"
	"log"
	"time"

	"example.com/music-app/internal/authz"
	"example.com/music-app/internal/infra/media"
	"example.com/music-app/internal/seed"
	"github.com/jackc/pgx/v5/pgxpool"
)

// runDevSeedStage checks whether the demo world is present and seeds it if in dev mode.
func runDevSeedStage(ctx context.Context, pool *pgxpool.Pool, fga authz.Config, mediaStore *media.Store, storageDir string, isDev bool) error {
	if !isDev {
		return nil
	}

	seeded, err := seed.IsSeeded(ctx, pool)
	if err != nil {
		log.Printf("[Ingest] Could not check seed status: %v", err)
		return err
	}
	if seeded {
		log.Println("[Ingest] Demo world already present in database.")
		return nil
	}

	log.Println("[Ingest] Dev mode active and database unseeded: executing demo world seed step...")
	res, err := seed.Run(ctx, seed.Config{
		Pool:       pool,
		FGA:        fga,
		MediaStore: mediaStore,
		StorageDir: storageDir,
		Offline:    true,
	})
	if err != nil {
		return err
	}

	log.Printf("[Ingest] Demo world successfully seeded in %s: %d rows, %d permission changes.",
		res.Duration.Round(time.Millisecond), res.RowsCreated, res.PermissionChanges)
	return nil
}
