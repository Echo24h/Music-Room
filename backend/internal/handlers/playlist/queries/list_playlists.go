package queries

import (
	"context"

	db "example.com/music-app/db/sqlc"
	pb "example.com/music-app/gen/go/music_room/v1"
	"example.com/music-app/internal/authz"
	"example.com/music-app/internal/handlers/playlist/commands"
	"example.com/music-app/internal/toolbox"
	"github.com/jackc/pgx/v5/pgtype"
	"google.golang.org/grpc/codes"
	"google.golang.org/grpc/status"
)

// ListPlaylistsHandler handles querying visible playlists for a given viewer.
type ListPlaylistsHandler struct {
	tools *toolbox.Toolbox
}

// NewListPlaylistsHandler creates a new ListPlaylistsHandler.
func NewListPlaylistsHandler(tools *toolbox.Toolbox) *ListPlaylistsHandler {
	return &ListPlaylistsHandler{tools: tools}
}

// Handle lists playlists where the caller has view permissions in OpenFGA.
func (h *ListPlaylistsHandler) Handle(ctx context.Context, req *pb.ListPlaylistsRequest) (*pb.ListPlaylistsResponse, error) {
	if req.GetViewerId() <= 0 && req.GetViewerPublicId() == "" {
		return nil, status.Error(codes.InvalidArgument, "viewer identifier is required")
	}

	if h.tools.Authz == nil {
		return nil, status.Error(codes.Internal, "authorization client is uninitialized")
	}

	publicIDs, err := h.tools.Authz.ListObjects(
		ctx,
		authz.UserRef(req.GetViewerPublicId()),
		authz.PermPlaylistView,
		authz.TypePlaylist,
	)
	if err != nil {
		return nil, status.Errorf(codes.Internal, "failed to query visible playlist objects: %v", err)
	}

	if len(publicIDs) == 0 {
		return &pb.ListPlaylistsResponse{Playlists: []*pb.PlaylistDTO{}}, nil
	}

	ids := make([]pgtype.UUID, 0, len(publicIDs))
	for _, id := range publicIDs {
		var parsed pgtype.UUID
		if err := parsed.Scan(id); err == nil {
			ids = append(ids, parsed)
		}
	}

	queries := db.New(h.tools.Pool)
	found, err := queries.GetPlaylistsByPublicIDs(ctx, ids)
	if err != nil {
		return nil, status.Errorf(codes.Internal, "failed to query playlists by public ids: %v", err)
	}

	playlists := make([]*pb.PlaylistDTO, len(found))
	for i, p := range found {
		playlists[i] = commands.BuildPlaylistDTO(ctx, queries, p)
	}

	return &pb.ListPlaylistsResponse{Playlists: playlists}, nil
}
