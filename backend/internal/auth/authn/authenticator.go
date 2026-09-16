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

// Identity : qui appelle.
//
// Les deux ids, et c'est voulu. UserPublicID est le sujet des tuples
// (`user:<uuid>`), UserID est ce que le SQL et les handlers manipulent. Les
// porter ensemble est ce qui permet a l'intercepteur de remplir les champs
// int64 des requetes sans une resolution supplementaire, et donc de garantir
// que l'objet verifie et la ligne touchee sont le meme objet.
type Identity struct {
	UserID       int64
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

	return Identity{UserID: details.UserID, UserPublicID: details.UserPublicID}, nil
}

// identityKey : cle privee du contexte. Type dedie, pas une string, pour qu'un
// autre package ne puisse pas ecrire dessus par accident.
type identityKey struct{}

// NewContext attache l'identite resolue au contexte de la requete.
func NewContext(ctx context.Context, identity Identity) context.Context {
	return context.WithValue(ctx, identityKey{}, identity)
}

// FromContext lit l'identite attachee par l'intercepteur.
//
// Le booleen n'est pas decoratif : un handler joignable sans authentification
// (AuthService, le catalogue) n'en a pas, et confondre "anonyme" avec
// "utilisateur 0" est exactement le genre de confusion qui fait passer une
// requete anonyme pour une requete legitime.
func FromContext(ctx context.Context) (Identity, bool) {
	identity, ok := ctx.Value(identityKey{}).(Identity)
	return identity, ok
}
