package security

import (
	"context"
	"errors"
	"log"
	"time"

	"example.com/music-app/internal/repositories"
)

// Five distinct rejection causes for unauthenticated requests.
var (
	ErrUnknownToken    = errors.New("unknown token")
	ErrRevoked         = errors.New("session revoked")
	ErrExpired         = errors.New("session expired")
	ErrIdle            = errors.New("session idle too long")
	ErrAccountInactive = errors.New("account not active")
)

// SessionStore defines the session repository interface required for authentication.
type SessionStore interface {
	FindByHash(ctx context.Context, tokenHash []byte) (repositories.SessionDetails, error)
	Touch(ctx context.Context, sessionID int64) error
}

// DefaultIdleTimeout defines inactivity duration before a session expires.
const DefaultIdleTimeout = 7 * 24 * time.Hour

// touchInterval regulates session touch frequency to avoid excessive database writes.
const touchInterval = time.Minute

// TokenHasher computes fingerprints for incoming plain session tokens.
type TokenHasher interface {
	HashSessionToken(token string) []byte
}

// Identity represents the authenticated caller context.
type Identity struct {
	UserID       int64
	UserPublicID string
	ClientID     string
}

// Authenticator validates session tokens against the database store.
type Authenticator struct {
	sessions    SessionStore
	hasher      TokenHasher
	idleTimeout time.Duration
	now         func() time.Time
}

// NewAuthenticator creates a new session Authenticator.
func NewAuthenticator(sessions SessionStore, hasher TokenHasher, idleTimeout time.Duration) *Authenticator {
	if idleTimeout <= 0 {
		idleTimeout = DefaultIdleTimeout
	}
	return &Authenticator{
		sessions:    sessions,
		hasher:      hasher,
		idleTimeout: idleTimeout,
		now:         time.Now,
	}
}

// Authenticate resolves a raw session token into an authenticated Identity.
func (a *Authenticator) Authenticate(ctx context.Context, token string) (Identity, error) {
	if token == "" {
		return Identity{}, ErrUnknownToken
	}

	details, err := a.sessions.FindByHash(ctx, a.hasher.HashSessionToken(token))
	if err != nil {
		if errors.Is(err, repositories.ErrSessionNotFound) {
			return Identity{}, ErrUnknownToken
		}
		return Identity{}, err
	}

	if details.IsRevoked {
		return Identity{}, ErrRevoked
	}

	now := a.now()
	if !details.ExpiresAt.After(now) {
		return Identity{}, ErrExpired
	}

	idle := now.Sub(details.LastUsedAt)
	if idle >= a.idleTimeout {
		return Identity{}, ErrIdle
	}

	if details.UserStatus != "active" {
		return Identity{}, ErrAccountInactive
	}

	if idle >= touchInterval {
		if err := a.sessions.Touch(ctx, details.ID); err != nil {
			log.Printf("security: touch session %d: %v", details.ID, err)
		}
	}

	return Identity{
		UserID:       details.UserID,
		UserPublicID: details.UserPublicID,
		ClientID:     details.SessionPublicID,
	}, nil
}

type identityKey struct{}

// NewContext attaches an authenticated Identity to the request context.
func NewContext(ctx context.Context, identity Identity) context.Context {
	return context.WithValue(ctx, identityKey{}, identity)
}

// FromContext extracts the authenticated Identity from the request context.
func FromContext(ctx context.Context) (Identity, bool) {
	identity, ok := ctx.Value(identityKey{}).(Identity)
	return identity, ok
}
