package queries

import (
	"context"

	db "example.com/music-app/db/sqlc"
	pb "example.com/music-app/gen/go/music_room/v1"
	"example.com/music-app/internal/handlers/event/commands"
	"example.com/music-app/internal/toolbox"
	"google.golang.org/grpc/codes"
	"google.golang.org/grpc/status"
)

// QueuePlaybackQueryHandler handles queries for queue entries, active playback state, and event recaps.
type QueuePlaybackQueryHandler struct {
	tools    *toolbox.Toolbox
	playback *commands.PlaybackCommandHandler
}

// NewQueuePlaybackQueryHandler creates a new QueuePlaybackQueryHandler.
func NewQueuePlaybackQueryHandler(tools *toolbox.Toolbox, playback *commands.PlaybackCommandHandler) *QueuePlaybackQueryHandler {
	return &QueuePlaybackQueryHandler{tools: tools, playback: playback}
}

// HandleListEventQueue returns all tracks currently waiting in the vote queue.
func (h *QueuePlaybackQueryHandler) HandleListEventQueue(ctx context.Context, req *pb.ListEventQueueRequest) (*pb.ListEventQueueResponse, error) {
	if req.GetEventId() <= 0 {
		return nil, status.Error(codes.InvalidArgument, "event_id is required")
	}
	queueDto, err := h.playback.ListQueue(ctx, req.GetEventId(), req.GetViewerId())
	if err != nil {
		return nil, err
	}
	return &pb.ListEventQueueResponse{Queue: queueDto}, nil
}

// HandleGetEventPlayback retrieves current track position and control permissions.
func (h *QueuePlaybackQueryHandler) HandleGetEventPlayback(ctx context.Context, req *pb.GetEventPlaybackRequest) (*pb.GetEventPlaybackResponse, error) {
	if req.GetEventId() <= 0 {
		return nil, status.Error(codes.InvalidArgument, "event_id is required")
	}
	queries := db.New(h.tools.Pool)
	dto, err := h.playback.LoadPlaybackDTO(ctx, queries, req.GetEventId())
	if err != nil {
		return nil, err
	}
	ev, err := queries.GetEventByID(ctx, req.GetEventId())
	if err != nil {
		return nil, commands.DatabaseError(err)
	}
	canControl, err := commands.CanControlPlayback(ctx, queries, ev, req.GetViewerId(), 0)
	if err != nil {
		return nil, err
	}
	return &pb.GetEventPlaybackResponse{Playback: dto, ViewerCanControl: canControl}, nil
}

// HandleGetEventRecap compiles recap totals and played tracks list.
func (h *QueuePlaybackQueryHandler) HandleGetEventRecap(ctx context.Context, req *pb.GetEventRecapRequest) (*pb.GetEventRecapResponse, error) {
	if req.GetEventId() <= 0 {
		return nil, status.Error(codes.InvalidArgument, "event_id is required")
	}
	queries := db.New(h.tools.Pool)
	rows, err := queries.ListEventPlayedEntries(ctx, req.GetEventId())
	if err != nil {
		return nil, commands.DatabaseError(err)
	}
	totals, err := queries.GetEventRecapTotals(ctx, req.GetEventId())
	if err != nil {
		return nil, commands.DatabaseError(err)
	}
	played := make([]*pb.EventPlayedSongDTO, len(rows))
	for i, row := range rows {
		played[i] = &pb.EventPlayedSongDTO{
			Song:            commands.SongDTO(row.Song),
			VoteCount:       int64(row.VoteCount),
			PlayedAt:        commands.UnixOrZero(row.PlayedAt),
			Skipped:         row.Status == db.QueueEntryStatusSkipped,
			SuggestedByName: row.SuggestedByName,
		}
	}
	return &pb.GetEventRecapResponse{
		Played:         played,
		VotesCast:      totals.VotesCast,
		SongsSuggested: totals.SongsSuggested,
		Participants:   totals.Participants,
		Members:        totals.Members,
	}, nil
}
