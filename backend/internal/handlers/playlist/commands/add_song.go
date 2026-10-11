package commands

import (
	"context"

	db "example.com/music-app/db/sqlc"
	pb "example.com/music-app/gen/go/music_room/v1"
	"example.com/music-app/internal/toolbox"
	"github.com/jackc/pgx/v5"
	"github.com/jackc/pgx/v5/pgtype"
	"google.golang.org/grpc/codes"
	"google.golang.org/grpc/status"
)

// MaxPlaylistTracksLimit enforces the invariant of maximum 100 songs per playlist.
const MaxPlaylistTracksLimit = 100

// AddSongHandler handles appending songs to a playlist aggregate.
type AddSongHandler struct {
	tools *toolbox.Toolbox
}

// NewAddSongHandler creates a new AddSongHandler.
func NewAddSongHandler(tools *toolbox.Toolbox) *AddSongHandler {
	return &AddSongHandler{tools: tools}
}

// Handle coordinates validation, provider lookup, database insertion, and automated event journaling.
func (h *AddSongHandler) Handle(ctx context.Context, req *pb.AddSongToPlaylistRequest) (*pb.AddSongToPlaylistResponse, error) {
	if err := validateAddSongRequest(req); err != nil {
		return nil, err
	}

	cmdID := req.GetPlaylistSongId()
	if cmdID == "" {
		cmdID = req.GetTrackId()
	}

	meta := toolbox.CommandMeta{
		AggregateType: "Playlist",
		AggregateID:   req.GetPlaylistPublicId(),
		CommandID:     cmdID,
		ClientID:      req.GetClientId(), // CRDT tie-breaker strictly
		LamportClock:  int64(req.GetLamportClock()),
		EventType:     "playlist.song_added",
	}

	var newEntry db.PlaylistSong
	var songTitle string

	_, err := h.tools.Pipeline.ExecuteCommand(ctx, meta, func(ctx context.Context, tx pgx.Tx, q *db.Queries, rec toolbox.EventRecorder) error {
		// 1. Quota Check (Invariant: <= 100 active tracks)
		if err := h.checkTrackLimit(ctx, q, req.GetPlaylistPublicId(), req.GetPlaylistId()); err != nil {
			return err
		}

		// 2. Resolve & cache song via Deezer music manager
		song, err := h.tools.Music.ResolveAndCacheSong(ctx, q, req.GetTrackId())
		if err != nil {
			return status.Errorf(codes.NotFound, "failed to resolve song from provider: %v", err)
		}
		songTitle = song.Title

		// 3. Insert playlist song row with CRDT metadata
		entry, err := h.insertSongEntry(ctx, q, req, song.ID)
		if err != nil {
			return status.Errorf(codes.Internal, "failed to insert song into playlist: %v", err)
		}
		newEntry = entry

		// 4. Emit Domain Event (automatically journaled into event_log and broadcast)
		rec.Emit("playlist.song_added", map[string]any{
			"track_id":         req.GetTrackId(),
			"song_id":          song.ID,
			"fractional_key":   entry.FractionalKey,
			"song_title":       song.Title,
			"playlist_song_id": entry.ID,
		})

		return nil
	})
	if err != nil {
		return nil, err
	}

	_ = newEntry
	_ = songTitle

	return &pb.AddSongToPlaylistResponse{}, nil
}

func validateAddSongRequest(req *pb.AddSongToPlaylistRequest) error {
	if req.GetPlaylistPublicId() == "" && req.GetPlaylistId() <= 0 {
		return status.Error(codes.InvalidArgument, "playlist identifier is required")
	}
	if req.GetTrackId() == "" {
		return status.Error(codes.InvalidArgument, "track_id is required")
	}
	return nil
}

func (h *AddSongHandler) checkTrackLimit(ctx context.Context, q *db.Queries, publicID string, playlistID int64) error {
	id := playlistID
	if id <= 0 && publicID != "" {
		var u pgtype.UUID
		if err := u.Scan(publicID); err == nil {
			resolved, err := q.GetPlaylistIDByPublicID(ctx, u)
			if err != nil {
				return status.Error(codes.NotFound, "playlist not found")
			}
			id = resolved
		}
	}

	count, err := q.CountActiveSongsInPlaylist(ctx, id)
	if err != nil {
		return status.Errorf(codes.Internal, "could not query playlist track count: %v", err)
	}
	if count >= MaxPlaylistTracksLimit {
		return status.Errorf(codes.ResourceExhausted, "playlist has reached maximum capacity of %d songs", MaxPlaylistTracksLimit)
	}
	return nil
}

func (h *AddSongHandler) insertSongEntry(
	ctx context.Context,
	q *db.Queries,
	req *pb.AddSongToPlaylistRequest,
	songID int64,
) (db.PlaylistSong, error) {
	playlistID := req.GetPlaylistId()
	if playlistID <= 0 && req.GetPlaylistPublicId() != "" {
		var u pgtype.UUID
		if err := u.Scan(req.GetPlaylistPublicId()); err == nil {
			resolved, err := q.GetPlaylistIDByPublicID(ctx, u)
			if err == nil {
				playlistID = resolved
			}
		}
	}

	fractionalKey := req.GetFractionalKey()
	if fractionalKey == "" && req.GetTrackPayload() != nil {
		fractionalKey = req.GetTrackPayload().GetFractionalKey()
	}
	if fractionalKey == "" {
		fractionalKey = "a0"
	}

	return q.InsertPlaylistSongCRDT(ctx, db.InsertPlaylistSongCRDTParams{
		PlaylistID:    playlistID,
		SongID:        songID,
		FractionalKey: fractionalKey,
		ClientID:      req.GetClientId(),
		LamportClock:  int64(req.GetLamportClock()),
	})
}
