package commands

import (
	"context"
	"crypto/subtle"
	"errors"
	"fmt"
	"net/mail"
	"strings"
	"time"

	"example.com/music-app/internal/infra/mailer"
	"example.com/music-app/internal/infra/oauth"
	"example.com/music-app/internal/repositories"
)

const (
	DefaultMinPasswordLen  = 8
	DefaultSessionTTL      = 30 * 24 * time.Hour
	DefaultCodeTTL         = 15 * time.Minute
	DefaultCodeMaxAttempts = 5

	MaxLoginFailures   = 5
	LoginFailureWindow = 15 * time.Minute

	CodeShortWindow    = time.Minute
	CodeShortWindowMax = 1
	CodeLongWindow     = time.Hour
	CodeLongWindowMax  = 5
)

type User = repositories.User
type Credentials = repositories.UserCredentials
type Session = repositories.Session
type Purpose = repositories.TokenPurpose

type UserStore interface {
	Create(ctx context.Context, displayName, email, passwordHash string) (repositories.User, error)
	FindCredentialsByEmail(ctx context.Context, email string) (repositories.UserCredentials, error)
	FindByProviderIdentity(ctx context.Context, provider, providerUserID string) (repositories.UserCredentials, error)
	CreateFromOAuth(ctx context.Context, displayName, email string, emailVerified bool) (repositories.UserCredentials, error)
	LinkOAuthIdentity(ctx context.Context, userID int64, provider, providerUserID, providerEmail string) error
	UnlinkOAuthIdentity(ctx context.Context, userID int64, provider string) error
	ResetPassword(ctx context.Context, userID int64, passwordHash string) error
}

type SessionStore interface {
	Create(ctx context.Context, userID int64, tokenHash []byte, expiresAt time.Time) (repositories.Session, error)
	Revoke(ctx context.Context, tokenHash []byte) error
}

type TokenStore interface {
	IssueCode(ctx context.Context, userID int64, purpose repositories.TokenPurpose, tokenHash []byte, expiresAt time.Time) error
	UseCodeAttempt(ctx context.Context, userID int64, purpose repositories.TokenPurpose, maxAttempts int16) (int64, []byte, error)
	Consume(ctx context.Context, tokenID int64) (bool, error)
	CountRecentCodes(ctx context.Context, userID int64, purpose repositories.TokenPurpose, shortSince, longSince time.Time) (int64, int64, error)
	FindEmail(ctx context.Context, userID int64) (email string, verified bool, err error)
	MarkEmailVerified(ctx context.Context, userID int64) error
}

type AttemptStore interface {
	Record(ctx context.Context, email string, succeeded bool, reason string) error
	CountRecentFailures(ctx context.Context, email string, since time.Time) (int64, error)
}

type Hasher interface {
	Hash(password string) (string, error)
	Verify(password, encodedHash string) error
}

type TokenGenerator interface {
	NewSessionToken() (token string, hash []byte, err error)
	NewEmailCode() (code string, hash []byte, err error)
	HashSessionToken(code string) []byte
}

type OAuthRegistry interface {
	Get(name string) (oauth.Provider, error)
}

type Mailer interface {
	Send(ctx context.Context, m mailer.Mail) error
}

type Config struct {
	MinPasswordLen  int
	SessionTTL      time.Duration
	CodeTTL         time.Duration
	CodeMaxAttempts int
}

type LoginResult struct {
	SessionToken    string
	SessionPublicID string
	ExpiresAt       time.Time
	UserPublicID    string
	DisplayName     string
	Email           string
	EmailVerified   bool
}

// Commands coordinates application authentication operations.
type Commands struct {
	users    UserStore
	sessions SessionStore
	tokens   TokenStore
	attempts AttemptStore
	hasher   Hasher
	tokenGen TokenGenerator
	oauth    OAuthRegistry
	mail     Mailer
	cfg      Config
	now      func() time.Time
}

