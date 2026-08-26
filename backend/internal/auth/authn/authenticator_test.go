package authn

import (
	"bytes"
	"context"
	"errors"
	"testing"
	"time"

	"example.com/music-app/internal/session"
)

// --- doublures ---------------------------------------------------------------

type fakeHasher struct{}

func (fakeHasher) HashSessionToken(token string) []byte {
	return []byte("hash-de-" + token)
}

type fakeFinder struct {
	details session.Details
	err     error
	gotHash []byte
	called  bool
}

func (f *fakeFinder) FindByHash(ctx context.Context, tokenHash []byte) (session.Details, error) {
	f.called = true
	f.gotHash = tokenHash
	if f.err != nil {
		return session.Details{}, f.err
	}
	return f.details, nil
}

// instant fixe : les tests ne dependent pas de l'heure reelle
var fixedNow = time.Date(2026, 8, 22, 12, 0, 0, 0, time.UTC)

func newTestAuth(finder SessionFinder) *Authenticator {
	a := NewAuthenticator(finder, fakeHasher{})
	a.now = func() time.Time { return fixedNow }
	return a
}

// session valide de reference
func validSession() session.Details {
	return session.Details{
		UserPublicID: "uuid-user",
		ExpiresAt:    fixedNow.Add(24 * time.Hour),
		UserStatus:   "active",
	}
}

// --- tests -------------------------------------------------------------------

func TestAuthenticateResolvesIdentity(t *testing.T) {
	finder := &fakeFinder{details: validSession()}
	id, err := newTestAuth(finder).Authenticate(context.Background(), "token-clair")
	if err != nil {
		t.Fatalf("Authenticate: %v", err)
	}

	if id.UserPublicID != "uuid-user" {
		t.Errorf("UserPublicID = %q", id.UserPublicID)
	}
	// la base ne recoit que l'empreinte, jamais le token clair
	if bytes.Equal(finder.gotHash, []byte("token-clair")) {
		t.Error("le token clair a ete transmis au repository")
	}
}

func TestAuthenticateRejects(t *testing.T) {
	revoked := validSession()
	revoked.IsRevoked = true
	revoked.RevokedAt = fixedNow.Add(-time.Hour)

	expired := validSession()
	expired.ExpiresAt = fixedNow.Add(-time.Second)

	suspended := validSession()
	suspended.UserStatus = "suspended"

	cases := []struct {
		name   string
		finder *fakeFinder
		want   error
	}{
		{"token inconnu", &fakeFinder{err: session.ErrNotFound}, ErrUnknownToken},
		{"session revoquee", &fakeFinder{details: revoked}, ErrRevoked},
		{"session expiree", &fakeFinder{details: expired}, ErrExpired},
		{"compte suspendu", &fakeFinder{details: suspended}, ErrAccountInactive},
	}

	for _, tc := range cases {
		t.Run(tc.name, func(t *testing.T) {
			_, err := newTestAuth(tc.finder).Authenticate(context.Background(), "token-clair")
			if !errors.Is(err, tc.want) {
				t.Fatalf("attendu %v, got %v", tc.want, err)
			}
		})
	}
}

func TestAuthenticateRejectsEmptyToken(t *testing.T) {
	finder := &fakeFinder{details: validSession()}

	_, err := newTestAuth(finder).Authenticate(context.Background(), "")
	if !errors.Is(err, ErrUnknownToken) {
		t.Fatalf("attendu ErrUnknownToken, got %v", err)
	}
	if finder.called {
		t.Error("la base a ete touchee malgre un token vide")
	}
}

func TestExpiryIsExclusive(t *testing.T) {
	// expire exactement maintenant : doit etre refuse, pas accepte
	atLimit := validSession()
	atLimit.ExpiresAt = fixedNow

	_, err := newTestAuth(&fakeFinder{details: atLimit}).Authenticate(context.Background(), "token-clair")
	if !errors.Is(err, ErrExpired) {
		t.Fatalf("une session expirant pile maintenant doit etre refusee, got %v", err)
	}
}

func TestAuthenticatePropagatesRepositoryError(t *testing.T) {
	boom := errors.New("db down")

	_, err := newTestAuth(&fakeFinder{err: boom}).Authenticate(context.Background(), "token-clair")
	if !errors.Is(err, boom) {
		t.Fatalf("attendu l'erreur du repository, got %v", err)
	}
}
