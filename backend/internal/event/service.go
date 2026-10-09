// Package event implémente le service "Music Track Vote" : une playlist en
// direct où les membres suggèrent des morceaux et votent pour la suite de la
// file d'écoute (docs/data-model.md §10).
//
// Le package est découpé par responsabilité : service.go (plomberie commune),
// queue.go (file de vote), playback.go (radio station), dto.go (conversions
// et validations).
package event

import (
	"context"

	db "example.com/music-app/db/sqlc"
	dobermann_gen "example.com/music-app/gen/dobermann_gen"
	"example.com/music-app/internal/music_provider"
	"github.com/jackc/pgx/v5"
	"github.com/jackc/pgx/v5/pgxpool"
	"google.golang.org/grpc/codes"
	"google.golang.org/grpc/status"
)

var _ dobermann_gen.EventServiceHandlers = (*Service)(nil)

type Service struct {
	pool      *pgxpool.Pool
	repo      *Repository
	deezer    *music_provider.DeezerClient
	scheduler DelayedScheduler
	sched     *scheduler
}

// NewService : le pool pour les lectures et la lecture en cours, le repository
// pour les écritures qui doivent des tuples au graphe de permissions (voir
// repository.go), et un DelayedScheduler optionnel pour l'avancement automatique.
func NewService(pool *pgxpool.Pool, repo *Repository, deezer *music_provider.DeezerClient, scheduler DelayedScheduler) *Service {
	return &Service{
		pool:      pool,
		repo:      repo,
		deezer:    deezer,
		scheduler: scheduler,
		sched:     newScheduler(),
	}
}

// beginTx démarre une transaction et retourne un Queries qui y est lié.
// L'appelant doit faire `defer tx.Rollback(ctx)` puis appeler commitTx en cas de succès.
func (s *Service) beginTx(ctx context.Context) (pgx.Tx, *db.Queries, error) {
	tx, err := s.pool.Begin(ctx)
	if err != nil {
		return nil, nil, status.Error(codes.Internal, "could not start transaction")
	}
	return tx, db.New(tx), nil
}

func commitTx(ctx context.Context, tx pgx.Tx, failureMsg string) error {
	if err := tx.Commit(ctx); err != nil {
		return status.Error(codes.Internal, failureMsg)
	}
	return nil
}
