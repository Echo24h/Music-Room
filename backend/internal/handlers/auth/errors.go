package auth

import (
	"example.com/music-app/internal/handlers/auth/commands"
)

var (
	ErrEmailInvalid       = commands.ErrEmailInvalid
	ErrPasswordTooShort   = commands.ErrPasswordTooShort
	ErrDisplayNameInvalid = commands.ErrDisplayNameInvalid
	ErrInvalidCredentials = commands.ErrInvalidCredentials
	ErrTooManyAttempts    = commands.ErrTooManyAttempts
	ErrMissingToken       = commands.ErrMissingToken
	ErrInvalidCode        = commands.ErrInvalidCode
	ErrTooManyRequests    = commands.ErrTooManyRequests
	ErrAlreadyVerified    = commands.ErrAlreadyVerified
	ErrUnknownProvider    = commands.ErrUnknownProvider
	ErrNoEmail            = commands.ErrNoEmail
	ErrExchangeFailed     = commands.ErrExchangeFailed
)
