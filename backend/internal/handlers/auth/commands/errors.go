package commands

import (
	"errors"

	"example.com/music-app/internal/infra/oauth"
)

var (
	ErrEmailInvalid       = errors.New("email invalide")
	ErrPasswordTooShort   = errors.New("mot de passe trop court")
	ErrDisplayNameInvalid = errors.New("display name invalide")
	ErrInvalidCredentials = errors.New("invalid credentials")
	ErrTooManyAttempts    = errors.New("too many login attempts")
	ErrMissingToken       = errors.New("missing session token")
	ErrInvalidCode        = errors.New("invalid code")
	ErrTooManyRequests    = errors.New("too many code requests")
	ErrAlreadyVerified    = errors.New("email already verified")
	ErrUnknownProvider    = oauth.ErrUnknownProvider
	ErrNoEmail            = oauth.ErrNoEmail
	ErrExchangeFailed     = oauth.ErrExchangeFailed
)
