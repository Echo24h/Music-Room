// package emailverif : verification de l'adresse email (sujet V.1).
// pas de grpc, pas de sql.
package emailverif

import (
	"context"
	"errors"
	"fmt"
	"time"

	"example.com/music-app/internal/mailer"
	"example.com/music-app/internal/token"
)

var (
	ErrInvalidCode     = errors.New("invalid code")
	ErrAlreadyVerified = errors.New("email already verified")
)

// DefaultCodeTTL : court, parce que 6 chiffres se brutent. la duree est la
// premiere defense, la limite d'essais viendra avec le throttling.
const DefaultCodeTTL = 15 * time.Minute

type CodeGenerator interface {
	NewEmailCode() (code string, hash []byte, err error)
	HashSessionToken(code string) []byte
}

type TokenStore interface {
	Issue(ctx context.Context, userID int64, tokenHash []byte, expiresAt time.Time) error
	FindByHash(ctx context.Context, tokenHash []byte) (token.Details, error)
	Consume(ctx context.Context, tokenID int64) (bool, error)
	MarkEmailVerified(ctx context.Context, userID int64) error
	FindEmail(ctx context.Context, userID int64) (email string, verified bool, err error)
}

type Service struct {
	tokens TokenStore
	codes  CodeGenerator
	mail   mailer.Mailer
	ttl    time.Duration
	now    func() time.Time
}

func NewService(tokens TokenStore, codes CodeGenerator, mail mailer.Mailer, ttl time.Duration) *Service {
	if ttl <= 0 {
		ttl = DefaultCodeTTL
	}
	return &Service{
		tokens: tokens,
		codes:  codes,
		mail:   mail,
		ttl:    ttl,
		now:    time.Now,
	}
}

// RequestCode emet un code et l'envoie par mail.
// les tokens precedents non consommes sont invalides (data-model 5).
func (s *Service) RequestCode(ctx context.Context, userID int64, email string) error {
	code, hash, err := s.codes.NewEmailCode()
	if err != nil {
		return err
	}

	if err := s.tokens.Issue(ctx, userID, hash, s.now().Add(s.ttl)); err != nil {
		return err
	}

	return s.mail.Send(ctx, mailer.Mail{
		To:      email,
		Subject: "Music Room - code de verification",
		Body: fmt.Sprintf(
			"Ton code de verification : %s\n\nIl expire dans %d minutes.",
			code, int(s.ttl.Minutes()),
		),
	})
}

// Resend emet un nouveau code pour l'utilisateur de la session. l'adresse vient
// de la base, jamais de la requete : le client ne peut pas faire ecrire a un
// tiers. un compte deja verifie est refuse plutot que de recevoir un code
// inutilisable.
func (s *Service) Resend(ctx context.Context, userID int64) error {
	email, verified, err := s.tokens.FindEmail(ctx, userID)
	if err != nil {
		return err
	}
	if verified {
		return ErrAlreadyVerified
	}
	return s.RequestCode(ctx, userID, email)
}

// Verify consomme le code de l'utilisateur de la session et marque son email
// verifie.
// code inconnu, deja consomme, expire et emis pour un autre compte renvoient
// la meme erreur : sinon l'api dit quels codes existent.
//
// Le code est lie a la session : sans ca, 6 chiffres essayes sans etre
// connecte finissent par valider le compte de quelqu'un, n'importe qui.
func (s *Service) Verify(ctx context.Context, userID int64, code string) error {
	details, err := s.tokens.FindByHash(ctx, s.codes.HashSessionToken(code))
	if err != nil {
		if errors.Is(err, token.ErrNotFound) {
			return ErrInvalidCode
		}
		return err
	}

	if details.UserID != userID {
		return ErrInvalidCode
	}

	if details.IsConsumed {
		return ErrInvalidCode
	}

	if !details.ExpiresAt.After(s.now()) {
		return ErrInvalidCode
	}

	if details.IsEmailVerified {
		return ErrAlreadyVerified
	}

	// la condition est dans le WHERE : deux appels simultanes avec le meme
	// code ne peuvent pas reussir tous les deux.
	consumed, err := s.tokens.Consume(ctx, details.ID)
	if err != nil {
		return err
	}
	if !consumed {
		return ErrInvalidCode
	}

	return s.tokens.MarkEmailVerified(ctx, details.UserID)
}
