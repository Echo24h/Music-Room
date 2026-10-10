package commands

import (
	"context"

	db "example.com/music-app/db/sqlc"
	pb "example.com/music-app/gen/go/music_room/v1"
	"example.com/music-app/internal/authz"
	"example.com/music-app/internal/security"
	"example.com/music-app/internal/toolbox"
	"github.com/google/uuid"
	"github.com/jackc/pgx/v5"
	"github.com/jackc/pgx/v5/pgtype"
	"google.golang.org/grpc/codes"
	"google.golang.org/grpc/status"
)

// CreatePlaylistHandler coordinates creation of new playlist aggregates.
type CreatePlaylistHandler struct {
	tools *toolbox.Toolbox
}

// NewCreatePlaylistHandler creates a new CreatePlaylistHandler.
func NewCreatePlaylistHandler(tools *toolbox.Toolbox) *CreatePlaylistHandler {
	return &CreatePlaylistHandler{tools: tools}
}

// Handle coordinates validation, database insertion, OpenFGA tuple staging, and automated event emission.
func (h *CreatePlaylistHandler) Handle(ctx context.Context, req *pb.CreatePlaylistRequest) (*pb.CreatePlaylistResponse, error) {
	if err := validateCreatePlaylistRequest(req); err != nil {
		return nil, err
	}

	visibility, err := parseVisibility(req.GetVisibility())
	if err != nil {
		return nil, err
	}

	editLicense, err := parseEditLicense(req.GetEditLicense())
	if err != nil {
		return nil, err
	}

	// Caller identity is derived strictly from authentication context when available
	callerID := req.GetOwnerId()
	if user, ok := security.FromContext(ctx); ok && user.UserID > 0 {
		callerID = user.UserID
	}
	if callerID <= 0 {
		return nil, status.Error(codes.Unauthenticated, "unauthenticated user cannot create playlist")
	}

	playlistPublicID := req.GetPlaylistPublicId()
	if playlistPublicID == "" {
		playlistPublicID = uuid.NewString()
	}

	meta := toolbox.CommandMeta{
		AggregateType: "Playlist",
		AggregateID:   playlistPublicID,
		CommandID:     playlistPublicID,
		ClientID:      req.GetOwnerPublicId(), // CRDT tie-breaker strictly
		LamportClock:  1,
		EventType:     "playlist.created",
	}

	var createdPlaylist db.Playlist

	_, err = h.tools.Pipeline.ExecuteCommand(ctx, meta, func(ctx context.Context, tx pgx.Tx, q *db.Queries, rec toolbox.EventRecorder) error {
		ownerPublicID, err := q.GetUserPublicID(ctx, callerID)
		if err != nil {
			return status.Errorf(codes.NotFound, "owner not found: %v", err)
		}

		created, err := q.CreatePlaylist(ctx, db.CreatePlaylistParams{
			PublicID:    pgtype.Text{String: playlistPublicID, Valid: true},
			OwnerID:     callerID,
			Name:        req.GetName(),
			Description: pgtype.Text{},
			Visibility:  visibility,
			EditLicense: editLicense,
		})
		if err != nil {
			return status.Errorf(codes.Internal, "failed to insert playlist: %v", err)
		}
		createdPlaylist = created

		if err := q.AddPlaylistOwner(ctx, db.AddPlaylistOwnerParams{
			PlaylistID: created.ID,
			UserID:     callerID,
		}); err != nil {
			return status.Errorf(codes.Internal, "failed to add playlist owner: %v", err)
		}

		// Stage OpenFGA authorization tuple via outbox if outbox is configured
		if h.tools.Outbox != nil {
			change := authz.NewPlaylist(
				created.PublicID.String(),
				ownerPublicID.String(),
				authz.Visibility(created.Visibility),
				authz.EditLicense(created.EditLicense),
			)
			if _, err := h.tools.Outbox.Enqueue(ctx, tx, change); err != nil {
				return status.Errorf(codes.Internal, "failed to enqueue authz tuple: %v", err)
			}
		}

		// Emit domain event for real-time subscribers
		rec.Emit("playlist.created", map[string]any{
			"playlist_public_id": created.PublicID.String(),
			"name":               created.Name,
			"visibility":         string(created.Visibility),
			"edit_license":       string(created.EditLicense),
			"owner_id":           created.OwnerID,
		})

		return nil
	})
	if err != nil {
		return nil, err
	}

	return &pb.CreatePlaylistResponse{
		Playlist: BuildPlaylistDTO(ctx, nil, createdPlaylist),
	}, nil
}

func validateCreatePlaylistRequest(req *pb.CreatePlaylistRequest) error {
	if req.GetName() == "" {
		return status.Error(codes.InvalidArgument, "playlist name is required")
	}
	return nil
}

func parseVisibility(v string) (db.ResourceVisibility, error) {
	switch v {
	case "", "public":
		return db.ResourceVisibilityPublic, nil
	case "private":
		return db.ResourceVisibilityPrivate, nil
	default:
		return "", status.Errorf(codes.InvalidArgument, "invalid visibility %q: must be 'public' or 'private'", v)
	}
}

func parseEditLicense(l string) (db.EditLicense, error) {
	switch l {
	case "", "everyone":
		return db.EditLicenseEveryone, nil
	case "invited_only":
		return db.EditLicenseInvitedOnly, nil
	default:
		return "", status.Errorf(codes.InvalidArgument, "invalid edit license %q: must be 'everyone' or 'invited_only'", l)
	}
}
