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

// RenamePlaylistHandler manages renaming playlist aggregates.
type RenamePlaylistHandler struct {
	tools *toolbox.Toolbox
}

// NewRenamePlaylistHandler creates a new RenamePlaylistHandler.
func NewRenamePlaylistHandler(tools *toolbox.Toolbox) *RenamePlaylistHandler {
	return &RenamePlaylistHandler{tools: tools}
}

// Handle coordinates validation, database rename, revision bump, and automated event logging.
func (h *RenamePlaylistHandler) Handle(ctx context.Context, req *pb.RenamePlaylistRequest) (*pb.RenamePlaylistResponse, error) {
	if req.GetPlaylistId() <= 0 && req.GetPlaylistPublicId() == "" {
		return nil, status.Error(codes.InvalidArgument, "playlist identifier is required")
	}
	if req.GetName() == "" {
		return nil, status.Error(codes.InvalidArgument, "playlist name is required")
	}

	cmdID := req.GetPlaylistPublicId()
	if cmdID == "" {
		cmdID = "rename"
	}

	meta := toolbox.CommandMeta{
		AggregateType: "Playlist",
		AggregateID:   req.GetPlaylistPublicId(),
		CommandID:     cmdID,
		ClientID:      req.GetClientId(), // CRDT tie-breaker strictly
		LamportClock:  int64(req.GetLamportClock()),
		EventType:     "playlist.renamed",
	}

	var updatedPlaylist db.Playlist

	_, err := h.tools.Pipeline.ExecuteCommand(ctx, meta, func(ctx context.Context, tx pgx.Tx, q *db.Queries, rec toolbox.EventRecorder) error {
		playlistID := req.GetPlaylistId()
		if playlistID <= 0 && req.GetPlaylistPublicId() != "" {
			resolved, err := resolvePlaylistInternalID(ctx, q, req.GetPlaylistPublicId())
			if err != nil {
				return err
			}
			playlistID = resolved
		}

		updated, err := q.RenamePlaylist(ctx, db.RenamePlaylistParams{
			ID:   playlistID,
			Name: req.GetName(),
		})
		if err != nil {
			return status.Errorf(codes.Internal, "failed to rename playlist: %v", err)
		}
		updatedPlaylist = updated

		rec.Emit("playlist.renamed", map[string]any{
			"playlist_public_id": updated.PublicID.String(),
			"name":               updated.Name,
		})

		return nil
	})
	if err != nil {
		return nil, err
	}

	return &pb.RenamePlaylistResponse{
		Playlist: BuildPlaylistDTO(ctx, nil, updatedPlaylist),
	}, nil
}
