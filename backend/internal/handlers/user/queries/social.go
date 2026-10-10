package queries

import (
	"context"

	db "example.com/music-app/db/sqlc"
	pb "example.com/music-app/gen/go/music_room/v1"
	"example.com/music-app/internal/handlers/user/commands"
	"example.com/music-app/internal/toolbox"
	"google.golang.org/grpc/codes"
	"google.golang.org/grpc/status"
)

// SocialQueryHandler handles friend lists, friend details, and block lists.
type SocialQueryHandler struct {
	tools *toolbox.Toolbox
}

// NewSocialQueryHandler creates a new SocialQueryHandler.
func NewSocialQueryHandler(tools *toolbox.Toolbox) *SocialQueryHandler {
	return &SocialQueryHandler{tools: tools}
}

// HandleGetFriends lists all mutual friends of a user.
func (h *SocialQueryHandler) HandleGetFriends(ctx context.Context, req *pb.GetFriendsRequest) (*pb.GetFriendsResponse, error) {
	if req.GetUserId() <= 0 {
		return nil, status.Error(codes.InvalidArgument, "user_id is required")
	}
	rows, err := db.New(h.tools.Pool).ListFriends(ctx, req.GetUserId())
	if err != nil {
		return nil, status.Error(codes.Internal, "could not load friends")
	}
	friends := make([]*pb.FriendDTO, len(rows))
	for i, r := range rows {
		friends[i] = &pb.FriendDTO{
			Id:               r.ID,
			PublicId:         commands.PublicIDText(r.PublicID),
			DisplayName:      r.DisplayName,
			AvatarStorageKey: commands.TextOrEmpty(r.AvatarStorageKey),
			FriendsSinceUnix: r.FriendsSince.Time.Unix(),
		}
	}
	return &pb.GetFriendsResponse{Friends: friends}, nil
}

// HandleGetFriend returns detailed information about a single friend.
func (h *SocialQueryHandler) HandleGetFriend(ctx context.Context, req *pb.GetFriendRequest) (*pb.GetFriendResponse, error) {
	if req.GetId() <= 0 || req.GetViewerId() <= 0 {
		return nil, status.Error(codes.InvalidArgument, "id and viewer_id are required")
	}
	row, err := db.New(h.tools.Pool).GetFriend(ctx, db.GetFriendParams{ViewerID: req.GetViewerId(), FriendID: req.GetId()})
	if err != nil {
		return nil, commands.DatabaseError(err, "friend not found")
	}
	return &pb.GetFriendResponse{Friend: &pb.FriendDTO{
		Id:               row.ID,
		PublicId:         commands.PublicIDText(row.PublicID),
		DisplayName:      row.DisplayName,
		AvatarStorageKey: commands.TextOrEmpty(row.AvatarStorageKey),
		FriendsSinceUnix: row.FriendsSince.Time.Unix(),
	}}, nil
}

// HandleListFriendRequests lists inbound and outbound pending friend requests.
func (h *SocialQueryHandler) HandleListFriendRequests(ctx context.Context, req *pb.ListFriendRequestsRequest) (*pb.ListFriendRequestsResponse, error) {
	if req.GetUserId() <= 0 {
		return nil, status.Error(codes.InvalidArgument, "user_id is required")
	}
	direction := req.GetDirection()
	if direction == "" {
		direction = "incoming"
	}

	queries := db.New(h.tools.Pool)
	var requests []*pb.FriendRequestDTO
	switch direction {
	case "incoming":
		rows, err := queries.ListIncomingFriendRequests(ctx, req.GetUserId())
		if err != nil {
			return nil, status.Error(codes.Internal, "could not list friend requests")
		}
		requests = make([]*pb.FriendRequestDTO, len(rows))
		for i, r := range rows {
			requests[i] = commands.FriendRequestDTO(r.ID, r.RequesterID, r.AddresseeID, string(r.Status), r.Message, r.CreatedAt)
			requests[i].OtherUser = commands.UserSummaryDTO(r.OtherPublicID, r.OtherDisplayName, r.OtherAvatarStorageKey)
		}
	case "outgoing":
		rows, err := queries.ListOutgoingFriendRequests(ctx, req.GetUserId())
		if err != nil {
			return nil, status.Error(codes.Internal, "could not list friend requests")
		}
		requests = make([]*pb.FriendRequestDTO, len(rows))
		for i, r := range rows {
			requests[i] = commands.FriendRequestDTO(r.ID, r.RequesterID, r.AddresseeID, string(r.Status), r.Message, r.CreatedAt)
			requests[i].OtherUser = commands.UserSummaryDTO(r.OtherPublicID, r.OtherDisplayName, r.OtherAvatarStorageKey)
		}
	default:
		return nil, status.Error(codes.InvalidArgument, "direction must be incoming or outgoing")
	}
	return &pb.ListFriendRequestsResponse{Requests: requests}, nil
}

// HandleListBlockedUsers lists accounts blocked by the user.
func (h *SocialQueryHandler) HandleListBlockedUsers(ctx context.Context, req *pb.ListBlockedUsersRequest) (*pb.ListBlockedUsersResponse, error) {
	if req.GetBlockerId() <= 0 {
		return nil, status.Error(codes.InvalidArgument, "blocker_id is required")
	}
	rows, err := db.New(h.tools.Pool).ListBlockedUsers(ctx, req.GetBlockerId())
	if err != nil {
		return nil, status.Error(codes.Internal, "could not list blocked users")
	}
	blocked := make([]*pb.BlockedUserDTO, len(rows))
	for i, r := range rows {
		blocked[i] = &pb.BlockedUserDTO{
			Id:            r.ID,
			PublicId:      commands.PublicIDText(r.PublicID),
			DisplayName:   r.DisplayName,
			BlockedAtUnix: r.BlockedAt.Time.Unix(),
		}
	}
	return &pb.ListBlockedUsersResponse{BlockedUsers: blocked}, nil
}
