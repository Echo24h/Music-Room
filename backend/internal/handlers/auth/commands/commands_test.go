package commands

import (
	"context"
	"errors"
	"testing"
	"time"

	"example.com/music-app/internal/infra/mailer"
	"example.com/music-app/internal/infra/oauth"
	"example.com/music-app/internal/repositories"
)

type testUserStore struct {
	createdUser repositories.User
	creds       repositories.UserCredentials
	linked      map[string]string
	pwReset     string
}

func (t *testUserStore) Create(ctx context.Context, displayName, email, passwordHash string) (repositories.User, error) {
	if email == "taken@test.com" {
		return repositories.User{}, repositories.ErrEmailTaken
	}
	return t.createdUser, nil
}

func (t *testUserStore) FindCredentialsByEmail(ctx context.Context, email string) (repositories.UserCredentials, error) {
	if email == "unknown@test.com" {
		return repositories.UserCredentials{}, repositories.ErrNotFound
	}
	return t.creds, nil
}

func (t *testUserStore) FindByProviderIdentity(ctx context.Context, provider, providerUserID string) (repositories.UserCredentials, error) {
	if id, ok := t.linked[provider]; ok && id == providerUserID {
		return t.creds, nil
	}
	return repositories.UserCredentials{}, repositories.ErrNotFound
}

func (t *testUserStore) CreateFromOAuth(ctx context.Context, displayName, email string, emailVerified bool) (repositories.UserCredentials, error) {
	return t.creds, nil
}

func (t *testUserStore) LinkOAuthIdentity(ctx context.Context, userID int64, provider, providerUserID, providerEmail string) error {
	if t.linked == nil {
		t.linked = make(map[string]string)
	}
	t.linked[provider] = providerUserID
	return nil
}

func (t *testUserStore) UnlinkOAuthIdentity(ctx context.Context, userID int64, provider string) error {
	delete(t.linked, provider)
	return nil
}

func (t *testUserStore) ResetPassword(ctx context.Context, userID int64, passwordHash string) error {
	t.pwReset = passwordHash
	return nil
}

type testSessionStore struct {
	sess    repositories.Session
	revoked []byte
}

func (t *testSessionStore) Create(ctx context.Context, userID int64, tokenHash []byte, expiresAt time.Time) (repositories.Session, error) {
	return t.sess, nil
}

func (t *testSessionStore) Revoke(ctx context.Context, tokenHash []byte) error {
	t.revoked = tokenHash
	return nil
}

type testTokenStore struct {
	issuedCode string
	consumed   bool
	verified   bool
	email      string
}

func (t *testTokenStore) IssueCode(ctx context.Context, userID int64, purpose repositories.TokenPurpose, tokenHash []byte, expiresAt time.Time) error {
	return nil
}

func (t *testTokenStore) UseCodeAttempt(ctx context.Context, userID int64, purpose repositories.TokenPurpose, maxAttempts int16) (int64, []byte, error) {
	if t.issuedCode == "" {
		return 0, nil, repositories.ErrTokenNotFound
	}
	return 1, []byte("hash-" + t.issuedCode), nil
}

func (t *testTokenStore) Consume(ctx context.Context, tokenID int64) (bool, error) {
	t.consumed = true
	return true, nil
}

func (t *testTokenStore) CountRecentCodes(ctx context.Context, userID int64, purpose repositories.TokenPurpose, shortSince, longSince time.Time) (int64, int64, error) {
	return 0, 0, nil
}

func (t *testTokenStore) FindEmail(ctx context.Context, userID int64) (string, bool, error) {
	return t.email, t.verified, nil
}

func (t *testTokenStore) MarkEmailVerified(ctx context.Context, userID int64) error {
	t.verified = true
	return nil
}

type testAttemptStore struct {
	failures int64
}

func (t *testAttemptStore) Record(ctx context.Context, email string, succeeded bool, reason string) error {
	return nil
}

func (t *testAttemptStore) CountRecentFailures(ctx context.Context, email string, since time.Time) (int64, error) {
	return t.failures, nil
}

type testHasher struct{}

func (t *testHasher) Hash(password string) (string, error) {
	return "hashed_" + password, nil
}

func (t *testHasher) Verify(password, hash string) error {
	if hash == "hashed_"+password {
		return nil
	}
	return errors.New("bad password")
}

type testTokenGen struct{}

func (t *testTokenGen) NewSessionToken() (string, []byte, error) {
	return "tok-raw", []byte("tok-hash"), nil
}

func (t *testTokenGen) NewEmailCode() (string, []byte, error) {
	return "999999", []byte("hash-999999"), nil
}

func (t *testTokenGen) HashSessionToken(code string) []byte {
	return []byte("hash-" + code)
}

