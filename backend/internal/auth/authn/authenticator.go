// package authn : resout un token de session en utilisateur.
// pas de grpc, pas de sql. appele par l'intercepteur grpc et par le
// handshake websocket.
package authn

import (
	"context"
	"errors"
	"time"

	"example.com/music-app/internal/session"
)

// quatre refus distincts. le client les verra tous en Unauthenticated,
// mais les logs doivent savoir lequel (data-model 5).
var (
	ErrUnknownToken    = errors.New("unknown token")
	ErrRevoked         = errors.New("session revoked")
	ErrExpired         = errors.New("session expired")
	ErrAccountInactive = errors.New("account not active")
)

// SessionFinder : la part du repository utilisee ici.
type SessionFinder interface {
	FindByHash(ctx context.Context, tokenHash []byte) (session.Details, error)
}

// TokenHasher : recalcule l'empreinte du token presente.
type TokenHasher interface {
	HashSessionToken(token string) []byte
}

// Identity : qui appelle. c'est ce que les permissions attendent.
type Identity struct {
	UserPublicID string
}

type Authenticator struct {
	sessions SessionFinder
	hasher   TokenHasher
	now      func() time.Time
}

func NewAuthenticator(sessions SessionFinder, hasher TokenHasher) *Authenticator {
	return &Authenticator{
		sessions: sessions,
		hasher:   hasher,
		now:      time.Now,
	}
}

// Authenticate resout le token en identite.
// verifie dans cet ordre : existe, pas revoque, pas expire, compte actif.
func (a *Authenticator) Authenticate(ctx context.Context, token string) (Identity, error) {
	if token == "" {
		return Identity{}, ErrUnknownToken
	}

	details, err := a.sessions.FindByHash(ctx, a.hasher.HashSessionToken(token))
	if err != nil {
		if errors.Is(err, session.ErrNotFound) {
			return Identity{}, ErrUnknownToken
		}
		return Identity{}, err
	}

	if details.IsRevoked {
		return Identity{}, ErrRevoked
	}

	if !details.ExpiresAt.After(a.now()) {
		return Identity{}, ErrExpired
	}

	if details.UserStatus != "active" {
		return Identity{}, ErrAccountInactive
	}

	return Identity{UserPublicID: details.UserPublicID}, nil
}
