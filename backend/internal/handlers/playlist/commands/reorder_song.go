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

// ReorderSongHandler handles CRDT fractional index updates for tracks in a playlist.
type ReorderSongHandler struct {
	tools *toolbox.Toolbox
}

// NewReorderSongHandler creates a new ReorderSongHandler.
func NewReorderSongHandler(tools *toolbox.Toolbox) *ReorderSongHandler {
	return &ReorderSongHandler{tools: tools}
}

// Handle executes the fractional key update inside the automated command pipeline.
func (h *ReorderSongHandler) Handle(ctx context.Context, req *pb.ReorderPlaylistSongRequest) (*pb.ReorderPlaylistSongResponse, error) {
	if err := validateReorderSongRequest(req); err != nil {
		return nil, err
	}

	cmdID := req.GetTrackId()
	if cmdID == "" {
		cmdID = req.GetPlaylistSongId()
	}

	meta := toolbox.CommandMeta{
		AggregateType: "Playlist",
		AggregateID:   req.GetPlaylistPublicId(),
		CommandID:     cmdID,
		ClientID:      req.GetClientId(), // CRDT tie-breaker strictly
		LamportClock:  int64(req.GetLamportClock()),
		EventType:     "playlist.song_reordered",
	}

	_, err := h.tools.Pipeline.ExecuteCommand(ctx, meta, func(ctx context.Context, tx pgx.Tx, q *db.Queries, rec toolbox.EventRecorder) error {
		playlistID, err := h.resolvePlaylistID(ctx, q, req.GetPlaylistPublicId(), req.GetPlaylistId())
		if err != nil {
			return err
		}

		songEntryID, err := strconv.ParseInt(req.GetPlaylistSongId(), 10, 64)
		if err != nil && req.GetTrackId() != "" {
			songEntryID, _ = strconv.ParseInt(req.GetTrackId(), 10, 64)
		}

		updatedRow, err := q.UpdatePlaylistSongFractionalKeyCRDT(ctx, db.UpdatePlaylistSongFractionalKeyCRDTParams{
			PlaylistID:     playlistID,
			PlaylistSongID: songEntryID,
			FractionalKey:  req.GetFractionalKey(),
			LamportClock:   int64(req.GetLamportClock()),
			ClientID:       req.GetClientId(),
		})
		if err != nil {
			return status.Errorf(codes.NotFound, "playlist song not found or deleted: %v", err)
		}

		// Emit Domain Event (automatically journaled into event_log and broadcast)
		rec.Emit("playlist.song_reordered", map[string]any{
			"playlist_song_id": updatedRow.ID,
			"fractional_key":   updatedRow.FractionalKey,
			"track_id":         req.GetTrackId(),
		})

		return nil
	})
	if err != nil {
		return nil, err
	}

	return &pb.ReorderPlaylistSongResponse{}, nil
}

// HandleMoveSong coordinates legacy relative track move operations within the command pipeline.
func (h *ReorderSongHandler) HandleMoveSong(ctx context.Context, req *pb.MoveSongInPlaylistRequest) (*pb.MoveSongInPlaylistResponse, error) {
	if req.GetPlaylistId() <= 0 || req.GetPlaylistSongId() <= 0 || req.GetAfterPlaylistSongId() < 0 {
		return nil, status.Error(codes.InvalidArgument, "playlist_id and playlist_song_id are required")
	}
	if req.GetAfterPlaylistSongId() == req.GetPlaylistSongId() {
		return nil, status.Error(codes.InvalidArgument, "a song cannot be moved after itself")
	}

	meta := toolbox.CommandMeta{
		AggregateType: "Playlist",
		AggregateID:   req.GetPlaylistPublicId(),
		CommandID:     strconv.FormatInt(req.GetPlaylistSongId(), 10),
		ClientID:      "",
		LamportClock:  0,
		EventType:     "playlist.move_song",
	}

	var found db.Playlist
	var songs []db.GetPlaylistSongsByPlaylistIDRow

	_, err := h.tools.Pipeline.ExecuteCommand(ctx, meta, func(ctx context.Context, tx pgx.Tx, q *db.Queries, rec toolbox.EventRecorder) error {
		moved, err := q.MovePlaylistSong(ctx, db.MovePlaylistSongParams{
			ID: req.GetPlaylistSongId(), AfterID: req.GetAfterPlaylistSongId(), PlaylistID: req.GetPlaylistId(),
		})
		if err != nil {
			return status.Errorf(codes.Internal, "failed to move playlist song: %v", err)
		}
		if moved == 0 {
			return status.Error(codes.NotFound, "the song or reference song is no longer in the playlist")
		}

		rec.Emit("playlist.move_song", map[string]any{
			"playlist_song_id":       req.GetPlaylistSongId(),
			"after_playlist_song_id": req.GetAfterPlaylistSongId(),
		})

		p, err := q.GetPlaylistByID(ctx, req.GetPlaylistId())
		if err != nil {
			return err
		}
		found = p

		sList, err := q.GetPlaylistSongsByPlaylistID(ctx, req.GetPlaylistId())
		if err != nil {
			return err
		}
		songs = sList

		return nil
	})
	if err != nil {
		return nil, err
	}

	return &pb.MoveSongInPlaylistResponse{
		Playlist: BuildPlaylistDTO(ctx, nil, found),
		Songs:    BuildPlaylistSongsDTO(songs),
	}, nil
}

func validateReorderSongRequest(req *pb.ReorderPlaylistSongRequest) error {
	if req.GetPlaylistPublicId() == "" && req.GetPlaylistId() <= 0 {
		return status.Error(codes.InvalidArgument, "playlist identifier is required")
	}
	if req.GetPlaylistSongId() == "" && req.GetTrackId() == "" {
		return status.Error(codes.InvalidArgument, "playlist_song_id or track_id is required")
	}
	if req.GetFractionalKey() == "" {
		return status.Error(codes.InvalidArgument, "fractional_key is required")
	}
	return nil
}

func (h *ReorderSongHandler) resolvePlaylistID(ctx context.Context, q *db.Queries, publicID string, id int64) (int64, error) {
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
