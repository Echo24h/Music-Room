package session

import (
	"context"
	"time"

	sqlc "example.com/music-app/db/sqlc"
	"github.com/jackc/pgx/v5/pgtype"
)

// Session est ce que le reste de l'application connaît d'une session.
// Le token en clair n'est PAS ici : il n'existe qu'une fois, au login.
type Session struct {
	PublicID  string
	ExpiresAt time.Time
}

type Repository struct {
	q *sqlc.Queries
}

func NewRepository(db sqlc.DBTX) *Repository {
	return &Repository{q: sqlc.New(db)}
}

// Create enregistre une nouvelle session. tokenHash est l'empreinte SHA-256 ;
// le token en clair ne doit jamais arriver jusqu'ici.
func (r *Repository) Create(ctx context.Context, userID int64, tokenHash []byte, expiresAt time.Time) (Session, error) {
	row, err := r.q.CreateSession(ctx, sqlc.CreateSessionParams{
		UserID:    userID,
		TokenHash: tokenHash,
		ExpiresAt: pgtype.Timestamptz{Time: expiresAt, Valid: true},
	})
	if err != nil {
		return Session{}, err
	}

	return Session{
		PublicID:  row.PublicID.String(),
		ExpiresAt: row.ExpiresAt.Time,
	}, nil
}

// Revoke marque la session revoquee. la ligne est gardee pour l'audit,
// jamais supprimee : "pourquoi suis-je deconnecte" doit rester repondable.
func (r *Repository) Revoke(ctx context.Context, tokenHash []byte) error {
	return r.q.RevokeSessionByHash(ctx, sqlc.RevokeSessionByHashParams{
		TokenHash: tokenHash,
		RevokedReason: sqlc.NullSessionRevokedReason{
			SessionRevokedReason: sqlc.SessionRevokedReasonLogout,
			Valid:                true,
		},
	})
}
