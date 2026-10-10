package commands

import (
	"context"
	"errors"
	"strconv"

	db "example.com/music-app/db/sqlc"
	pb "example.com/music-app/gen/go/music_room/v1"
	"example.com/music-app/internal/repositories"
	"example.com/music-app/internal/toolbox"
	"github.com/jackc/pgx/v5"
	"github.com/jackc/pgx/v5/pgconn"
	"github.com/jackc/pgx/v5/pgtype"
	"google.golang.org/grpc/codes"
	"google.golang.org/grpc/status"
)

// QueueCommandHandler manages song suggestions, voting, and removing tracks from the queue.
type QueueCommandHandler struct {
	tools    *toolbox.Toolbox
	repo     *repositories.EventRepository
	playback *PlaybackCommandHandler
}

// NewQueueCommandHandler creates a new QueueCommandHandler.
func NewQueueCommandHandler(tools *toolbox.Toolbox, repo *repositories.EventRepository, playback *PlaybackCommandHandler) *QueueCommandHandler {
	return &QueueCommandHandler{tools: tools, repo: repo, playback: playback}
}

// HandleSuggestSong suggests a track for voting in the event queue.
func (h *QueueCommandHandler) HandleSuggestSong(ctx context.Context, req *pb.SuggestSongRequest) (*pb.SuggestSongResponse, error) {
	if req.GetEventId() <= 0 || req.GetUserId() <= 0 || req.GetDeezerSongId() <= 0 {
		return nil, status.Error(codes.InvalidArgument, "event_id, user_id and deezer_song_id are required")
	}
	queries := db.New(h.tools.Pool)
	ev, err := queries.GetEventByID(ctx, req.GetEventId())
	if err != nil {
		return nil, DatabaseError(err)
	}
	if err := RequireVoteResiduals(ev, req.GetSuggesterLatitude(), req.GetSuggesterLongitude()); err != nil {
		return nil, err
	}

	song, err := h.tools.Music.ResolveAndCacheSong(ctx, queries, strconv.FormatInt(req.GetDeezerSongId(), 10))
	if err != nil {
		return nil, status.Errorf(codes.Internal, "could not resolve song: %v", err)
	}

	created, err := queries.SuggestSongToQueue(ctx, db.SuggestSongToQueueParams{
		PublicID:      pgtype.Text{String: req.GetQueueEntryPublicId(), Valid: req.GetQueueEntryPublicId() != ""},
		EventID:       req.GetEventId(),
		SongID:        song.ID,
		SuggestedByID: req.GetUserId(),
	})
	if err != nil {
		var pgErr *pgconn.PgError
		if errors.As(err, &pgErr) && pgErr.Code == "23505" {
			return nil, status.Error(codes.AlreadyExists, "song is already in the queue or playing")
		}
		return nil, DatabaseError(err)
	}
	_ = created

	playback := h.playback.AutoStartIfIdle(ctx, req.GetEventId(), req.GetUserId())
	queueDto, err := h.playback.ListQueue(ctx, req.GetEventId(), req.GetUserId())
	if err != nil {
		return nil, err
	}

	return &pb.SuggestSongResponse{
		Event:    EventDTO(ev),
		Playback: playback,
		Queue:    queueDto,
	}, nil
}

// HandleCastVote upvotes an enqueued song.
func (h *QueueCommandHandler) HandleCastVote(ctx context.Context, req *pb.CastVoteRequest) (*pb.CastVoteResponse, error) {
	if req.GetQueueEntryId() <= 0 || req.GetUserId() <= 0 {
		return nil, status.Error(codes.InvalidArgument, "queue_entry_id and user_id are required")
	}
	queries := db.New(h.tools.Pool)
	entry, err := queries.GetQueueEntrySong(ctx, req.GetQueueEntryId())
	if err != nil {
		return nil, DatabaseError(err)
	}
	_ = entry

	_, err = queries.CastQueueVote(ctx, db.CastQueueVoteParams{
		QueueEntryID:   req.GetQueueEntryId(),
		UserID:         req.GetUserId(),
		VoterLatitude:  OptionalNumeric(req.GetVoterLatitude()),
		VoterLongitude: OptionalNumeric(req.GetVoterLongitude()),
	})
	if err != nil && !errors.Is(err, pgx.ErrNoRows) {
		return nil, DatabaseError(err)
	}

	evID := req.GetEventId()
	queueDto, err := h.playback.ListQueue(ctx, evID, req.GetUserId())
	if err != nil {
		return nil, err
	}
	return &pb.CastVoteResponse{Queue: queueDto}, nil
}

// HandleRemoveQueueEntry removes a song suggestion from the queue.
func (h *QueueCommandHandler) HandleRemoveQueueEntry(ctx context.Context, req *pb.RemoveQueueEntryRequest) (*pb.RemoveQueueEntryResponse, error) {
	if req.GetQueueEntryId() <= 0 {
		return nil, status.Error(codes.InvalidArgument, "queue_entry_id is required")
	}
	queries := db.New(h.tools.Pool)
	rows, err := queries.RemoveQueueEntry(ctx, req.GetQueueEntryId())
	if err != nil {
		return nil, DatabaseError(err)
	}
	if rows == 0 {
		return nil, status.Error(codes.FailedPrecondition, "this song is no longer queued")
	}

	ev, err := queries.GetEventByID(ctx, req.GetEventId())
	if err != nil {
		return nil, DatabaseError(err)
	}

	evID := req.GetEventId()
	queueDto, err := h.playback.ListQueue(ctx, evID, req.GetUserId())
	if err != nil {
		return nil, err
	}
	return &pb.RemoveQueueEntryResponse{
		Event: EventDTO(ev),
		Queue: queueDto,
	}, nil
}
