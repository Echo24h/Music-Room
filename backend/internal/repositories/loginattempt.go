package repositories

import (
	"context"
	"time"

	sqlc "example.com/music-app/db/sqlc"
	"github.com/jackc/pgx/v5/pgtype"
)

type LoginAttemptRepository struct {
	q *sqlc.Queries
}

func NewLoginAttemptRepository(db sqlc.DBTX) *LoginAttemptRepository {
	return &LoginAttemptRepository{q: sqlc.New(db)}
}

func (r *LoginAttemptRepository) Record(ctx context.Context, email string, succeeded bool, reason string) error {
	return r.q.RecordLoginAttempt(ctx, sqlc.RecordLoginAttemptParams{
		Email:         email,
		Succeeded:     succeeded,
		FailureReason: pgtype.Text{String: reason, Valid: reason != ""},
	})
}

func (r *LoginAttemptRepository) CountRecentFailures(ctx context.Context, email string, since time.Time) (int64, error) {
	return r.q.CountRecentLoginFailures(ctx, sqlc.CountRecentLoginFailuresParams{
		Email: email,
		Since: pgtype.Timestamptz{Time: since, Valid: true},
	})
}
