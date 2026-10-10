package commands

import (
	"context"

	db "example.com/music-app/db/sqlc"
	pb "example.com/music-app/gen/go/music_room/v1"
	"example.com/music-app/internal/repositories"
	"example.com/music-app/internal/toolbox"
	"google.golang.org/grpc/codes"
	"google.golang.org/grpc/status"
)

// MembershipHandler coordinates playlist membership and role management.
type MembershipHandler struct {
	tools *toolbox.Toolbox
	repo  *repositories.PlaylistRepository
}

// NewMembershipHandler creates a new MembershipHandler.
func NewMembershipHandler(tools *toolbox.Toolbox, repo *repositories.PlaylistRepository) *MembershipHandler {
	return &MembershipHandler{
		tools: tools,
		repo:  repo,
	}
}

// HandleSetMemberRole updates an existing member's role (editor, admin, viewer).
func (h *MembershipHandler) HandleSetMemberRole(ctx context.Context, req *pb.SetPlaylistMemberRoleRequest) (*pb.SetPlaylistMemberRoleResponse, error) {
	if req.GetPlaylistId() <= 0 || req.GetMemberUserId() <= 0 {
		return nil, status.Error(codes.InvalidArgument, "playlist_id and member_user_id are required")
	}

	role, err := validMemberRole(req.GetRole())
	if err != nil {
		return nil, err
	}

	updated, err := h.repo.SetMemberRole(ctx, req.GetPlaylistId(), req.GetMemberUserId(), db.MemberRole(role))
	if err != nil {
		return nil, status.Errorf(codes.Internal, "failed to update member role: %v", err)
	}

	return &pb.SetPlaylistMemberRoleResponse{
		Member: &pb.PlaylistMemberDTO{
			UserId:      updated.UserID,
			DisplayName: updated.DisplayName,
			Role:        string(updated.Role),
			JoinedAt:    updated.JoinedAt.Time.Unix(),
		},
	}, nil
}

// HandleTransferOwnership transfers playlist ownership to an existing member.
func (h *MembershipHandler) HandleTransferOwnership(ctx context.Context, req *pb.TransferPlaylistOwnershipRequest) (*pb.TransferPlaylistOwnershipResponse, error) {
	if req.GetPlaylistId() <= 0 || req.GetNewOwnerUserId() <= 0 {
		return nil, status.Error(codes.InvalidArgument, "playlist_id and new_owner_user_id are required")
	}
	if req.GetNewOwnerUserId() == req.GetCurrentOwnerUserId() {
		return nil, status.Error(codes.InvalidArgument, "cannot transfer ownership to yourself")
	}

	updated, err := h.repo.TransferOwnership(ctx, req.GetPlaylistId(), req.GetCurrentOwnerUserId(), req.GetNewOwnerUserId())
	if err != nil {
		return nil, status.Errorf(codes.Internal, "failed to transfer playlist ownership: %v", err)
	}

	return &pb.TransferPlaylistOwnershipResponse{
		Playlist: BuildPlaylistDTO(ctx, nil, updated),
	}, nil
}

// HandleInvite invites a user to the playlist.
func (h *MembershipHandler) HandleInvite(ctx context.Context, req *pb.InviteToPlaylistRequest) (*pb.InviteToPlaylistResponse, error) {
	if req.GetPlaylistId() <= 0 || req.GetInviterUserId() <= 0 || req.GetInviteeUserId() <= 0 {
		return nil, status.Error(codes.InvalidArgument, "playlist_id, inviter_user_id, and invitee_user_id are required")
	}

	if err := h.repo.AddMember(ctx, req.GetPlaylistId(), req.GetInviteeUserId()); err != nil {
		return nil, status.Errorf(codes.Internal, "failed to add member: %v", err)
	}

	return &pb.InviteToPlaylistResponse{}, nil
}

func validMemberRole(r string) (string, error) {
	switch r {
	case "editor", "admin", "viewer":
		return r, nil
	default:
		return "", status.Errorf(codes.InvalidArgument, "invalid role %q: must be editor, admin, or viewer", r)
	}
}