func NewCommands(
	users UserStore,
	sessions SessionStore,
	tokens TokenStore,
	attempts AttemptStore,
	hasher Hasher,
	tokenGen TokenGenerator,
	oauthRegistry OAuthRegistry,
	mail Mailer,
	cfg Config,
) *Commands {
	if cfg.MinPasswordLen < DefaultMinPasswordLen {
		cfg.MinPasswordLen = DefaultMinPasswordLen
	}
	if cfg.SessionTTL <= 0 {
		cfg.SessionTTL = DefaultSessionTTL
	}
	if cfg.CodeTTL <= 0 {
		cfg.CodeTTL = DefaultCodeTTL
	}
	if cfg.CodeMaxAttempts <= 0 {
		cfg.CodeMaxAttempts = DefaultCodeMaxAttempts
	}

	return &Commands{
		users:    users,
		sessions: sessions,
		tokens:   tokens,
		attempts: attempts,
		hasher:   hasher,
		tokenGen: tokenGen,
		oauth:    oauthRegistry,
		mail:     mail,
		cfg:      cfg,
		now:      time.Now,
	}
}

// Register validates input, hashes password, and creates the account.
func (c *Commands) Register(ctx context.Context, email, password, displayName string) (User, error) {
	email = strings.TrimSpace(email)
	displayName = strings.TrimSpace(displayName)

	if _, err := mail.ParseAddress(email); err != nil {
		return User{}, ErrEmailInvalid
	}
	if len(password) < c.cfg.MinPasswordLen {
		return User{}, ErrPasswordTooShort
	}
	if displayName == "" {
		return User{}, ErrDisplayNameInvalid
	}

	hash, err := c.hasher.Hash(password)
	if err != nil {
		return User{}, err
	}

	return c.users.Create(ctx, displayName, email, hash)
}

// Login validates credentials, records attempts, and generates a session.
func (c *Commands) Login(ctx context.Context, email, password string) (LoginResult, error) {
	email = strings.TrimSpace(email)
	now := c.now()

	if c.attempts != nil {
		failures, err := c.attempts.CountRecentFailures(ctx, email, now.Add(-LoginFailureWindow))
		if err != nil {
			return LoginResult{}, err
		}
		if failures >= MaxLoginFailures {
			return LoginResult{}, ErrTooManyAttempts
		}
	}

	creds, err := c.users.FindCredentialsByEmail(ctx, email)
	if errors.Is(err, repositories.ErrNotFound) {
		return LoginResult{}, c.recordFail(ctx, email, "unknown_email")
	}
	if err != nil {
		return LoginResult{}, err
	}

	if !creds.HasPassword {
		return LoginResult{}, c.recordFail(ctx, email, "no_password")
	}
	if creds.Status != "active" {
		return LoginResult{}, c.recordFail(ctx, email, "inactive")
	}
	if err := c.hasher.Verify(password, creds.PasswordHash); err != nil {
		return LoginResult{}, c.recordFail(ctx, email, "bad_password")
	}

	if c.attempts != nil {
		if err := c.attempts.Record(ctx, email, true, ""); err != nil {
			return LoginResult{}, err
		}
	}

	token, hash, err := c.tokenGen.NewSessionToken()
	if err != nil {
		return LoginResult{}, err
	}

	sess, err := c.sessions.Create(ctx, creds.ID, hash, now.Add(c.cfg.SessionTTL))
	if err != nil {
		return LoginResult{}, err
	}

	return LoginResult{
		SessionToken:    token,
		SessionPublicID: sess.PublicID,
		ExpiresAt:       sess.ExpiresAt,
		UserPublicID:    creds.PublicID,
		DisplayName:     creds.DisplayName,
		Email:           creds.Email,
		EmailVerified:   creds.EmailVerified,
	}, nil
}

func (c *Commands) recordFail(ctx context.Context, email, reason string) error {
	if c.attempts != nil {
		_ = c.attempts.Record(ctx, email, false, reason)
	}
	return ErrInvalidCredentials
}

// Logout revokes the session corresponding to the token.
func (c *Commands) Logout(ctx context.Context, token string) error {
	if token == "" {
		return ErrMissingToken
	}
	return c.sessions.Revoke(ctx, c.tokenGen.HashSessionToken(token))
}

