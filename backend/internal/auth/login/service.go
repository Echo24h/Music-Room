package login

import (
	"context"
	"errors"
	"strings"
	"time"

	"example.com/music-app/internal/session"
	"example.com/music-app/internal/user"
)

// une seule erreur exposee.
// email inconnu, mauvais mot de passe et compte sans mot de passe
// renvoient la meme chose : sinon l'api dit qui a un compte.
var ErrInvalidCredentials = errors.New("invalid credentials")

const DefaultSessionTTL = 30 * 24 * time.Hour

// Verifier : part de security utilisee ici.
type Verifier interface {
	Verify(password, encodedHash string) error
}

// TokenGenerator : renvoie le token clair et son empreinte.
type TokenGenerator interface {
	NewSessionToken() (token string, hash []byte, err error)
}

type CredentialsFinder interface {
	FindCredentialsByEmail(ctx context.Context, email string) (user.Credentials, error)
}

type SessionCreator interface {
	Create(ctx context.Context, userID int64, tokenHash []byte, expiresAt time.Time) (session.Session, error)
}

// Result : ce que le handler renvoie au client.
// SessionToken est en clair, une seule fois.
type Result struct {
	SessionToken string
	ExpiresAt    time.Time
	UserPublicID string
	DisplayName  string
	Email        string
	// EmailVerified : le client s'en sert pour exiger la verification avant
	// le reste de l'app. le serveur ne bloque pas un compte non verifie.
	EmailVerified bool
}

type Service struct {
	users    CredentialsFinder
	sessions SessionCreator
	verifier Verifier
	tokens   TokenGenerator
	ttl      time.Duration
}

func NewService(users CredentialsFinder, sessions SessionCreator, verifier Verifier, tokens TokenGenerator, ttl time.Duration) *Service {
	if ttl <= 0 {
		ttl = DefaultSessionTTL
	}
	return &Service{
		users:    users,
		sessions: sessions,
		verifier: verifier,
		tokens:   tokens,
		ttl:      ttl,
	}
}

func (s *Service) Login(ctx context.Context, email, password string) (Result, error) {
	email = strings.TrimSpace(email)

	creds, err := s.users.FindCredentialsByEmail(ctx, email)
	if err != nil {
		if errors.Is(err, user.ErrNotFound) {
			return Result{}, ErrInvalidCredentials
		}
		return Result{}, err
	}

	// compte cree via google : pas de mot de passe a verifier.
	if !creds.HasPassword {
		return Result{}, ErrInvalidCredentials
	}

	// compte suspendu : refus, meme avec le bon mot de passe.
	if creds.Status != "active" {
		return Result{}, ErrInvalidCredentials
	}

	if err := s.verifier.Verify(password, creds.PasswordHash); err != nil {
		return Result{}, ErrInvalidCredentials
	}

	token, hash, err := s.tokens.NewSessionToken()
	if err != nil {
		return Result{}, err
	}

	sess, err := s.sessions.Create(ctx, creds.ID, hash, time.Now().Add(s.ttl))
	if err != nil {
		return Result{}, err
	}

	return Result{
		SessionToken:  token,
		ExpiresAt:     sess.ExpiresAt,
		UserPublicID:  creds.PublicID,
		DisplayName:   creds.DisplayName,
		Email:         creds.Email,
		EmailVerified: creds.EmailVerified,
	}, nil
}
