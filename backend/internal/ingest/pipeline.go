package ingest

import (
	"context"
	"fmt"
	"log"

	"example.com/music-app/internal/authz"
	"example.com/music-app/internal/infra/media"
	"github.com/jackc/pgx/v5/pgxpool"
)

// Pipeline manages boot-time data ingestion across sequential stages.
type Pipeline struct {
	pool       *pgxpool.Pool
	fgaConfig  authz.Config
	mediaStore *media.Store
	storageDir string
	isDev      bool
}

// IngestionService aliases Pipeline for backward compatibility.
type IngestionService = Pipeline

// NewPipeline constructs an IngestionPipeline.
func NewPipeline(pool *pgxpool.Pool, fgaConfig authz.Config, mediaStore *media.Store, storageDir string, isDev bool) *Pipeline {
	return &Pipeline{
		pool:       pool,
		fgaConfig:  fgaConfig,
		mediaStore: mediaStore,
		storageDir: storageDir,
		isDev:      isDev,
	}
}

// NewIngestionService constructor alias.
func NewIngestionService(pool *pgxpool.Pool, fgaConfig authz.Config, mediaStore *media.Store, storageDir string, isDev bool) *IngestionService {
	return NewPipeline(pool, fgaConfig, mediaStore, storageDir, isDev)
}

// Run executes all configured ingestion stages in order.
func (p *Pipeline) Run(ctx context.Context) error {
	tx, err := p.pool.Begin(ctx)
	if err != nil {
		return fmt.Errorf("failed to begin ingestion tx: %w", err)
	}
	defer tx.Rollback(ctx)

	// Stage 1: Curator Stage (System Account)
	systemUserID, err := runCuratorStage(ctx, tx)
	if err != nil {
		return fmt.Errorf("curator stage failed: %w", err)
	}

	// Stage 2: Catalogue Stage (Tracks & Playlists)
	if err := runCatalogueStage(ctx, tx, systemUserID); err != nil {
		return fmt.Errorf("catalogue stage failed: %w", err)
	}

	if err := tx.Commit(ctx); err != nil {
		return fmt.Errorf("failed to commit baseline ingestion: %w", err)
	}

	log.Printf("[Ingest] Baseline ingestion completed successfully.")

	// Stage 3: Dev Seed Stage (Demo World)
	if err := runDevSeedStage(ctx, p.pool, p.fgaConfig, p.mediaStore, p.storageDir, p.isDev); err != nil {
		log.Printf("[Ingest] Dev seed stage warning: %v", err)
	}

	return nil
}
