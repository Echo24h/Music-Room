package commands

import (
	"context"

	db "example.com/music-app/db/sqlc"
	pb "example.com/music-app/gen/go/music_room/v1"
	"example.com/music-app/internal/toolbox"
	"github.com/jackc/pgx/v5"
	"google.golang.org/grpc/codes"
	"google.golang.org/grpc/status"
)

// DeletePlaylistHandler manages soft-deletion of playlist aggregates.
type DeletePlaylistHandler struct {
	tools *toolbox.Toolbox
}

// NewDeletePlaylistHandler creates a new DeletePlaylistHandler.
func NewDeletePlaylistHandler(tools *toolbox.Toolbox) *DeletePlaylistHandler {
	return &DeletePlaylistHandler{tools: tools}
}

// Handle coordinates validation, soft-delete database update, and automated event logging.
func (h *DeletePlaylistHandler) Handle(ctx context.Context, req *pb.DeletePlaylistRequest) (*pb.DeletePlaylistResponse, error) {
	if req.GetPlaylistId() <= 0 && req.GetPlaylistPublicId() == "" {
		return nil, status.Error(codes.InvalidArgument, "playlist identifier is required")
	}

	cmdID := req.GetPlaylistPublicId()
	if cmdID == "" {
		cmdID = "delete"
	}

	meta := toolbox.CommandMeta{
		AggregateType: "Playlist",
		AggregateID:   req.GetPlaylistPublicId(),
		CommandID:     cmdID,
		ClientID:      "", // Server/owner soft delete
		LamportClock:  0,
		EventType:     "playlist.deleted",
	}

	var deletedPlaylist db.Playlist

	_, err := h.tools.Pipeline.ExecuteCommand(ctx, meta, func(ctx context.Context, tx pgx.Tx, q *db.Queries, rec toolbox.EventRecorder) error {
		playlistID := req.GetPlaylistId()
		if playlistID <= 0 && req.GetPlaylistPublicId() != "" {
			resolved, err := resolvePlaylistInternalID(ctx, q, req.GetPlaylistPublicId())
			if err != nil {
				return err
			}
			playlistID = resolved
		}

		deleted, err := q.DeletePlaylist(ctx, playlistID)
		if err != nil {
			return status.Errorf(codes.Internal, "failed to delete playlist: %v", err)
		}
		deletedPlaylist = deleted

		rec.Emit("playlist.deleted", map[string]any{
			"playlist_public_id": deleted.PublicID.String(),
			"playlist_id":        deleted.ID,
		})

		return nil
	})
	if err != nil {
		return nil, err
	}

	return &pb.DeletePlaylistResponse{
		Playlist: BuildPlaylistDTO(ctx, nil, deletedPlaylist),
	}, nil
}
