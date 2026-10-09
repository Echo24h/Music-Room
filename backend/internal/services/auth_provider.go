package services

import (
	"context"
	"log"

	"example.com/music-app/internal/auth/emailverif"
	"example.com/music-app/internal/auth/login"
	"example.com/music-app/internal/auth/logout"
	"example.com/music-app/internal/auth/oauth"
	"example.com/music-app/internal/auth/passwordreset"
	"example.com/music-app/internal/auth/register"
	dobermann "github.com/TomWeimer/Dobermann"
	gooddogsv1 "github.com/TomWeimer/GoodDogs/gen/go/gooddogs/v1"
)

var _ dobermann.AuthProvider = (*DobermannAuthProvider)(nil)

// DobermannAuthProvider bridges backend domain services to Dobermann SyncService authentication.
type DobermannAuthProvider struct {
	register      *register.Service
	login         *login.Service
	logout        *logout.Service
	emailVerif    *emailverif.Service
	oauth         *oauth.Service
	passwordReset *passwordreset.Service
}

func NewDobermannAuthProvider(
	registerSvc *register.Service,
	loginSvc *login.Service,
	logoutSvc *logout.Service,
	emailVerifSvc *emailverif.Service,
	oauthSvc *oauth.Service,
	passwordResetSvc *passwordreset.Service,
) *DobermannAuthProvider {
	return &DobermannAuthProvider{
		register:      registerSvc,
		login:         loginSvc,
		logout:        logoutSvc,
		emailVerif:    emailVerifSvc,
		oauth:         oauthSvc,
		passwordReset: passwordResetSvc,
	}
}

func (p *DobermannAuthProvider) Register(ctx context.Context, req *gooddogsv1.RegisterRequest) (*gooddogsv1.RegisterResponse, error) {
	created, err := p.register.Register(ctx, req.GetEmail(), req.GetPassword(), req.GetDisplayName())
	if err != nil {
		return nil, toGRPCError(err)
	}

	if p.emailVerif != nil {
		if err := p.emailVerif.RequestCode(ctx, created.ID, created.Email); err != nil {
			log.Printf("auth: register: verification code for user %d: %v", created.ID, err)
		}
	}

	return &gooddogsv1.RegisterResponse{
		UserId:      created.PublicID,
		DisplayName: created.DisplayName,
		Email:       created.Email,
	}, nil
}

func (p *DobermannAuthProvider) Login(ctx context.Context, req *gooddogsv1.LoginRequest) (*gooddogsv1.LoginResponse, error) {
	res, err := p.login.Login(ctx, req.GetEmail(), req.GetPassword())
	if err != nil {
		return nil, toGRPCError(err)
	}

	return &gooddogsv1.LoginResponse{
		SessionToken:  res.SessionToken,
		ExpiresAt:     res.ExpiresAt.Unix(),
		UserId:        res.UserPublicID,
		ClientId:      res.SessionPublicID,
		DisplayName:   res.DisplayName,
		Email:         res.Email,
		EmailVerified: res.EmailVerified,
	}, nil
}

func (p *DobermannAuthProvider) Logout(ctx context.Context, req *gooddogsv1.LogoutRequest) (*gooddogsv1.LogoutResponse, error) {
	token, err := bearerToken(ctx)
	if err == nil && token != "" {
		if err := p.logout.Logout(ctx, token); err != nil {
			return nil, toGRPCError(err)
		}
	}
	return &gooddogsv1.LogoutResponse{}, nil
}

func (p *DobermannAuthProvider) OAuthLogin(ctx context.Context, req *gooddogsv1.OAuthLoginRequest) (*gooddogsv1.OAuthLoginResponse, error) {
	res, err := p.oauth.Login(ctx, req.GetProvider(), req.GetCode(), req.GetRedirectUri())
	if err != nil {
		return nil, toGRPCError(err)
	}

	return &gooddogsv1.OAuthLoginResponse{
		SessionToken:  res.SessionToken,
		ExpiresAt:     res.ExpiresAt.Unix(),
		UserId:        res.UserPublicID,
		ClientId:      res.SessionPublicID,
		DisplayName:   res.DisplayName,
		Email:         res.Email,
		EmailVerified: res.EmailVerified,
	}, nil
}

func (p *DobermannAuthProvider) RequestPasswordReset(ctx context.Context, req *gooddogsv1.RequestPasswordResetRequest) (*gooddogsv1.RequestPasswordResetResponse, error) {
	if err := p.passwordReset.RequestReset(ctx, req.GetEmail()); err != nil {
		log.Printf("auth: password reset request: %v", err)
	}
	return &gooddogsv1.RequestPasswordResetResponse{}, nil
}

func (p *DobermannAuthProvider) ResetPassword(ctx context.Context, req *gooddogsv1.ResetPasswordRequest) (*gooddogsv1.ResetPasswordResponse, error) {
	if err := p.passwordReset.Reset(ctx, req.GetEmail(), req.GetCode(), req.GetNewPassword()); err != nil {
		return nil, toGRPCError(err)
	}
	return &gooddogsv1.ResetPasswordResponse{}, nil
}
