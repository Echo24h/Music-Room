package commands

import (
	"context"

	db "example.com/music-app/db/sqlc"
	pb "example.com/music-app/gen/go/music_room/v1"
	"example.com/music-app/internal/authz"
	"example.com/music-app/internal/toolbox"
	"github.com/jackc/pgx/v5"
	"google.golang.org/grpc/codes"
	"google.golang.org/grpc/status"
)

// SetVisibilityHandler manages playlist visibility updates.
type SetVisibilityHandler struct {
	tools *toolbox.Toolbox
}

// NewSetVisibilityHandler creates a new SetVisibilityHandler.
func NewSetVisibilityHandler(tools *toolbox.Toolbox) *SetVisibilityHandler {
	return &SetVisibilityHandler{tools: tools}
}

// Handle coordinates validation, visibility update, OpenFGA tuple reconciliation, and automated event logging.
func (h *SetVisibilityHandler) Handle(ctx context.Context, req *pb.SetPlaylistVisibilityRequest) (*pb.SetPlaylistVisibilityResponse, error) {
	if req.GetPlaylistId() <= 0 && req.GetPlaylistPublicId() == "" {
		return nil, status.Error(codes.InvalidArgument, "playlist identifier is required")
	}

	visibility, err := parseVisibility(req.GetVisibility())
	if err != nil {
		return nil, err
	}

	cmdID := req.GetPlaylistPublicId()
	if cmdID == "" {
		cmdID = "vis-update"
	}

	meta := toolbox.CommandMeta{
		AggregateType: "Playlist",
		AggregateID:   req.GetPlaylistPublicId(),
		CommandID:     cmdID,
		ClientID:      req.GetClientId(), // CRDT tie-breaker strictly
		LamportClock:  int64(req.GetLamportClock()),
		EventType:     "playlist.visibility_changed",
	}

	var updatedPlaylist db.Playlist

	_, err = h.tools.Pipeline.ExecuteCommand(ctx, meta, func(ctx context.Context, tx pgx.Tx, q *db.Queries, rec toolbox.EventRecorder) error {
		playlistID := req.GetPlaylistId()
		if playlistID <= 0 && req.GetPlaylistPublicId() != "" {
			resolved, err := resolvePlaylistInternalID(ctx, q, req.GetPlaylistPublicId())
			if err != nil {
				return err
			}
			playlistID = resolved
		}

		updated, err := q.SetPlaylistVisibility(ctx, db.SetPlaylistVisibilityParams{
			ID:         playlistID,
			Visibility: visibility,
		})
		if err != nil {
			return status.Errorf(codes.Internal, "failed to update playlist visibility: %v", err)
		}
		updatedPlaylist = updated

		if h.tools.Outbox != nil {
			change := authz.PlaylistVisibility(
				updated.PublicID.String(),
				authz.Visibility(updated.Visibility),
			)
			if _, err := h.tools.Outbox.Enqueue(ctx, tx, change); err != nil {
				return status.Errorf(codes.Internal, "failed to enqueue authz visibility update: %v", err)
			}
		}

		rec.Emit("playlist.visibility_changed", map[string]any{
			"playlist_public_id": updated.PublicID.String(),
			"visibility":         string(updated.Visibility),
		})

		return nil
	})
	if err != nil {
		return nil, err
	}

	return &pb.SetPlaylistVisibilityResponse{
		Playlist: BuildPlaylistDTO(ctx, nil, updatedPlaylist),
	}, nil
}
