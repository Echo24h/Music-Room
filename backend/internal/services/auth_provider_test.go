package services

import (
	"context"
	"testing"
	"time"

	"github.com/TomWeimer/Dobermann"
	gooddogsv1 "github.com/TomWeimer/GoodDogs/gen/go/gooddogs/v1"
	"example.com/music-app/internal/auth/login"
	"example.com/music-app/internal/auth/logout"
	"example.com/music-app/internal/auth/register"
	"example.com/music-app/internal/session"
	"example.com/music-app/internal/user"
)

type fakeUserRepo struct {
	createdUser user.User
	creds       user.Credentials
}

func (f *fakeUserRepo) Create(ctx context.Context, displayName, email, passwordHash string) (user.User, error) {
	return f.createdUser, nil
}

func (f *fakeUserRepo) FindCredentialsByEmail(ctx context.Context, email string) (user.Credentials, error) {
	return f.creds, nil
}

type fakeHasher struct{}

func (f *fakeHasher) Hash(password string) (string, error) {
	return "hashed_" + password, nil
}

func (f *fakeHasher) Verify(password, hash string) error {
	if hash == "hashed_"+password {
		return nil
	}
	return login.ErrInvalidCredentials
}

type fakeSessionRepo struct {
	revokedTokenHash []byte
}

func (f *fakeSessionRepo) Create(ctx context.Context, userID int64, tokenHash []byte, expiresAt time.Time) (session.Session, error) {
	return session.Session{
		PublicID:  "sess-pub-1",
		ExpiresAt: expiresAt,
	}, nil
}

func (f *fakeSessionRepo) Revoke(ctx context.Context, tokenHash []byte) error {
	f.revokedTokenHash = tokenHash
	return nil
}

type fakeTokens struct{}

func (f *fakeTokens) NewSessionToken() (string, []byte, error) {
	return "token-session-abc", []byte("hash-session-abc"), nil
}

func (f *fakeTokens) HashSessionToken(token string) []byte {
	return []byte("hash-" + token)
}

type fakeAttempts struct{}

func (f *fakeAttempts) Record(ctx context.Context, email string, succeeded bool, reason string) error {
	return nil
}

func (f *fakeAttempts) CountRecentFailures(ctx context.Context, email string, since time.Time) (int64, error) {
	return 0, nil
}

func TestDobermannAuthProvider_InterfaceCompliance(t *testing.T) {
	var _ dobermann.AuthProvider = (*DobermannAuthProvider)(nil)
}

func TestDobermannAuthProvider_RegisterAndLogin(t *testing.T) {
	userRepo := &fakeUserRepo{
		createdUser: user.User{
			ID:          10,
			PublicID:    "usr-public-10",
			DisplayName: "Alice",
			Email:       "alice@example.com",
		},
		creds: user.Credentials{
			ID:            10,
			PublicID:      "usr-public-10",
			DisplayName:   "Alice",
			Email:         "alice@example.com",
			HasPassword:   true,
			PasswordHash:  "hashed_secret123",
			Status:        "active",
			EmailVerified: true,
		},
	}
	hasher := &fakeHasher{}
	tokenGen := &fakeTokens{}
	sessionRepo := &fakeSessionRepo{}
	attempts := &fakeAttempts{}

	regSvc := register.NewService(userRepo, hasher, 8)
	loginSvc := login.NewService(userRepo, sessionRepo, hasher, tokenGen, attempts, 24*time.Hour)
	logoutSvc := logout.NewService(sessionRepo, tokenGen)

	provider := NewDobermannAuthProvider(regSvc, loginSvc, logoutSvc, nil, nil, nil)

	ctx := context.Background()

	// 1. Test Register
	regResp, err := provider.Register(ctx, &gooddogsv1.RegisterRequest{
		Email:       "alice@example.com",
		Password:    "secret123",
		DisplayName: "Alice",
	})
	if err != nil {
		t.Fatalf("Register failed: %v", err)
	}
	if regResp.GetUserId() != "usr-public-10" {
		t.Fatalf("unexpected user ID: %s", regResp.GetUserId())
	}

	// 2. Test Login
	loginResp, err := provider.Login(ctx, &gooddogsv1.LoginRequest{
		Email:    "alice@example.com",
		Password: "secret123",
		Device: &gooddogsv1.DeviceInfo{
			DeviceId: "dev-iphone-1",
		},
	})
	if err != nil {
		t.Fatalf("Login failed: %v", err)
	}
	if loginResp.GetSessionToken() != "token-session-abc" {
		t.Fatalf("unexpected token: %s", loginResp.GetSessionToken())
	}
	if loginResp.GetClientId() != "sess-pub-1" {
		t.Fatalf("unexpected client ID: %s", loginResp.GetClientId())
	}

	// 3. Test Logout
	logoutCtx := ctxWithAuth("Bearer token-session-abc")
	logoutResp, err := provider.Logout(logoutCtx, &gooddogsv1.LogoutRequest{})
	if err != nil {
		t.Fatalf("Logout failed: %v", err)
	}
	if logoutResp == nil {
		t.Fatalf("expected non-nil logout response")
	}
}
