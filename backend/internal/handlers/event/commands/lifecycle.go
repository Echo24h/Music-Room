package commands

import (
	"context"
	"errors"

	db "example.com/music-app/db/sqlc"
	pb "example.com/music-app/gen/go/music_room/v1"
	"example.com/music-app/internal/repositories"
	"example.com/music-app/internal/toolbox"
	"github.com/jackc/pgx/v5"
	"google.golang.org/grpc/codes"
	"google.golang.org/grpc/status"
)

// LifecycleCommandHandler handles start, pause, resume, end, and delete transitions.
type LifecycleCommandHandler struct {
	tools    *toolbox.Toolbox
	repo     *repositories.EventRepository
	playback *PlaybackCommandHandler
}

// NewLifecycleCommandHandler creates a new LifecycleCommandHandler.
func NewLifecycleCommandHandler(tools *toolbox.Toolbox, repo *repositories.EventRepository, playback *PlaybackCommandHandler) *LifecycleCommandHandler {
	return &LifecycleCommandHandler{tools: tools, repo: repo, playback: playback}
}

// HandleStart transitions a scheduled event into live status.
func (h *LifecycleCommandHandler) HandleStart(ctx context.Context, req *pb.StartEventRequest) (*pb.StartEventResponse, error) {
	if req.GetEventId() <= 0 {
		return nil, status.Error(codes.InvalidArgument, "event_id is required")
	}
	updated, err := db.New(h.tools.Pool).StartEvent(ctx, req.GetEventId())
	if err != nil {
		if errors.Is(err, pgx.ErrNoRows) {
			return nil, status.Error(codes.FailedPrecondition, "event must be scheduled to start")
		}
		return nil, DatabaseError(err)
	}
	return &pb.StartEventResponse{Event: EventDTO(updated)}, nil
}

// HandlePause stops playback and session timers.
func (h *LifecycleCommandHandler) HandlePause(ctx context.Context, req *pb.PauseEventRequest) (*pb.PauseEventResponse, error) {
	if req.GetEventId() <= 0 {
		return nil, status.Error(codes.InvalidArgument, "event_id is required")
	}
	updated, err := db.New(h.tools.Pool).PauseEvent(ctx, req.GetEventId())
	if err != nil {
		if errors.Is(err, pgx.ErrNoRows) {
			return nil, status.Error(codes.FailedPrecondition, "event must be live to pause")
		}
		return nil, DatabaseError(err)
	}
	h.playback.CancelAutoAdvance(ctx, req.GetEventId())
	return &pb.PauseEventResponse{Event: EventDTO(updated)}, nil
}

// HandleResume un-pauses a session.
func (h *LifecycleCommandHandler) HandleResume(ctx context.Context, req *pb.ResumeEventRequest) (*pb.ResumeEventResponse, error) {
	if req.GetEventId() <= 0 {
		return nil, status.Error(codes.InvalidArgument, "event_id is required")
	}
	updated, err := db.New(h.tools.Pool).ResumeEvent(ctx, req.GetEventId())
	if err != nil {
		if errors.Is(err, pgx.ErrNoRows) {
			return nil, status.Error(codes.FailedPrecondition, "event must be paused to resume")
		}
		return nil, DatabaseError(err)
	}
	return &pb.ResumeEventResponse{Event: EventDTO(updated)}, nil
}

// HandleEnd ends the live session.
func (h *LifecycleCommandHandler) HandleEnd(ctx context.Context, req *pb.EndEventRequest) (*pb.EndEventResponse, error) {
	if req.GetEventId() <= 0 {
		return nil, status.Error(codes.InvalidArgument, "event_id is required")
	}
	updated, err := db.New(h.tools.Pool).EndEvent(ctx, req.GetEventId())
	if err != nil {
		if errors.Is(err, pgx.ErrNoRows) {
			return nil, status.Error(codes.FailedPrecondition, "event must be live or paused to end")
		}
		return nil, DatabaseError(err)
	}
	h.playback.CancelAutoAdvance(ctx, req.GetEventId())
	return &pb.EndEventResponse{Event: EventDTO(updated)}, nil
}

// HandleDelete soft-deletes the event.
func (h *LifecycleCommandHandler) HandleDelete(ctx context.Context, req *pb.DeleteEventRequest) (*pb.DeleteEventResponse, error) {
	if req.GetEventId() <= 0 {
		return nil, status.Error(codes.InvalidArgument, "event_id is required")
	}
	deleted, err := db.New(h.tools.Pool).DeleteEvent(ctx, req.GetEventId())
	if err != nil {
		return nil, DatabaseError(err)
	}
	h.playback.CancelAutoAdvance(ctx, req.GetEventId())
	return &pb.DeleteEventResponse{Event: EventDTO(deleted)}, nil
}
