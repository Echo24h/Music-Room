package repositories

import (
	"context"
	"errors"
	"time"

	sqlc "example.com/music-app/db/sqlc"
	"github.com/jackc/pgx/v5"
	"github.com/jackc/pgx/v5/pgtype"
)

var ErrTokenNotFound = errors.New("token not found")

type TokenPurpose string

const (
	PurposeEmailVerification TokenPurpose = "email_verification"
	PurposePasswordReset     TokenPurpose = "password_reset"
)

// TokenDetails contains token metadata.
type TokenDetails struct {
	ID              int64
	UserID          int64
	UserPublicID    string
	ExpiresAt       time.Time
	IsConsumed      bool
	IsEmailVerified bool
}

type TokenRepository struct {
	q *sqlc.Queries
}

func NewTokenRepository(db sqlc.DBTX) *TokenRepository {
	return &TokenRepository{q: sqlc.New(db)}
}

// Issue consumes pending tokens and creates a new one.
func (r *TokenRepository) Issue(ctx context.Context, userID int64, tokenHash []byte, expiresAt time.Time) error {
	if _, err := r.q.ConsumePendingTokens(ctx, sqlc.ConsumePendingTokensParams{
		UserID:  userID,
		Purpose: sqlc.TokenPurposeEmailVerification,
	}); err != nil {
		return err
	}

	_, err := r.q.CreateUserToken(ctx, sqlc.CreateUserTokenParams{
		UserID:    userID,
		Purpose:   sqlc.TokenPurposeEmailVerification,
		TokenHash: tokenHash,
		ExpiresAt: pgtype.Timestamptz{Time: expiresAt, Valid: true},
	})
	return err
}

// FindByHash retrieves token details by hash.
func (r *TokenRepository) FindByHash(ctx context.Context, tokenHash []byte) (TokenDetails, error) {
	row, err := r.q.GetUserTokenByHash(ctx, tokenHash)
	if err != nil {
		if errors.Is(err, pgx.ErrNoRows) {
			return TokenDetails{}, ErrTokenNotFound
		}
		return TokenDetails{}, err
	}

	return TokenDetails{
		ID:              row.ID,
		UserID:          row.UserID,
		UserPublicID:    row.UserPublicID.String(),
		ExpiresAt:       row.ExpiresAt.Time,
		IsConsumed:      row.ConsumedAt.Valid,
		IsEmailVerified: row.EmailVerifiedAt.Valid,
	}, nil
}

// Consume marks the token as used.
func (r *TokenRepository) Consume(ctx context.Context, tokenID int64) (bool, error) {
	rows, err := r.q.ConsumeUserToken(ctx, tokenID)
	if err != nil {
		return false, err
	}
	return rows > 0, nil
}

// MarkEmailVerified marks user's email as verified.
func (r *TokenRepository) MarkEmailVerified(ctx context.Context, userID int64) error {
	_, err := r.q.MarkEmailVerified(ctx, userID)
	return err
}

// FindEmail returns user's email and verification status.
func (r *TokenRepository) FindEmail(ctx context.Context, userID int64) (email string, verified bool, err error) {
	row, err := r.q.GetUserEmailVerification(ctx, userID)
	if err != nil {
		if errors.Is(err, pgx.ErrNoRows) {
			return "", false, ErrTokenNotFound
		}
		return "", false, err
	}
	return row.Email, row.EmailVerifiedAt.Valid, nil
}

func (r *TokenRepository) IssueCode(ctx context.Context, userID int64, purpose TokenPurpose, tokenHash []byte, expiresAt time.Time) error {
	p := sqlc.TokenPurpose(purpose)

	if _, err := r.q.ConsumePendingTokens(ctx, sqlc.ConsumePendingTokensParams{
		UserID:  userID,
		Purpose: p,
	}); err != nil {
		return err
	}

	_, err := r.q.CreateUserToken(ctx, sqlc.CreateUserTokenParams{
		UserID:    userID,
		Purpose:   p,
		TokenHash: tokenHash,
		ExpiresAt: pgtype.Timestamptz{Time: expiresAt, Valid: true},
	})
	return err
}

func (r *TokenRepository) UseCodeAttempt(ctx context.Context, userID int64, purpose TokenPurpose, maxAttempts int16) (int64, []byte, error) {
	row, err := r.q.UseTokenAttempt(ctx, sqlc.UseTokenAttemptParams{
		UserID:      userID,
		Purpose:     sqlc.TokenPurpose(purpose),
		MaxAttempts: maxAttempts,
	})
	if err != nil {
		if errors.Is(err, pgx.ErrNoRows) {
			return 0, nil, ErrTokenNotFound
		}
		return 0, nil, err
	}
	return row.ID, row.TokenHash, nil
}

func (r *TokenRepository) CountRecentCodes(ctx context.Context, userID int64, purpose TokenPurpose, shortSince, longSince time.Time) (int64, int64, error) {
	row, err := r.q.CountRecentTokens(ctx, sqlc.CountRecentTokensParams{
		ShortSince: pgtype.Timestamptz{Time: shortSince, Valid: true},
		UserID:     userID,
		Purpose:    sqlc.TokenPurpose(purpose),
		LongSince:  pgtype.Timestamptz{Time: longSince, Valid: true},
	})
	if err != nil {
		return 0, 0, err
	}
	return row.ShortWindow, row.LongWindow, nil
}
