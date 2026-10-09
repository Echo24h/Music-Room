package services

import (
	"context"
	"errors"

	pb "example.com/music-app/gen/go/music_room/v1"
	"example.com/music-app/internal/auth/authn"
	"example.com/music-app/internal/auth/emailverif"
	"example.com/music-app/internal/auth/login"
	"example.com/music-app/internal/auth/logout"
	"example.com/music-app/internal/auth/oauth"
	"example.com/music-app/internal/auth/onetimecode"
	"example.com/music-app/internal/auth/register"
	"example.com/music-app/internal/user"
	"google.golang.org/grpc/codes"
	"google.golang.org/grpc/status"
)

// AuthServer traduit entre le protobuf et le domaine, et transforme les
// erreurs métier en codes gRPC pour les opérations de compte restantes
// (vérification d'email et liaison OAuth). Le cycle de vie de session est
// géré par gooddogs.v1.SyncService / Dobermann.
type AuthServer struct {
	pb.UnimplementedAuthServiceServer
	emailVerif *emailverif.Service
	oauth      *oauth.Service
}

func NewAuthServer(emailVerifSvc *emailverif.Service, oauthSvc *oauth.Service) *AuthServer {
	return &AuthServer{
		emailVerif: emailVerifSvc,
		oauth:      oauthSvc,
	}
}

func toGRPCError(err error) error {
	switch {
	case errors.Is(err, user.ErrEmailTaken),
		errors.Is(err, user.ErrDisplayNameTaken):
		return status.Error(codes.AlreadyExists, err.Error())
	case errors.Is(err, register.ErrEmailInvalid),
		errors.Is(err, register.ErrPasswordTooShort),
		errors.Is(err, register.ErrDisplayNameInvalid):
		return status.Error(codes.InvalidArgument, err.Error())
	case errors.Is(err, login.ErrInvalidCredentials):
		return status.Error(codes.Unauthenticated, err.Error())
	case errors.Is(err, login.ErrTooManyAttempts),
		errors.Is(err, onetimecode.ErrTooManyRequests):
		return status.Error(codes.ResourceExhausted, err.Error())
	case errors.Is(err, logout.ErrMissingToken):
		return status.Error(codes.Unauthenticated, err.Error())
	case errors.Is(err, emailverif.ErrInvalidCode):
		return status.Error(codes.InvalidArgument, err.Error())
	case errors.Is(err, emailverif.ErrAlreadyVerified):
		return status.Error(codes.FailedPrecondition, err.Error())
	case errors.Is(err, oauth.ErrUnknownProvider):
		return status.Error(codes.InvalidArgument, err.Error())
	case errors.Is(err, oauth.ErrNoEmail):
		return status.Error(codes.FailedPrecondition, "provider did not return an email")
	case errors.Is(err, oauth.ErrExchangeFailed),
		errors.Is(err, user.ErrIdentityAlreadyLinked),
		errors.Is(err, user.ErrProviderAlreadyLinked):
		return status.Error(codes.Unauthenticated, "oauth login failed")
	default:
		return status.Error(codes.Internal, "internal error")
	}
}

func (s *AuthServer) RequestEmailVerification(ctx context.Context, req *pb.RequestEmailVerificationRequest) (*pb.RequestEmailVerificationResponse, error) {
	identity, ok := authn.FromContext(ctx)
	if !ok {
		return nil, status.Error(codes.Unauthenticated, "missing session token")
	}
	if err := s.emailVerif.Resend(ctx, identity.UserID); err != nil {
		return nil, toGRPCError(err)
	}
	return &pb.RequestEmailVerificationResponse{}, nil
}

func (s *AuthServer) VerifyEmail(ctx context.Context, req *pb.VerifyEmailRequest) (*pb.VerifyEmailResponse, error) {
	identity, ok := authn.FromContext(ctx)
	if !ok {
		return nil, status.Error(codes.Unauthenticated, "missing session token")
	}
	if err := s.emailVerif.Verify(ctx, identity.UserID, req.GetCode()); err != nil {
		return nil, toGRPCError(err)
	}
	return &pb.VerifyEmailResponse{}, nil
}

func (s *AuthServer) LinkOAuthAccount(ctx context.Context, req *pb.LinkOAuthAccountRequest) (*pb.LinkOAuthAccountResponse, error) {
	identity, ok := authn.FromContext(ctx)
	if !ok {
		return nil, status.Error(codes.Unauthenticated, "missing session token")
	}

	err := s.oauth.Link(ctx, identity.UserID, req.GetProvider(), req.GetCode(), req.GetRedirectUri())
	switch {
	case err == nil:
		return &pb.LinkOAuthAccountResponse{}, nil
	case errors.Is(err, user.ErrIdentityAlreadyLinked),
		errors.Is(err, user.ErrProviderAlreadyLinked):
		return nil, status.Error(codes.AlreadyExists, err.Error())
	case errors.Is(err, oauth.ErrExchangeFailed):
		return nil, status.Error(codes.InvalidArgument, "oauth exchange failed")
	default:
		return nil, toGRPCError(err)
	}
}

func (s *AuthServer) UnlinkOAuthAccount(ctx context.Context, req *pb.UnlinkOAuthAccountRequest) (*pb.UnlinkOAuthAccountResponse, error) {
	identity, ok := authn.FromContext(ctx)
	if !ok {
		return nil, status.Error(codes.Unauthenticated, "missing session token")
	}

	err := s.oauth.Unlink(ctx, identity.UserID, req.GetProvider())
	switch {
	case err == nil:
		return &pb.UnlinkOAuthAccountResponse{}, nil
	case errors.Is(err, user.ErrLastLoginMethod):
		return nil, status.Error(codes.FailedPrecondition, err.Error())
	case errors.Is(err, user.ErrProviderNotLinked):
		return nil, status.Error(codes.NotFound, err.Error())
	default:
		return nil, toGRPCError(err)
	}
}

func (s *AuthServer) HandleRequestEmailVerification(ctx context.Context, req *pb.RequestEmailVerificationRequest) (*pb.RequestEmailVerificationResponse, error) {
	return s.RequestEmailVerification(ctx, req)
}

func (s *AuthServer) HandleVerifyEmail(ctx context.Context, req *pb.VerifyEmailRequest) (*pb.VerifyEmailResponse, error) {
	return s.VerifyEmail(ctx, req)
}

func (s *AuthServer) HandleLinkOAuthAccount(ctx context.Context, req *pb.LinkOAuthAccountRequest) (*pb.LinkOAuthAccountResponse, error) {
	return s.LinkOAuthAccount(ctx, req)
}

func (s *AuthServer) HandleUnlinkOAuthAccount(ctx context.Context, req *pb.UnlinkOAuthAccountRequest) (*pb.UnlinkOAuthAccountResponse, error) {
	return s.UnlinkOAuthAccount(ctx, req)
}
