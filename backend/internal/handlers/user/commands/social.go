package commands

import (
	"context"
	"errors"

	db "example.com/music-app/db/sqlc"
	pb "example.com/music-app/gen/go/music_room/v1"
	"example.com/music-app/internal/repositories"
	"example.com/music-app/internal/toolbox"
	"github.com/jackc/pgx/v5"
	"google.golang.org/grpc/codes"
	"google.golang.org/grpc/status"
)

// SocialCommandHandler handles friend requests, friendships, and account blocks.
type SocialCommandHandler struct {
	tools *toolbox.Toolbox
	repo  *repositories.UserRepository
}

// NewSocialCommandHandler creates a new SocialCommandHandler.
func NewSocialCommandHandler(tools *toolbox.Toolbox, repo *repositories.UserRepository) *SocialCommandHandler {
	return &SocialCommandHandler{tools: tools, repo: repo}
}

// HandleSendFriendRequest sends a friend request to another user.
func (h *SocialCommandHandler) HandleSendFriendRequest(ctx context.Context, req *pb.SendFriendRequestRequest) (*pb.SendFriendRequestResponse, error) {
	if req.GetRequesterId() <= 0 || req.GetAddresseeId() <= 0 {
		return nil, status.Error(codes.InvalidArgument, "requester_id and addressee_id are required")
	}
	if req.GetRequesterId() == req.GetAddresseeId() {
		return nil, status.Error(codes.InvalidArgument, "cannot send a friend request to yourself")
	}
	queries := db.New(h.tools.Pool)

	alreadyFriends, err := queries.AreFriends(ctx, db.AreFriendsParams{UserID: req.GetRequesterId(), OtherUserID: req.GetAddresseeId()})
	if err != nil {
		return nil, status.Error(codes.Internal, "could not check friendship")
	}
	if alreadyFriends {
		return nil, status.Error(codes.AlreadyExists, "already friends")
	}

	created, err := queries.CreateFriendRequest(ctx, db.CreateFriendRequestParams{
		RequesterID: req.GetRequesterId(),
		AddresseeID: req.GetAddresseeId(),
		Message:     OptionalText(req.GetMessage()),
	})
	if err != nil {
		return nil, TranslateFriendRequestError(err)
	}
	return &pb.SendFriendRequestResponse{
		Request: FriendRequestDTO(created.ID, created.RequesterID, created.AddresseeID, string(created.Status), created.Message, created.CreatedAt),
	}, nil
}

// HandleAcceptFriendRequest accepts a pending friend request.
func (h *SocialCommandHandler) HandleAcceptFriendRequest(ctx context.Context, req *pb.AcceptFriendRequestRequest) (*pb.AcceptFriendRequestResponse, error) {
	if req.GetRequestId() <= 0 || req.GetAddresseeId() <= 0 {
		return nil, status.Error(codes.InvalidArgument, "request_id and addressee_id are required")
	}
	accepted, err := h.repo.AcceptFriendRequest(ctx, req.GetRequestId(), req.GetAddresseeId())
	if err != nil {
		if errors.Is(err, pgx.ErrNoRows) {
			return nil, DatabaseError(err, "request not found, not yours, or already answered")
		}
		return nil, TranslateFriendRequestError(err)
	}

	friend, err := db.New(h.tools.Pool).GetFriend(ctx, db.GetFriendParams{ViewerID: accepted.AddresseeID, FriendID: accepted.RequesterID})
	if err != nil {
		return nil, status.Error(codes.Internal, "friendship created but could not reload it")
	}
	return &pb.AcceptFriendRequestResponse{Friend: &pb.FriendDTO{
		Id:               friend.ID,
		PublicId:         PublicIDText(friend.PublicID),
		DisplayName:      friend.DisplayName,
		AvatarStorageKey: TextOrEmpty(friend.AvatarStorageKey),
		FriendsSinceUnix: friend.FriendsSince.Time.Unix(),
	}}, nil
}

// HandleDeclineFriendRequest declines a pending friend request.
func (h *SocialCommandHandler) HandleDeclineFriendRequest(ctx context.Context, req *pb.DeclineFriendRequestRequest) (*pb.DeclineFriendRequestResponse, error) {
	if req.GetRequestId() <= 0 || req.GetAddresseeId() <= 0 {
		return nil, status.Error(codes.InvalidArgument, "request_id and addressee_id are required")
	}
	_, err := db.New(h.tools.Pool).DeclineFriendRequest(ctx, db.DeclineFriendRequestParams{ID: req.GetRequestId(), AddresseeID: req.GetAddresseeId()})
	if err != nil {
		return nil, DatabaseError(err, "request not found, not yours, or already answered")
	}
	return &pb.DeclineFriendRequestResponse{}, nil
}

// HandleBlockUser blocks another user account.
func (h *SocialCommandHandler) HandleBlockUser(ctx context.Context, req *pb.BlockUserRequest) (*pb.BlockUserResponse, error) {
	if req.GetBlockerId() <= 0 || req.GetBlockedId() <= 0 {
		return nil, status.Error(codes.InvalidArgument, "blocker_id and blocked_id are required")
	}
	if req.GetBlockerId() == req.GetBlockedId() {
		return nil, status.Error(codes.InvalidArgument, "cannot block yourself")
	}

	if err := h.repo.Block(ctx, req.GetBlockerId(), req.GetBlockedId()); err != nil {
		return nil, status.Error(codes.Internal, "could not block user")
	}
	return &pb.BlockUserResponse{}, nil
}

// HandleUnblockUser removes a block against an account.
func (h *SocialCommandHandler) HandleUnblockUser(ctx context.Context, req *pb.UnblockUserRequest) (*pb.UnblockUserResponse, error) {
	if req.GetBlockerId() <= 0 || req.GetBlockedId() <= 0 {
		return nil, status.Error(codes.InvalidArgument, "blocker_id and blocked_id are required")
	}
	if err := h.repo.Unblock(ctx, req.GetBlockerId(), req.GetBlockedId()); err != nil {
		return nil, status.Error(codes.Internal, "could not unblock user")
	}
	return &pb.UnblockUserResponse{}, nil
}

// HandleRemoveFriend un-friends an existing friend.
func (h *SocialCommandHandler) HandleRemoveFriend(ctx context.Context, req *pb.RemoveFriendRequest) (*pb.RemoveFriendResponse, error) {
	if req.GetUserId() <= 0 || req.GetFriendId() <= 0 {
		return nil, status.Error(codes.InvalidArgument, "user_id and friend_id are required")
	}
	if req.GetUserId() == req.GetFriendId() {
		return nil, status.Error(codes.InvalidArgument, "cannot unfriend yourself")
	}
	if err := h.repo.Unfriend(ctx, req.GetUserId(), req.GetFriendId()); err != nil {
		return nil, status.Error(codes.Internal, "could not remove friend")
	}
	return &pb.RemoveFriendResponse{}, nil
}
