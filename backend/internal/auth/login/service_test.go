package login

import (
	"context"
	"errors"
	"testing"
	"time"

	"example.com/music-app/internal/session"
	"example.com/music-app/internal/user"
)

// --- doublures ---------------------------------------------------------------

type fakeFinder struct {
	creds user.Credentials
	err   error
}

func (f *fakeFinder) FindCredentialsByEmail(ctx context.Context, email string) (user.Credentials, error) {
	if f.err != nil {
		return user.Credentials{}, f.err
	}
	return f.creds, nil
}

type fakeVerifier struct {
	err    error
	called bool
}

func (f *fakeVerifier) Verify(password, encodedHash string) error {
	f.called = true
	return f.err
}

type fakeTokens struct{}

func (fakeTokens) NewSessionToken() (string, []byte, error) {
	return "token-clair", []byte("empreinte"), nil
}

type fakeSessions struct {
	gotUserID    int64
	gotHash      []byte
	gotExpiresAt time.Time
	called       bool
}

func (f *fakeSessions) Create(ctx context.Context, userID int64, tokenHash []byte, expiresAt time.Time) (session.Session, error) {
	f.called = true
	f.gotUserID = userID
	f.gotHash = tokenHash
	f.gotExpiresAt = expiresAt
	return session.Session{PublicID: "uuid-session", ExpiresAt: expiresAt}, nil
}

// compte valide de reference, reutilise par les tests
func activeCreds() user.Credentials {
	return user.Credentials{
		ID:           42,
		PublicID:     "uuid-user",
		DisplayName:  "Neo",
		Email:        "neo@matrix.io",
		PasswordHash: "$argon2id$...",
		HasPassword:  true,
		Status:       "active",
	}
}

// --- tests -------------------------------------------------------------------

func TestLoginCreatesSession(t *testing.T) {
	sessions := &fakeSessions{}
	verifier := &fakeVerifier{}
	svc := NewService(&fakeFinder{creds: activeCreds()}, sessions, verifier, fakeTokens{}, DefaultSessionTTL)

	before := time.Now()
	res, err := svc.Login(context.Background(), " neo@matrix.io ", "hunter2hunter2")
	if err != nil {
		t.Fatalf("Login: %v", err)
	}

	if res.SessionToken != "token-clair" {
		t.Errorf("token = %q", res.SessionToken)
	}
	if !verifier.called {
		t.Error("le mot de passe n'a pas ete verifie")
	}
	if sessions.gotUserID != 42 {
		t.Errorf("session creee pour le mauvais user: %d", sessions.gotUserID)
	}
	// la base ne recoit que l'empreinte, jamais le token clair
	if string(sessions.gotHash) == "token-clair" {
		t.Error("le token clair a ete transmis au repository")
	}
	// expiration ~30 jours dans le futur
	if sessions.gotExpiresAt.Before(before.Add(29 * 24 * time.Hour)) {
		t.Errorf("expiration trop proche: %v", sessions.gotExpiresAt)
	}
}

func TestLoginFailuresAreIndistinguishable(t *testing.T) {
	noPassword := activeCreds()
	noPassword.HasPassword = false // compte cree via google

	suspended := activeCreds()
	suspended.Status = "suspended"

	cases := []struct {
		name     string
		finder   *fakeFinder
		verifier *fakeVerifier
	}{
		{"email inconnu", &fakeFinder{err: user.ErrNotFound}, &fakeVerifier{}},
		{"compte sans mot de passe", &fakeFinder{creds: noPassword}, &fakeVerifier{}},
		{"compte suspendu", &fakeFinder{creds: suspended}, &fakeVerifier{}},
		{"mauvais mot de passe", &fakeFinder{creds: activeCreds()}, &fakeVerifier{err: errors.New("mismatch")}},
	}

	for _, tc := range cases {
		t.Run(tc.name, func(t *testing.T) {
			sessions := &fakeSessions{}
			svc := NewService(tc.finder, sessions, tc.verifier, fakeTokens{}, DefaultSessionTTL)

			_, err := svc.Login(context.Background(), "neo@matrix.io", "peu-importe")
			if !errors.Is(err, ErrInvalidCredentials) {
				t.Fatalf("attendu ErrInvalidCredentials, got %v", err)
			}
			// le message doit etre identique dans les 4 cas
			if err.Error() != "invalid credentials" {
				t.Fatalf("message distinctif: %q", err.Error())
			}
			if sessions.called {
				t.Error("une session a ete creee malgre l'echec")
			}
		})
	}
}

func TestZeroTTLFallsBackToDefault(t *testing.T) {
	sessions := &fakeSessions{}
	svc := NewService(&fakeFinder{creds: activeCreds()}, sessions, &fakeVerifier{}, fakeTokens{}, 0)

	before := time.Now()
	if _, err := svc.Login(context.Background(), "neo@matrix.io", "hunter2hunter2"); err != nil {
		t.Fatalf("Login: %v", err)
	}

	if sessions.gotExpiresAt.Before(before.Add(29 * 24 * time.Hour)) {
		t.Errorf("un ttl a zero doit retomber sur 30 jours, got %v", sessions.gotExpiresAt)
	}
}
