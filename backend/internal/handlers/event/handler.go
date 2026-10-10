package event

import (
	"context"

	dobermann_gen "example.com/music-app/gen/dobermann_gen"
	pb "example.com/music-app/gen/go/music_room/v1"
	"example.com/music-app/internal/handlers/event/commands"
	"example.com/music-app/internal/handlers/event/queries"
	"example.com/music-app/internal/repositories"
	"example.com/music-app/internal/toolbox"
	"github.com/TomWeimer/Dobermann"
)

var _ dobermann_gen.EventServiceHandlers = (*Handler)(nil)

// Handler implements dobermann_gen.EventServiceHandlers by routing through decoupled commands and queries.
type Handler struct {
	tools *toolbox.Toolbox

	// Command handlers
	createEventHandler *commands.CreateEventHandler
	queueHandler       *commands.QueueCommandHandler
	playbackHandler    *commands.PlaybackCommandHandler
	lifecycleHandler   *commands.LifecycleCommandHandler
	membershipHandler  *commands.MembershipCommandHandler

	// Query handlers
	getEventHandler      *queries.GetEventHandler
	queuePlaybackHandler *queries.QueuePlaybackQueryHandler

	// Stream
	streamer *StreamSynchronizer
}

// NewHandler constructs a unified EventService handler without intermediate service layers.
func NewHandler(tools *toolbox.Toolbox, repo *repositories.EventRepository) *Handler {
	playbackHandler := commands.NewPlaybackCommandHandler(tools, repo)
	queueHandler := commands.NewQueueCommandHandler(tools, repo, playbackHandler)
	createEventHandler := commands.NewCreateEventHandler(tools, repo, playbackHandler)
	lifecycleHandler := commands.NewLifecycleCommandHandler(tools, repo, playbackHandler)
	membershipHandler := commands.NewMembershipCommandHandler(tools, repo)

	getEventHandler := queries.NewGetEventHandler(tools)
	queuePlaybackHandler := queries.NewQueuePlaybackQueryHandler(tools, playbackHandler)

	streamer := NewStreamSynchronizer(queueHandler, playbackHandler)

	return &Handler{
		tools:                tools,
		createEventHandler:   createEventHandler,
		queueHandler:         queueHandler,
		playbackHandler:      playbackHandler,
		lifecycleHandler:     lifecycleHandler,
		membershipHandler:    membershipHandler,
		getEventHandler:      getEventHandler,
		queuePlaybackHandler: queuePlaybackHandler,
		streamer:             streamer,
	}
}

// HandleAutoAdvance delegates delayed scheduler track advancement callback.
func (h *Handler) HandleAutoAdvance(ctx context.Context, itemID string) error {
	return h.playbackHandler.HandleAutoAdvance(ctx, itemID)
}

func (h *Handler) HandleSynchronizeEvent(ctx context.Context, stream dobermann.FeatureStream) error {
	return h.streamer.Synchronize(ctx, stream)
}

func (h *Handler) HandleGetMusicEvents(ctx context.Context, req *pb.GetMusicEventsRequest) (*pb.GetMusicEventsResponse, error) {
	return h.getEventHandler.HandleGetMusicEvents(ctx, req)
}

func (h *Handler) HandleGetMusicEvent(ctx context.Context, req *pb.GetMusicEventRequest) (*pb.GetMusicEventResponse, error) {
	return h.getEventHandler.HandleGetMusicEvent(ctx, req)
}

func (h *Handler) HandleInviteToEvent(ctx context.Context, req *pb.InviteToEventRequest) (*pb.InviteToEventResponse, error) {
	return h.membershipHandler.HandleInvite(ctx, req)
}

func (h *Handler) HandleListEventMembers(ctx context.Context, req *pb.ListEventMembersRequest) (*pb.ListEventMembersResponse, error) {
	return h.getEventHandler.HandleListEventMembers(ctx, req)
}

func (h *Handler) HandleSetEventVoteLicense(ctx context.Context, req *pb.SetEventVoteLicenseRequest) (*pb.SetEventVoteLicenseResponse, error) {
	return h.membershipHandler.HandleSetVoteLicense(ctx, req)
}

func (h *Handler) HandleCreateEvent(ctx context.Context, req *pb.CreateEventRequest) (*pb.CreateEventResponse, error) {
	return h.createEventHandler.Handle(ctx, req)
}

func (h *Handler) HandleSuggestSong(ctx context.Context, req *pb.SuggestSongRequest) (*pb.SuggestSongResponse, error) {
	return h.queueHandler.HandleSuggestSong(ctx, req)
}

func (h *Handler) HandleCastVote(ctx context.Context, req *pb.CastVoteRequest) (*pb.CastVoteResponse, error) {
	return h.queueHandler.HandleCastVote(ctx, req)
}

func (h *Handler) HandleListEventQueue(ctx context.Context, req *pb.ListEventQueueRequest) (*pb.ListEventQueueResponse, error) {
	return h.queuePlaybackHandler.HandleListEventQueue(ctx, req)
}

func (h *Handler) HandleRemoveQueueEntry(ctx context.Context, req *pb.RemoveQueueEntryRequest) (*pb.RemoveQueueEntryResponse, error) {
	return h.queueHandler.HandleRemoveQueueEntry(ctx, req)
}

func (h *Handler) HandleGetEventPlayback(ctx context.Context, req *pb.GetEventPlaybackRequest) (*pb.GetEventPlaybackResponse, error) {
	return h.queuePlaybackHandler.HandleGetEventPlayback(ctx, req)
}

func (h *Handler) HandlePlayNextInEventQueue(ctx context.Context, req *pb.PlayNextInEventQueueRequest) (*pb.PlayNextInEventQueueResponse, error) {
	return h.playbackHandler.HandlePlayNext(ctx, req)
}

func (h *Handler) HandleSetEventPlayback(ctx context.Context, req *pb.SetEventPlaybackRequest) (*pb.SetEventPlaybackResponse, error) {
	return h.playbackHandler.HandleSetPlayback(ctx, req)
}

func (h *Handler) HandleGetEventRecap(ctx context.Context, req *pb.GetEventRecapRequest) (*pb.GetEventRecapResponse, error) {
	return h.queuePlaybackHandler.HandleGetEventRecap(ctx, req)
}

func (h *Handler) HandleStartEvent(ctx context.Context, req *pb.StartEventRequest) (*pb.StartEventResponse, error) {
	return h.lifecycleHandler.HandleStart(ctx, req)
}

func (h *Handler) HandlePauseEvent(ctx context.Context, req *pb.PauseEventRequest) (*pb.PauseEventResponse, error) {
	return h.lifecycleHandler.HandlePause(ctx, req)
}

func (h *Handler) HandleResumeEvent(ctx context.Context, req *pb.ResumeEventRequest) (*pb.ResumeEventResponse, error) {
	return h.lifecycleHandler.HandleResume(ctx, req)
}

func (h *Handler) HandleEndEvent(ctx context.Context, req *pb.EndEventRequest) (*pb.EndEventResponse, error) {
	return h.lifecycleHandler.HandleEnd(ctx, req)
}

func (h *Handler) HandleDeleteEvent(ctx context.Context, req *pb.DeleteEventRequest) (*pb.DeleteEventResponse, error) {
	return h.lifecycleHandler.HandleDelete(ctx, req)
}
