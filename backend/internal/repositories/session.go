package repositories

import (
	"context"
	"errors"
	"time"

	sqlc "example.com/music-app/db/sqlc"
	"github.com/jackc/pgx/v5"
	"github.com/jackc/pgx/v5/pgtype"
)

var ErrSessionNotFound = errors.New("session not found")

// Session represents session public info.
type Session struct {
	PublicID  string
	ExpiresAt time.Time
}

// SessionDetails represents full session metadata.
type SessionDetails struct {
	ID              int64
	UserID          int64
	UserPublicID    string
	SessionPublicID string
	ExpiresAt       time.Time
	LastUsedAt      time.Time
	RevokedAt       time.Time
	IsRevoked       bool
	UserStatus      string
}

type SessionRepository struct {
	q *sqlc.Queries
}

func NewSessionRepository(db sqlc.DBTX) *SessionRepository {
	return &SessionRepository{q: sqlc.New(db)}
}

// Create records a new session.
func (r *SessionRepository) Create(ctx context.Context, userID int64, tokenHash []byte, expiresAt time.Time) (Session, error) {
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

// Revoke revokes the session.
func (r *SessionRepository) Revoke(ctx context.Context, tokenHash []byte) error {
	return r.q.RevokeSessionByHash(ctx, sqlc.RevokeSessionByHashParams{
		TokenHash: tokenHash,
		RevokedReason: sqlc.NullSessionRevokedReason{
			SessionRevokedReason: sqlc.SessionRevokedReasonLogout,
			Valid:                true,
		},
	})
}

// FindByHash retrieves session details by token hash.
func (r *SessionRepository) FindByHash(ctx context.Context, tokenHash []byte) (SessionDetails, error) {
	row, err := r.q.GetSessionByHash(ctx, tokenHash)
	if err != nil {
		if errors.Is(err, pgx.ErrNoRows) {
			return SessionDetails{}, ErrSessionNotFound
		}
		return SessionDetails{}, err
	}

	return SessionDetails{
		ID:              row.UserSession.ID,
		UserID:          row.UserSession.UserID,
		UserPublicID:    row.UserPublicID.String(),
		SessionPublicID: row.UserSession.PublicID.String(),
		ExpiresAt:       row.UserSession.ExpiresAt.Time,
		LastUsedAt:      row.UserSession.LastUsedAt.Time,
		RevokedAt:       row.UserSession.RevokedAt.Time,
		IsRevoked:       row.UserSession.RevokedAt.Valid,
		UserStatus:      string(row.UserStatus),
	}, nil
}

// Touch extends the session activity timestamp.
func (r *SessionRepository) Touch(ctx context.Context, sessionID int64) error {
	return r.q.TouchSession(ctx, sessionID)
}
