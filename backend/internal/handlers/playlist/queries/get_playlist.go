package queries

import (
	"context"
	"log"
	"time"

	db "example.com/music-app/db/sqlc"
	pb "example.com/music-app/gen/go/music_room/v1"
	"example.com/music-app/internal/authz"
	"example.com/music-app/internal/handlers/playlist/commands"
	"example.com/music-app/internal/toolbox"
	"github.com/jackc/pgx/v5/pgtype"
	"google.golang.org/grpc/codes"
	"google.golang.org/grpc/status"
)

// GetPlaylistHandler handles read operations for individual playlists.
type GetPlaylistHandler struct {
	tools *toolbox.Toolbox
}

// NewGetPlaylistHandler creates a new GetPlaylistHandler.
func NewGetPlaylistHandler(tools *toolbox.Toolbox) *GetPlaylistHandler {
	return &GetPlaylistHandler{tools: tools}
}

// Handle fetches the playlist, its songs, and calculates user edit capabilities.
func (h *GetPlaylistHandler) Handle(ctx context.Context, req *pb.GetPlaylistRequest) (*pb.GetPlaylistResponse, error) {
	playlistID := req.GetPlaylistId()
	queries := db.New(h.tools.Pool)

	if playlistID <= 0 && req.GetPlaylistPublicId() != "" {
		var u pgtype.UUID
		if err := u.Scan(req.GetPlaylistPublicId()); err == nil {
			resolved, err := queries.GetPlaylistIDByPublicID(ctx, u)
			if err == nil {
				playlistID = resolved
			}
		}
	}
	if playlistID <= 0 {
		return nil, status.Error(codes.InvalidArgument, "playlist identifier is required")
	}

	found, err := queries.GetPlaylistByID(ctx, playlistID)
	if err != nil {
		return nil, status.Errorf(codes.NotFound, "playlist not found: %v", err)
	}

	songs, err := queries.GetPlaylistSongsByPlaylistID(ctx, playlistID)
	if err != nil {
		return nil, status.Errorf(codes.Internal, "failed to query playlist songs: %v", err)
	}

	canEdit := h.canEditSongs(ctx, req.GetViewerPublicId(), found.PublicID.String())

	return &pb.GetPlaylistResponse{
		Playlist:           commands.BuildPlaylistDTO(ctx, queries, found),
		Songs:              commands.BuildPlaylistSongsDTO(songs),
		ViewerCanEditSongs: canEdit,
	}, nil
}

func (h *GetPlaylistHandler) canEditSongs(ctx context.Context, viewerPublicID, playlistPublicID string) bool {
	if h.tools.Authz == nil || viewerPublicID == "" || playlistPublicID == "" {
		return false
	}

	publicID, err := authz.NormalizePublicID(playlistPublicID)
	if err != nil {
		return false
	}

	allowed, err := h.tools.Authz.Check(ctx, authz.CheckRequest{
		Subject:    authz.UserRef(viewerPublicID),
		Permission: authz.PermPlaylistEditSongs,
		Object:     authz.Object(authz.TypePlaylist, publicID),
		Context:    map[string]any{"current_time": authz.RequestTime(time.Now())},
	})
	if err != nil {
		log.Printf("playlist: viewer_can_edit_songs check: %v", err)
		return false
	}
	return allowed
}