// RequestEmailVerification generates and sends a verification code to user email.
func (c *Commands) RequestEmailVerification(ctx context.Context, userID int64, email string) error {
	if c.tokens == nil || c.mail == nil {
		return nil
	}

	code, err := c.issueCode(ctx, userID, repositories.PurposeEmailVerification)
	if err != nil {
		return err
	}

	return c.mail.Send(ctx, mailer.Mail{
		To:      email,
		Subject: "Music Room - code de verification",
		Body: fmt.Sprintf(
			"Ton code de verification : %s\n\nIl expire dans %d minutes.",
			code, int(c.cfg.CodeTTL.Minutes()),
		),
	})
}

// ResendEmailVerification looks up unverified email and resends code.
func (c *Commands) ResendEmailVerification(ctx context.Context, userID int64) error {
	email, verified, err := c.tokens.FindEmail(ctx, userID)
	if err != nil {
		return err
	}
	if verified {
		return ErrAlreadyVerified
	}
	return c.RequestEmailVerification(ctx, userID, email)
}

// VerifyEmail verifies the provided code and marks email as verified.
func (c *Commands) VerifyEmail(ctx context.Context, userID int64, code string) error {
	if err := c.checkCode(ctx, userID, repositories.PurposeEmailVerification, code); err != nil {
		return err
	}

	_, verified, err := c.tokens.FindEmail(ctx, userID)
	if err != nil {
		return err
	}
	if verified {
		return ErrAlreadyVerified
	}

	return c.tokens.MarkEmailVerified(ctx, userID)
}

// RequestPasswordReset issues and emails a password reset token if account exists.
func (c *Commands) RequestPasswordReset(ctx context.Context, email string) error {
	creds, err := c.users.FindCredentialsByEmail(ctx, strings.TrimSpace(email))
	if errors.Is(err, repositories.ErrNotFound) || creds.Status != "active" {
		return nil
	}
	if err != nil {
		return err
	}

	if c.tokens == nil || c.mail == nil {
		return nil
	}

	code, err := c.issueCode(ctx, creds.ID, repositories.PurposePasswordReset)
	if err != nil {
		return err
	}

	return c.mail.Send(ctx, mailer.Mail{
		To:      creds.Email,
		Subject: "Music Room - reinitialisation du mot de passe",
		Body: fmt.Sprintf(
			"Ton code de reinitialisation : %s\n\nIl expire dans %d minutes.\n\nSi tu n'es pas a l'origine de cette demande, ignore ce message.",
			code, int(c.cfg.CodeTTL.Minutes()),
		),
	})
}

// ResetPassword checks reset code and updates account password hash.
func (c *Commands) ResetPassword(ctx context.Context, email, code, newPassword string) error {
	if len(newPassword) < c.cfg.MinPasswordLen {
		return ErrPasswordTooShort
	}

	creds, err := c.users.FindCredentialsByEmail(ctx, strings.TrimSpace(email))
	if errors.Is(err, repositories.ErrNotFound) || creds.Status != "active" {
		return ErrInvalidCode
	}
	if err != nil {
		return err
	}

	if err := c.checkCode(ctx, creds.ID, repositories.PurposePasswordReset, code); err != nil {
		return err
	}

	hash, err := c.hasher.Hash(newPassword)
	if err != nil {
		return err
	}

	return c.users.ResetPassword(ctx, creds.ID, hash)
}

func (c *Commands) issueCode(ctx context.Context, userID int64, purpose repositories.TokenPurpose) (string, error) {
	now := c.now()

	short, long, err := c.tokens.CountRecentCodes(ctx, userID, purpose, now.Add(-CodeShortWindow), now.Add(-CodeLongWindow))
	if err != nil {
		return "", err
	}
	if short >= CodeShortWindowMax || long >= CodeLongWindowMax {
		return "", ErrTooManyRequests
	}

	code, hash, err := c.tokenGen.NewEmailCode()
	if err != nil {
		return "", err
	}
	if err := c.tokens.IssueCode(ctx, userID, purpose, hash, now.Add(c.cfg.CodeTTL)); err != nil {
		return "", err
	}
	return code, nil
}

func (c *Commands) checkCode(ctx context.Context, userID int64, purpose repositories.TokenPurpose, code string) error {
	tokenID, stored, err := c.tokens.UseCodeAttempt(ctx, userID, purpose, int16(c.cfg.CodeMaxAttempts))
	if errors.Is(err, repositories.ErrTokenNotFound) {
		return ErrInvalidCode
	}
	if err != nil {
		return err
	}

	if subtle.ConstantTimeCompare(c.tokenGen.HashSessionToken(code), stored) != 1 {
		return ErrInvalidCode
	}

	_, _ = c.tokens.Consume(ctx, tokenID)
	return nil
}

