package services

import (
	"context"
	"errors"

	pb "example.com/music-app/gen/go/music_room/v1"
	"example.com/music-app/internal/auth/register"
	"google.golang.org/grpc/codes"
	"google.golang.org/grpc/status"
)

// AuthServer traduit entre le protobuf et le domaine, et transforme les
// erreurs métier en codes gRPC. Aucune règle métier, aucun SQL.
type AuthServer struct {
	pb.UnimplementedAuthServiceServer
	register *register.Service
}

func NewAuthServer(registerSvc *register.Service) *AuthServer {
	return &AuthServer{register: registerSvc}
}

func (s *AuthServer) Register(ctx context.Context, req *pb.RegisterRequest) (*pb.RegisterResponse, error) {
	created, err := s.register.Register(ctx, req.GetEmail(), req.GetPassword(), req.GetDisplayName())
	if err != nil {
		return nil, toGRPCError(err)
	}

	return &pb.RegisterResponse{
		UserPublicId: created.PublicID,
		DisplayName:  created.DisplayName,
		Email:        created.Email,
	}, nil
}

// toGRPCError est la frontière : les erreurs du domaine deviennent des codes
// que le client comprend. Une erreur inconnue reste volontairement opaque.
func toGRPCError(err error) error {
	switch {
	case errors.Is(err, register.ErrEmailInvalid),
		errors.Is(err, register.ErrPasswordTooShort),
		errors.Is(err, register.ErrDisplayNameInvalid):
		return status.Error(codes.InvalidArgument, err.Error())
	default:
		return status.Error(codes.Internal, "registration failed")
	}
}