type testMailer struct {
	sent []mailer.Mail
}

func (t *testMailer) Send(ctx context.Context, m mailer.Mail) error {
	t.sent = append(t.sent, m)
	return nil
}

type testOAuthProvider struct {
	name string
}

func (t *testOAuthProvider) Name() string { return t.name }
func (t *testOAuthProvider) Exchange(ctx context.Context, code, redirectURI string) (oauth.Profile, error) {
	return oauth.Profile{
		ProviderUserID: "ext-123",
		Email:          "oauth@test.com",
		DisplayName:    "OAuth User",
		EmailVerified:  true,
	}, nil
}

type testOAuthRegistry struct {
	p oauth.Provider
}

func (t *testOAuthRegistry) Get(name string) (oauth.Provider, error) {
	if t.p != nil && t.p.Name() == name {
		return t.p, nil
	}
	return nil, ErrUnknownProvider
}

func TestAuthCommands_FullFlow(t *testing.T) {
	ctx := context.Background()

	users := &testUserStore{
		createdUser: repositories.User{ID: 1, PublicID: "pub-1", DisplayName: "Alice", Email: "alice@test.com"},
		creds: repositories.Credentials{
			ID: 1, PublicID: "pub-1", DisplayName: "Alice", Email: "alice@test.com",
			HasPassword: true, PasswordHash: "hashed_goodpwd123", Status: "active",
		},
	}
	sessions := &testSessionStore{sess: repositories.Session{PublicID: "sess-1", ExpiresAt: time.Now().Add(time.Hour)}}
	tokens := &testTokenStore{issuedCode: "999999", email: "alice@test.com"}
	attempts := &testAttemptStore{}
	hasher := &testHasher{}
	tokenGen := &testTokenGen{}
	mail := &testMailer{}
	oauthReg := &testOAuthRegistry{p: &testOAuthProvider{name: "google"}}

	cmds := NewCommands(users, sessions, tokens, attempts, hasher, tokenGen, oauthReg, mail, Config{})

	// 1. Register validation
	_, err := cmds.Register(ctx, "invalid-email", "goodpwd123", "Alice")
	if !errors.Is(err, ErrEmailInvalid) {
		t.Fatalf("expected ErrEmailInvalid, got %v", err)
	}
	_, err = cmds.Register(ctx, "a@b.com", "short", "Alice")
	if !errors.Is(err, ErrPasswordTooShort) {
		t.Fatalf("expected ErrPasswordTooShort, got %v", err)
	}
	u, err := cmds.Register(ctx, "alice@test.com", "goodpwd123", "Alice")
	if err != nil || u.ID != 1 {
		t.Fatalf("register failed: %v", err)
	}

	// 2. Login
	_, err = cmds.Login(ctx, "alice@test.com", "wrongpwd")
	if !errors.Is(err, ErrInvalidCredentials) {
		t.Fatalf("expected ErrInvalidCredentials, got %v", err)
	}

	loginRes, err := cmds.Login(ctx, "alice@test.com", "goodpwd123")
	if err != nil || loginRes.SessionToken != "tok-raw" {
		t.Fatalf("login failed: %v", err)
	}

	// 3. Logout
	err = cmds.Logout(ctx, "tok-raw")
	if err != nil || string(sessions.revoked) != "hash-tok-raw" {
		t.Fatalf("logout failed: %v", err)
	}

	// 4. Email verification
	err = cmds.RequestEmailVerification(ctx, 1, "alice@test.com")
	if err != nil || len(mail.sent) == 0 {
		t.Fatalf("request email verification failed: %v", err)
	}
	err = cmds.VerifyEmail(ctx, 1, "999999")
	if err != nil || !tokens.verified {
		t.Fatalf("verify email failed: %v", err)
	}

	// 5. Password reset
	err = cmds.RequestPasswordReset(ctx, "alice@test.com")
	if err != nil {
		t.Fatalf("request password reset failed: %v", err)
	}
	err = cmds.ResetPassword(ctx, "alice@test.com", "999999", "newsecretpassword")
	if err != nil || users.pwReset != "hashed_newsecretpassword" {
		t.Fatalf("reset password failed: %v", err)
	}

	// 6. OAuth
	oauthRes, err := cmds.OAuthLogin(ctx, "google", "code-xyz", "http://redir")
	if err != nil || oauthRes.SessionToken != "tok-raw" {
		t.Fatalf("oauth login failed: %v", err)
	}
	err = cmds.OAuthLink(ctx, 1, "google", "code-xyz", "http://redir")
	if err != nil {
		t.Fatalf("oauth link failed: %v", err)
	}
	err = cmds.OAuthUnlink(ctx, 1, "google")
	if err != nil {
		t.Fatalf("oauth unlink failed: %v", err)
	}
}