// OAuthLogin resolves or provisions user from OAuth profile and issues a session.
func (c *Commands) OAuthLogin(ctx context.Context, providerName, code, redirectURI string) (LoginResult, error) {
	if c.oauth == nil {
		return LoginResult{}, ErrUnknownProvider
	}
	provider, err := c.oauth.Get(providerName)
	if err != nil {
		return LoginResult{}, err
	}

	profile, err := provider.Exchange(ctx, code, redirectURI)
	if err != nil {
		return LoginResult{}, err
	}

	creds, err := c.resolveOAuthUser(ctx, provider.Name(), profile)
	if err != nil {
		return LoginResult{}, err
	}

	if creds.Status != "active" {
		return LoginResult{}, repositories.ErrNotFound
	}

	token, hash, err := c.tokenGen.NewSessionToken()
	if err != nil {
		return LoginResult{}, err
	}

	sess, err := c.sessions.Create(ctx, creds.ID, hash, c.now().Add(c.cfg.SessionTTL))
	if err != nil {
		return LoginResult{}, err
	}

	return LoginResult{
		SessionToken:    token,
		SessionPublicID: sess.PublicID,
		ExpiresAt:       sess.ExpiresAt,
		UserPublicID:    creds.PublicID,
		DisplayName:     creds.DisplayName,
		Email:           creds.Email,
		EmailVerified:   creds.EmailVerified,
	}, nil
}

func (c *Commands) resolveOAuthUser(ctx context.Context, providerName string, p oauth.Profile) (Credentials, error) {
	creds, err := c.users.FindByProviderIdentity(ctx, providerName, p.ProviderUserID)
	if err == nil {
		return creds, nil
	}
	if !errors.Is(err, repositories.ErrNotFound) {
		return Credentials{}, err
	}

	creds, err = c.users.FindCredentialsByEmail(ctx, p.Email)
	if err == nil {
		if err := c.users.LinkOAuthIdentity(ctx, creds.ID, providerName, p.ProviderUserID, p.Email); err != nil {
			return Credentials{}, err
		}
		return creds, nil
	}
	if !errors.Is(err, repositories.ErrNotFound) {
		return Credentials{}, err
	}

	displayName := strings.TrimSpace(p.DisplayName)
	if displayName == "" {
		displayName, _, _ = strings.Cut(p.Email, "@")
	}

	created, err := c.users.CreateFromOAuth(ctx, displayName, p.Email, p.EmailVerified)
	if err != nil {
		return Credentials{}, err
	}

	if err := c.users.LinkOAuthIdentity(ctx, created.ID, providerName, p.ProviderUserID, p.Email); err != nil {
		return Credentials{}, err
	}

	return created, nil
}

// OAuthLink connects a 3rd party identity to an existing account.
func (c *Commands) OAuthLink(ctx context.Context, userID int64, providerName, code, redirectURI string) error {
	if c.oauth == nil {
		return ErrUnknownProvider
	}
	provider, err := c.oauth.Get(providerName)
	if err != nil {
		return err
	}

	profile, err := provider.Exchange(ctx, code, redirectURI)
	if err != nil {
		return err
	}

	existing, err := c.users.FindByProviderIdentity(ctx, provider.Name(), profile.ProviderUserID)
	if err == nil {
		if existing.ID == userID {
			return nil
		}
		return repositories.ErrIdentityAlreadyLinked
	}
	if !errors.Is(err, repositories.ErrNotFound) {
		return err
	}

	return c.users.LinkOAuthIdentity(ctx, userID, provider.Name(), profile.ProviderUserID, profile.Email)
}

// OAuthUnlink disconnects a 3rd party identity.
func (c *Commands) OAuthUnlink(ctx context.Context, userID int64, providerName string) error {
	if c.oauth != nil {
		if _, err := c.oauth.Get(providerName); err != nil {
			return err
		}
	}
	return c.users.UnlinkOAuthIdentity(ctx, userID, providerName)
}
