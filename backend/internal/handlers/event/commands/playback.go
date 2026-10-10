package commands

import (
	"context"
	"errors"
	"strconv"
	"time"

	db "example.com/music-app/db/sqlc"
	pb "example.com/music-app/gen/go/music_room/v1"
	"example.com/music-app/internal/repositories"
	"example.com/music-app/internal/toolbox"
	"github.com/jackc/pgx/v5"
	"github.com/jackc/pgx/v5/pgtype"
	"google.golang.org/grpc/codes"
	"google.golang.org/grpc/status"
)

var ErrAlreadyPlaying = errors.New("event playback: already playing")

// PlaybackCommandHandler handles event playback, skipping, pausing, seeking, and auto-advancement.
type PlaybackCommandHandler struct {
	tools *toolbox.Toolbox
	repo  *repositories.EventRepository
}

// NewPlaybackCommandHandler creates a new PlaybackCommandHandler.
func NewPlaybackCommandHandler(tools *toolbox.Toolbox, repo *repositories.EventRepository) *PlaybackCommandHandler {
	return &PlaybackCommandHandler{tools: tools, repo: repo}
}

// HandlePlayNext skips to the next track in the queue.
func (h *PlaybackCommandHandler) HandlePlayNext(ctx context.Context, req *pb.PlayNextInEventQueueRequest) (*pb.PlayNextInEventQueueResponse, error) {
	if req.GetEventId() <= 0 {
		return nil, status.Error(codes.InvalidArgument, "event_id is required")
	}
	queries := db.New(h.tools.Pool)
	ev, err := queries.GetEventByID(ctx, req.GetEventId())
	if err != nil {
		return nil, DatabaseError(err)
	}
	canControl, err := CanControlPlayback(ctx, queries, ev, req.GetUserId(), req.GetDeviceId())
	if err != nil {
		return nil, err
	}
	if !canControl {
		return nil, status.Error(codes.PermissionDenied, "not allowed to control playback for this event")
	}

	playback, queueDto, err := h.PlayNext(ctx, req.GetEventId(), req.GetUserId(), false)
	if err != nil {
		return nil, err
	}
	return &pb.PlayNextInEventQueueResponse{Playback: playback, Queue: queueDto}, nil
}

// HandleSetPlayback updates pause status and position.
func (h *PlaybackCommandHandler) HandleSetPlayback(ctx context.Context, req *pb.SetEventPlaybackRequest) (*pb.SetEventPlaybackResponse, error) {
	if req.GetEventId() <= 0 {
		return nil, status.Error(codes.InvalidArgument, "event_id is required")
	}
	queries := db.New(h.tools.Pool)
	ev, err := queries.GetEventByID(ctx, req.GetEventId())
	if err != nil {
		return nil, DatabaseError(err)
	}
	canControl, err := CanControlPlayback(ctx, queries, ev, req.GetUserId(), req.GetDeviceId())
	if err != nil {
		return nil, err
	}
	if !canControl {
		return nil, status.Error(codes.PermissionDenied, "not allowed to control playback for this event")
	}
	if ev.Status != db.EventStatusLive && ev.Status != db.EventStatusPaused {
		return nil, status.Error(codes.FailedPrecondition, "this event is not open for playback control")
	}

	if _, err := queries.SetEventPlaybackState(ctx, db.SetEventPlaybackStateParams{
		EventID:          req.GetEventId(),
		IsPaused:         req.GetIsPaused(),
		PositionMs:       req.GetPositionMs(),
		ControllerUserID: req.GetUserId(),
	}); err != nil {
		return nil, DatabaseError(err)
	}

	row, err := queries.GetEventPlaybackState(ctx, req.GetEventId())
	if err != nil {
		return nil, DatabaseError(err)
	}

	if !row.CurrentEntryID.Valid || row.IsPaused || ev.Status != db.EventStatusLive {
		h.CancelAutoAdvance(ctx, req.GetEventId())
		return &pb.SetEventPlaybackResponse{Playback: PlaybackStateDTO(row, ev.Status, nil)}, nil
	}
	song, err := queries.GetQueueEntrySong(ctx, row.CurrentEntryID.Int64)
	if err != nil {
		return nil, DatabaseError(err)
	}
	h.ScheduleAutoAdvance(ctx, req.GetEventId(), RemainingPlayback(row.PositionMs, song.DurationSeconds))
	return &pb.SetEventPlaybackResponse{Playback: PlaybackStateDTO(row, ev.Status, &song)}, nil
}

