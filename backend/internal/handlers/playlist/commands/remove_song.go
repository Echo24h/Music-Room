package commands

import (
	"context"
	"strconv"

	db "example.com/music-app/db/sqlc"
	pb "example.com/music-app/gen/go/music_room/v1"
	"example.com/music-app/internal/toolbox"
	"github.com/jackc/pgx/v5"
	"github.com/jackc/pgx/v5/pgtype"
	"google.golang.org/grpc/codes"
	"google.golang.org/grpc/status"
)

// RemoveSongHandler handles soft-deleting songs from a playlist (Tombstone OR-Set).
type RemoveSongHandler struct {
	tools *toolbox.Toolbox
}

// NewRemoveSongHandler creates a new RemoveSongHandler.
func NewRemoveSongHandler(tools *toolbox.Toolbox) *RemoveSongHandler {
	return &RemoveSongHandler{tools: tools}
}

// Handle executes the soft-delete CRDT operation within the automated command pipeline.
func (h *RemoveSongHandler) Handle(ctx context.Context, req *pb.RemoveSongFromPlaylistRequest) (*pb.RemoveSongFromPlaylistResponse, error) {
	if err := validateRemoveSongRequest(req); err != nil {
		return nil, err
	}

	cmdID := req.GetTrackId()
	if cmdID == "" {
		cmdID = strconv.FormatInt(req.GetPlaylistSongId(), 10)
	}

	meta := toolbox.CommandMeta{
		AggregateType: "Playlist",
		AggregateID:   req.GetPlaylistPublicId(),
		CommandID:     cmdID,
		ClientID:      req.GetClientId(), // CRDT tie-breaker strictly
		LamportClock:  int64(req.GetLamportClock()),
		EventType:     "playlist.song_removed",
	}

	_, err := h.tools.Pipeline.ExecuteCommand(ctx, meta, func(ctx context.Context, tx pgx.Tx, q *db.Queries, rec toolbox.EventRecorder) error {
		playlistID, err := h.resolvePlaylistID(ctx, q, req.GetPlaylistPublicId(), req.GetPlaylistId())
		if err != nil {
			return err
		}

		songEntryID := req.GetPlaylistSongId()
		if songEntryID <= 0 && req.GetTrackId() != "" {
			parsed, err := strconv.ParseInt(req.GetTrackId(), 10, 64)
			if err == nil {
				songEntryID = parsed
			}
		}

		// Soft-delete using Tombstone OR-Set pattern
		deletedRow, err := q.SoftDeletePlaylistSongCRDT(ctx, db.SoftDeletePlaylistSongCRDTParams{
			PlaylistID:     playlistID,
			PlaylistSongID: songEntryID,
			LamportClock:   int64(req.GetLamportClock()),
			ClientID:       req.GetClientId(),
		})
		if err != nil {
			return status.Errorf(codes.NotFound, "playlist song not found or already deleted: %v", err)
		}

		// Emit Domain Event (automatically journaled into event_log and broadcast)
		rec.Emit("playlist.song_removed", map[string]any{
			"playlist_song_id": deletedRow.ID,
			"song_id":          deletedRow.SongID,
			"track_id":         req.GetTrackId(),
		})

		return nil
	})
	if err != nil {
		return nil, err
	}

	return &pb.RemoveSongFromPlaylistResponse{}, nil
}

func validateRemoveSongRequest(req *pb.RemoveSongFromPlaylistRequest) error {
	if req.GetPlaylistPublicId() == "" && req.GetPlaylistId() <= 0 {
		return status.Error(codes.InvalidArgument, "playlist identifier is required")
	}
	if req.GetPlaylistSongId() <= 0 && req.GetTrackId() == "" {
		return status.Error(codes.InvalidArgument, "playlist_song_id or track_id is required")
	}
	return nil
}

func (h *RemoveSongHandler) resolvePlaylistID(ctx context.Context, q *db.Queries, publicID string, id int64) (int64, error) {
	if id > 0 {
		return id, nil
	}
	var u pgtype.UUID
	if err := u.Scan(publicID); err != nil {
		return 0, status.Error(codes.InvalidArgument, "invalid playlist UUID format")
	}
	resolved, err := q.GetPlaylistIDByPublicID(ctx, u)
	if err != nil {
		return 0, status.Error(codes.NotFound, "playlist not found")
	}
	return resolved, nil
}
