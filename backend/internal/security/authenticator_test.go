package security

import (
	"bytes"
	"context"
	"errors"
	"testing"
	"time"

	"example.com/music-app/internal/repositories"
)

type fakeHasher struct{}

func (fakeHasher) HashSessionToken(token string) []byte {
	return []byte("hash-de-" + token)
}

type fakeFinder struct {
	details repositories.SessionDetails
	err     error
	gotHash []byte
	called  bool

	touchErr error
	touched  []int64
}

func (f *fakeFinder) Touch(ctx context.Context, sessionID int64) error {
	f.touched = append(f.touched, sessionID)
	return f.touchErr
}

func (f *fakeFinder) FindByHash(ctx context.Context, tokenHash []byte) (repositories.SessionDetails, error) {
	f.called = true
	f.gotHash = tokenHash
	if f.err != nil {
		return repositories.SessionDetails{}, f.err
	}
	return f.details, nil
}

var fixedNow = time.Date(2026, 8, 22, 12, 0, 0, 0, time.UTC)

const testIdle = 24 * time.Hour

func newTestAuth(finder SessionStore) *Authenticator {
	a := NewAuthenticator(finder, fakeHasher{}, testIdle)
	a.now = func() time.Time { return fixedNow }
	return a
}

func validSession() repositories.SessionDetails {
	return repositories.SessionDetails{
		ID:           42,
		UserPublicID: "uuid-user",
		ExpiresAt:    fixedNow.Add(30 * 24 * time.Hour),
		LastUsedAt:   fixedNow.Add(-time.Second),
		UserStatus:   "active",
	}
}

func TestAuthenticateResolvesIdentity(t *testing.T) {
	finder := &fakeFinder{details: validSession()}
	id, err := newTestAuth(finder).Authenticate(context.Background(), "token-clair")
	if err != nil {
		t.Fatalf("Authenticate: %v", err)
	}

	if id.UserPublicID != "uuid-user" {
		t.Errorf("UserPublicID = %q", id.UserPublicID)
	}
	if bytes.Equal(finder.gotHash, []byte("token-clair")) {
		t.Error("plain token transmitted to repository")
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

	idle := validSession()
	idle.LastUsedAt = fixedNow.Add(-testIdle - time.Second)

	cases := []struct {
		name   string
		finder *fakeFinder
		want   error
	}{
		{"unknown token", &fakeFinder{err: repositories.ErrSessionNotFound}, ErrUnknownToken},
		{"revoked session", &fakeFinder{details: revoked}, ErrRevoked},
		{"expired session", &fakeFinder{details: expired}, ErrExpired},
		{"suspended account", &fakeFinder{details: suspended}, ErrAccountInactive},
		{"idle session", &fakeFinder{details: idle}, ErrIdle},
	}

	for _, tc := range cases {
		t.Run(tc.name, func(t *testing.T) {
			_, err := newTestAuth(tc.finder).Authenticate(context.Background(), "token-clair")
			if !errors.Is(err, tc.want) {
				t.Fatalf("expected %v, got %v", tc.want, err)
			}
		})
	}
}

func TestAuthenticateRejectsEmptyToken(t *testing.T) {
	finder := &fakeFinder{details: validSession()}

	_, err := newTestAuth(finder).Authenticate(context.Background(), "")
	if !errors.Is(err, ErrUnknownToken) {
		t.Fatalf("expected ErrUnknownToken, got %v", err)
	}
	if finder.called {
		t.Error("database touched despite empty token")
	}
}

func TestExpiryIsExclusive(t *testing.T) {
	atLimit := validSession()
	atLimit.ExpiresAt = fixedNow

	_, err := newTestAuth(&fakeFinder{details: atLimit}).Authenticate(context.Background(), "token-clair")
	if !errors.Is(err, ErrExpired) {
		t.Fatalf("session expiring exactly now should be rejected, got %v", err)
	}
}

func TestAuthenticatePropagatesRepositoryError(t *testing.T) {
	boom := errors.New("db down")

	_, err := newTestAuth(&fakeFinder{err: boom}).Authenticate(context.Background(), "token-clair")
	if !errors.Is(err, boom) {
		t.Fatalf("expected repository error, got %v", err)
	}
}

func TestIdleIsExclusive(t *testing.T) {
	atLimit := validSession()
	atLimit.LastUsedAt = fixedNow.Add(-testIdle)

	_, err := newTestAuth(&fakeFinder{details: atLimit}).Authenticate(context.Background(), "token-clair")
	if !errors.Is(err, ErrIdle) {
		t.Fatalf("session idle exactly at window boundary should be rejected, got %v", err)
	}
}

func TestTouchOnlyPastInterval(t *testing.T) {
	cases := []struct {
		name      string
		lastUsed  time.Duration
		wantTouch bool
	}{
		{"used 1 second ago", time.Second, false},
		{"used 1 minute ago", time.Minute, true},
		{"used 1 hour ago", time.Hour, true},
	}

	for _, tc := range cases {
		t.Run(tc.name, func(t *testing.T) {
			details := validSession()
			details.LastUsedAt = fixedNow.Add(-tc.lastUsed)
			finder := &fakeFinder{details: details}

			if _, err := newTestAuth(finder).Authenticate(context.Background(), "token-clair"); err != nil {
				t.Fatalf("Authenticate: %v", err)
			}
			if got := len(finder.touched) == 1; got != tc.wantTouch {
				t.Fatalf("touched = %v, expected touch = %v", finder.touched, tc.wantTouch)
			}
			if tc.wantTouch && finder.touched[0] != details.ID {
				t.Errorf("touched session %d, expected %d", finder.touched[0], details.ID)
			}
		})
	}
}

func TestRejectedSessionIsNotTouched(t *testing.T) {
	idle := validSession()
	idle.LastUsedAt = fixedNow.Add(-testIdle - time.Hour)
	finder := &fakeFinder{details: idle}

	_, _ = newTestAuth(finder).Authenticate(context.Background(), "token-clair")
	if len(finder.touched) != 0 {
		t.Fatalf("rejected session touched: %v", finder.touched)
	}
}

func TestTouchFailureDoesNotReject(t *testing.T) {
	details := validSession()
	details.LastUsedAt = fixedNow.Add(-time.Hour)
	finder := &fakeFinder{details: details, touchErr: errors.New("db down")}

	if _, err := newTestAuth(finder).Authenticate(context.Background(), "token-clair"); err != nil {
		t.Fatalf("touch failure should not reject request, got %v", err)
	}
}
