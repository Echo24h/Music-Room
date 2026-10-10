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

// SetEditLicenseHandler manages playlist edit license updates.
type SetEditLicenseHandler struct {
	tools *toolbox.Toolbox
}

// NewSetEditLicenseHandler creates a new SetEditLicenseHandler.
func NewSetEditLicenseHandler(tools *toolbox.Toolbox) *SetEditLicenseHandler {
	return &SetEditLicenseHandler{tools: tools}
}

// Handle coordinates validation, edit license update, OpenFGA tuple reconciliation, and automated event logging.
func (h *SetEditLicenseHandler) Handle(ctx context.Context, req *pb.SetPlaylistEditLicenseRequest) (*pb.SetPlaylistEditLicenseResponse, error) {
	if req.GetPlaylistId() <= 0 && req.GetPlaylistPublicId() == "" {
		return nil, status.Error(codes.InvalidArgument, "playlist identifier is required")
	}

	license, err := parseEditLicense(req.GetEditLicense())
	if err != nil {
		return nil, err
	}

	cmdID := req.GetPlaylistPublicId()
	if cmdID == "" {
		cmdID = "license-update"
	}

	meta := toolbox.CommandMeta{
		AggregateType: "Playlist",
		AggregateID:   req.GetPlaylistPublicId(),
		CommandID:     cmdID,
		ClientID:      req.GetClientId(), // CRDT tie-breaker strictly
		LamportClock:  int64(req.GetLamportClock()),
		EventType:     "playlist.edit_license_changed",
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

		updated, err := q.SetPlaylistEditLicense(ctx, db.SetPlaylistEditLicenseParams{
			ID:          playlistID,
			EditLicense: license,
		})
		if err != nil {
			return status.Errorf(codes.Internal, "failed to update playlist edit license: %v", err)
		}
		updatedPlaylist = updated

		if h.tools.Outbox != nil {
			change := authz.PlaylistEditLicense(
				updated.PublicID.String(),
				authz.EditLicense(updated.EditLicense),
			)
			if _, err := h.tools.Outbox.Enqueue(ctx, tx, change); err != nil {
				return status.Errorf(codes.Internal, "failed to enqueue authz edit license update: %v", err)
			}
		}

		rec.Emit("playlist.edit_license_changed", map[string]any{
			"playlist_public_id": updated.PublicID.String(),
			"edit_license":       string(updated.EditLicense),
		})

		return nil
	})
	if err != nil {
		return nil, err
	}

	return &pb.SetPlaylistEditLicenseResponse{
		Playlist: BuildPlaylistDTO(ctx, nil, updatedPlaylist),
	}, nil
}
