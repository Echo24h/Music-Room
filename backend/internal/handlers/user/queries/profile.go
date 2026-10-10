package queries

import (
	"context"
	"strings"

	db "example.com/music-app/db/sqlc"
	pb "example.com/music-app/gen/go/music_room/v1"
	"example.com/music-app/internal/handlers/user/commands"
	"example.com/music-app/internal/toolbox"
	"google.golang.org/grpc/codes"
	"google.golang.org/grpc/status"
)

const (
	searchDefaultLimit = 20
	searchMaxLimit     = 50
)

const (
	relationshipSelf            = "self"
	relationshipNone            = "none"
	relationshipFriends         = "friends"
	relationshipRequestSent     = "request_sent"
	relationshipRequestReceived = "request_received"
)

// ProfileQueryHandler handles profile queries, search, and relationship status.
type ProfileQueryHandler struct {
	tools *toolbox.Toolbox
}

// NewProfileQueryHandler creates a new ProfileQueryHandler.
func NewProfileQueryHandler(tools *toolbox.Toolbox) *ProfileQueryHandler {
	return &ProfileQueryHandler{tools: tools}
}

// HandleGetUser retrieves the profile information of a user.
func (h *ProfileQueryHandler) HandleGetUser(ctx context.Context, req *pb.GetUserRequest) (*pb.GetUserResponse, error) {
	if req.GetId() <= 0 {
		return nil, status.Error(codes.InvalidArgument, "id is required")
	}
	queries := db.New(h.tools.Pool)

	target, err := queries.GetUserByID(ctx, req.GetId())
	if err != nil {
		return nil, commands.DatabaseError(err, "user not found")
	}

	rel, err := commands.RelationFor(ctx, queries, req.GetViewerId(), req.GetId())
	if err != nil {
		return nil, err
	}

	dto, err := commands.BuildUserDTO(ctx, queries, target, rel)
	if err != nil {
		return nil, err
	}
	return &pb.GetUserResponse{User: dto}, nil
}

// HandleGetUserRelationship returns the mutual relationship state between two users.
func (h *ProfileQueryHandler) HandleGetUserRelationship(ctx context.Context, req *pb.GetUserRelationshipRequest) (*pb.GetUserRelationshipResponse, error) {
	if req.GetViewerId() <= 0 || req.GetTargetId() <= 0 {
		return nil, status.Error(codes.InvalidArgument, "viewer_id and target_id are required")
	}
	if req.GetViewerId() == req.GetTargetId() {
		return &pb.GetUserRelationshipResponse{Status: relationshipSelf}, nil
	}
	queries := db.New(h.tools.Pool)

	row, err := queries.GetRelationship(ctx, db.GetRelationshipParams{
		ViewerID: req.GetViewerId(), TargetID: req.GetTargetId(),
	})
	if err != nil {
		return nil, status.Error(codes.Internal, "could not load relationship")
	}

	resp := &pb.GetUserRelationshipResponse{Status: relationshipNone, Blocked: row.BlockedByViewer}
	switch {
	case row.Friends:
		resp.Status = relationshipFriends
	case row.OutgoingRequestID != 0:
		resp.Status = relationshipRequestSent
	case row.IncomingRequestID != 0:
		resp.Status = relationshipRequestReceived
		resp.IncomingRequestId = row.IncomingRequestID
	}

	if row.BlockedByViewer {
		target, err := queries.GetUserByID(ctx, req.GetTargetId())
		if err != nil {
			return nil, commands.DatabaseError(err, "user not found")
		}
		resp.DisplayName = target.DisplayName
	}
	return resp, nil
}

// HandleSearchUsers performs user search by query string.
func (h *ProfileQueryHandler) HandleSearchUsers(ctx context.Context, req *pb.SearchUsersRequest) (*pb.SearchUsersResponse, error) {
	if req.GetViewerId() <= 0 {
		return nil, status.Error(codes.InvalidArgument, "viewer_id is required")
	}
	query := strings.TrimSpace(req.GetQuery())
	if query == "" {
		return &pb.SearchUsersResponse{}, nil
	}
	limit := req.GetLimit()
	switch {
	case limit <= 0:
		limit = searchDefaultLimit
	case limit > searchMaxLimit:
		limit = searchMaxLimit
	}
	rows, err := db.New(h.tools.Pool).SearchUsers(ctx, db.SearchUsersParams{
		ViewerID: req.GetViewerId(), Pattern: commands.LikePattern(query), MaxResults: limit,
	})
	if err != nil {
		return nil, status.Error(codes.Internal, "could not search users")
	}
	users := make([]*pb.UserSummaryDTO, len(rows))
	for i, r := range rows {
		users[i] = commands.UserSummaryDTO(r.PublicID, r.DisplayName, r.AvatarStorageKey)
	}
	return &pb.SearchUsersResponse{Users: users}, nil
}