// PlayNext progresses the queue to the next voted song.
func (h *PlaybackCommandHandler) PlayNext(ctx context.Context, eventID, controllerUserID int64, onlyIfIdle bool) (*pb.EventPlaybackDTO, []*pb.EventQueueEntryDTO, error) {
	tx, err := h.tools.Pool.Begin(ctx)
	if err != nil {
		return nil, nil, status.Error(codes.Internal, "could not start transaction")
	}
	defer tx.Rollback(ctx)
	queries := db.New(tx)

	ev, err := queries.GetEventByID(ctx, eventID)
	if err != nil {
		return nil, nil, DatabaseError(err)
	}
	if ev.Status == db.EventStatusEnded {
		return nil, nil, status.Error(codes.FailedPrecondition, "this event has ended")
	}

	current, err := queries.GetEventPlaybackStateForUpdate(ctx, eventID)
	if err != nil {
		return nil, nil, DatabaseError(err)
	}
	if onlyIfIdle && current.CurrentEntryID.Valid {
		return nil, nil, ErrAlreadyPlaying
	}
	next, err := queries.GetNextQueuedEntry(ctx, eventID)
	if err != nil {
		if errors.Is(err, pgx.ErrNoRows) {
			if current.CurrentEntryID.Valid {
				if err := queries.MarkQueueEntryPlayed(ctx, current.CurrentEntryID.Int64); err != nil {
					return nil, nil, DatabaseError(err)
				}
				if _, err := queries.StopEventPlayback(ctx, eventID); err != nil {
					return nil, nil, DatabaseError(err)
				}
				if err := tx.Commit(ctx); err != nil {
					return nil, nil, status.Error(codes.Internal, "could not stop the event playback")
				}
				h.CancelAutoAdvance(ctx, eventID)
			}
			return nil, nil, status.Error(codes.FailedPrecondition, "the queue is empty")
		}
		return nil, nil, DatabaseError(err)
	}

	if current.CurrentEntryID.Valid {
		if err := queries.MarkQueueEntryPlayed(ctx, current.CurrentEntryID.Int64); err != nil {
			return nil, nil, DatabaseError(err)
		}
	}
	if err := queries.MarkQueueEntryPlaying(ctx, next.ID); err != nil {
		return nil, nil, DatabaseError(err)
	}
	playback, err := queries.StartEventPlayback(ctx, db.StartEventPlaybackParams{
		EventID:          eventID,
		CurrentEntryID:   pgtype.Int8{Int64: next.ID, Valid: true},
		ControllerUserID: controllerUserID,
	})
	if err != nil {
		return nil, nil, DatabaseError(err)
	}

	if ev.Status != db.EventStatusLive {
		if _, err := queries.MarkEventLive(ctx, eventID); err != nil {
			if errors.Is(err, pgx.ErrNoRows) {
				return nil, nil, status.Error(codes.Aborted, "event status changed concurrently, retry")
			}
			return nil, nil, DatabaseError(err)
		}
	}
	if err := tx.Commit(ctx); err != nil {
		return nil, nil, status.Error(codes.Internal, "could not advance the event playback")
	}

	queueDto, err := h.ListQueue(ctx, eventID, controllerUserID)
	if err != nil {
		return nil, nil, err
	}

	h.ScheduleAutoAdvance(ctx, eventID, RemainingPlayback(0, next.Song.DurationSeconds))
	return PlaybackStateDTO(playback, db.EventStatusLive, &next.Song), queueDto, nil
}

// AutoStartIfIdle starts playback if nothing is currently playing.
func (h *PlaybackCommandHandler) AutoStartIfIdle(ctx context.Context, eventID, controllerUserID int64) *pb.EventPlaybackDTO {
	playback, _, err := h.PlayNext(ctx, eventID, controllerUserID, true)
	if err != nil {
		return nil
	}
	return playback
}

// LoadPlaybackDTO loads current playback state DTO.
func (h *PlaybackCommandHandler) LoadPlaybackDTO(ctx context.Context, queries *db.Queries, eventID int64) (*pb.EventPlaybackDTO, error) {
	ev, err := queries.GetEventByID(ctx, eventID)
	if err != nil {
		return nil, DatabaseError(err)
	}
	row, err := queries.GetEventPlaybackState(ctx, eventID)
	if err != nil {
		return nil, DatabaseError(err)
	}
	if !row.CurrentEntryID.Valid {
		return PlaybackStateDTO(row, ev.Status, nil), nil
	}
	song, err := queries.GetQueueEntrySong(ctx, row.CurrentEntryID.Int64)
	if err != nil {
		return nil, DatabaseError(err)
	}
	return PlaybackStateDTO(row, ev.Status, &song), nil
}

// ScheduleAutoAdvance schedules the auto-advance timer for an event.
func (h *PlaybackCommandHandler) ScheduleAutoAdvance(ctx context.Context, eventID int64, remaining time.Duration) {
	if h.tools.Scheduler != nil {
		dueAt := time.Now().Add(remaining)
		_ = h.tools.Scheduler.ScheduleAt(ctx, AutoAdvanceQueue, strconv.FormatInt(eventID, 10), dueAt)
	}
}

// CancelAutoAdvance cancels any pending auto-advance timer for an event.
func (h *PlaybackCommandHandler) CancelAutoAdvance(ctx context.Context, eventID int64) {
	if h.tools.Scheduler != nil {
		_ = h.tools.Scheduler.Cancel(ctx, AutoAdvanceQueue, strconv.FormatInt(eventID, 10))
	}
}

// HandleAutoAdvance is executed when the DelayedScheduler auto-advance timer fires.
func (h *PlaybackCommandHandler) HandleAutoAdvance(ctx context.Context, itemID string) error {
	eventID, err := strconv.ParseInt(itemID, 10, 64)
	if err != nil {
		return err
	}
	_, _, err = h.PlayNext(ctx, eventID, 0, false)
	return err
}

// ListQueue builds queue entry DTOs for an event.
func (h *PlaybackCommandHandler) ListQueue(ctx context.Context, eventID, viewerID int64) ([]*pb.EventQueueEntryDTO, error) {
	queries := db.New(h.tools.Pool)
	rows, err := queries.ListEventQueue(ctx, db.ListEventQueueParams{
		EventID:  eventID,
		ViewerID: viewerID,
	})
	if err != nil {
		return nil, DatabaseError(err)
	}

	entries := make([]*pb.EventQueueEntryDTO, len(rows))
	for i, r := range rows {
		entries[i] = &pb.EventQueueEntryDTO{
			Id:             r.ID,
			PublicId:       r.PublicID.String(),
			EventId:        eventID,
			VoteCount:      int64(r.VoteCount),
			ScoreReachedAt: UnixOrZero(r.ScoreReachedAt),
			SuggestedById:  r.SuggestedByID.Int64,
			ViewerHasVoted: r.ViewerHasVoted,
			Song:           SongDTO(r.Song),
		}
	}
	return entries, nil
}
