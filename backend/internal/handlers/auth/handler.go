package auth

import (
	"context"
	"errors"

	pb "example.com/music-app/gen/go/music_room/v1"
	"example.com/music-app/internal/handlers/auth/commands"
	"example.com/music-app/internal/repositories"
	"example.com/music-app/internal/security"
	"google.golang.org/grpc/codes"
	"google.golang.org/grpc/status"
)

// Server implements pb.AuthServiceServer for email verification and OAuth account linking.
type Server struct {
	pb.UnimplementedAuthServiceServer
	cmds *commands.Commands
}

// NewServer constructs an AuthServiceServer backed directly by authentication commands.
func NewServer(cmds *commands.Commands) *Server {
	return &Server{cmds: cmds}
}

func toGRPCError(err error) error {
	switch {
	case errors.Is(err, repositories.ErrEmailTaken),
		errors.Is(err, repositories.ErrDisplayNameTaken):
		return status.Error(codes.AlreadyExists, err.Error())
	case errors.Is(err, ErrEmailInvalid),
		errors.Is(err, ErrPasswordTooShort),
		errors.Is(err, ErrDisplayNameInvalid):
		return status.Error(codes.InvalidArgument, err.Error())
	case errors.Is(err, ErrInvalidCredentials):
		return status.Error(codes.Unauthenticated, err.Error())
	case errors.Is(err, ErrTooManyAttempts),
		errors.Is(err, ErrTooManyRequests):
		return status.Error(codes.ResourceExhausted, err.Error())
	case errors.Is(err, ErrMissingToken):
		return status.Error(codes.Unauthenticated, err.Error())
	case errors.Is(err, ErrInvalidCode):
		return status.Error(codes.InvalidArgument, err.Error())
	case errors.Is(err, ErrAlreadyVerified):
		return status.Error(codes.FailedPrecondition, err.Error())
	case errors.Is(err, ErrUnknownProvider):
		return status.Error(codes.InvalidArgument, err.Error())
	case errors.Is(err, ErrNoEmail):
		return status.Error(codes.FailedPrecondition, "provider did not return an email")
	case errors.Is(err, ErrExchangeFailed),
		errors.Is(err, repositories.ErrIdentityAlreadyLinked),
		errors.Is(err, repositories.ErrProviderAlreadyLinked):
		return status.Error(codes.Unauthenticated, "oauth login failed")
	default:
		return status.Error(codes.Internal, "internal error")
	}
}

func (s *Server) RequestEmailVerification(ctx context.Context, req *pb.RequestEmailVerificationRequest) (*pb.RequestEmailVerificationResponse, error) {
	identity, ok := security.FromContext(ctx)
	if !ok {
		return nil, status.Error(codes.Unauthenticated, "missing session token")
	}
	if err := s.cmds.ResendEmailVerification(ctx, identity.UserID); err != nil {
		return nil, toGRPCError(err)
	}
	return &pb.RequestEmailVerificationResponse{}, nil
}

func (s *Server) VerifyEmail(ctx context.Context, req *pb.VerifyEmailRequest) (*pb.VerifyEmailResponse, error) {
	identity, ok := security.FromContext(ctx)
	if !ok {
		return nil, status.Error(codes.Unauthenticated, "missing session token")
	}
	if err := s.cmds.VerifyEmail(ctx, identity.UserID, req.GetCode()); err != nil {
		return nil, toGRPCError(err)
	}
	return &pb.VerifyEmailResponse{}, nil
}

func (s *Server) LinkOAuthAccount(ctx context.Context, req *pb.LinkOAuthAccountRequest) (*pb.LinkOAuthAccountResponse, error) {
	identity, ok := security.FromContext(ctx)
	if !ok {
		return nil, status.Error(codes.Unauthenticated, "missing session token")
	}

	err := s.cmds.OAuthLink(ctx, identity.UserID, req.GetProvider(), req.GetCode(), req.GetRedirectUri())
	switch {
	case err == nil:
		return &pb.LinkOAuthAccountResponse{}, nil
	case errors.Is(err, repositories.ErrIdentityAlreadyLinked),
		errors.Is(err, repositories.ErrProviderAlreadyLinked):
		return nil, status.Error(codes.AlreadyExists, err.Error())
	case errors.Is(err, ErrExchangeFailed):
		return nil, status.Error(codes.InvalidArgument, "oauth exchange failed")
	default:
		return nil, toGRPCError(err)
	}
}

func (s *Server) UnlinkOAuthAccount(ctx context.Context, req *pb.UnlinkOAuthAccountRequest) (*pb.UnlinkOAuthAccountResponse, error) {
	identity, ok := security.FromContext(ctx)
	if !ok {
		return nil, status.Error(codes.Unauthenticated, "missing session token")
	}

	err := s.cmds.OAuthUnlink(ctx, identity.UserID, req.GetProvider())
	switch {
	case err == nil:
		return &pb.UnlinkOAuthAccountResponse{}, nil
	case errors.Is(err, repositories.ErrLastLoginMethod):
		return nil, status.Error(codes.FailedPrecondition, err.Error())
	case errors.Is(err, repositories.ErrProviderNotLinked):
		return nil, status.Error(codes.NotFound, err.Error())
	default:
		return nil, toGRPCError(err)
	}
}

func (s *Server) HandleRequestEmailVerification(ctx context.Context, req *pb.RequestEmailVerificationRequest) (*pb.RequestEmailVerificationResponse, error) {
	return s.RequestEmailVerification(ctx, req)
}

func (s *Server) HandleVerifyEmail(ctx context.Context, req *pb.VerifyEmailRequest) (*pb.VerifyEmailResponse, error) {
	return s.VerifyEmail(ctx, req)
}

func (s *Server) HandleLinkOAuthAccount(ctx context.Context, req *pb.LinkOAuthAccountRequest) (*pb.LinkOAuthAccountResponse, error) {
	return s.LinkOAuthAccount(ctx, req)
}

func (s *Server) HandleUnlinkOAuthAccount(ctx context.Context, req *pb.UnlinkOAuthAccountRequest) (*pb.UnlinkOAuthAccountResponse, error) {
	return s.UnlinkOAuthAccount(ctx, req)
}
