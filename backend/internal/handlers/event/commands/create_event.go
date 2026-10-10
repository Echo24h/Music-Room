package commands

import (
	"context"
	"time"

	db "example.com/music-app/db/sqlc"
	pb "example.com/music-app/gen/go/music_room/v1"
	"example.com/music-app/internal/repositories"
	"example.com/music-app/internal/toolbox"
	"github.com/jackc/pgx/v5/pgtype"
	"google.golang.org/grpc/codes"
	"google.golang.org/grpc/status"
)

// CreateEventHandler creates live voting events seeded from optional playlists.
type CreateEventHandler struct {
	tools    *toolbox.Toolbox
	repo     *repositories.EventRepository
	playback *PlaybackCommandHandler
}

// NewCreateEventHandler creates a new CreateEventHandler.
func NewCreateEventHandler(tools *toolbox.Toolbox, repo *repositories.EventRepository, playback *PlaybackCommandHandler) *CreateEventHandler {
	return &CreateEventHandler{tools: tools, repo: repo, playback: playback}
}

// Handle executes the event creation command.
func (h *CreateEventHandler) Handle(ctx context.Context, req *pb.CreateEventRequest) (*pb.CreateEventResponse, error) {
	if req.GetHostId() <= 0 || req.GetName() == "" {
		return nil, status.Error(codes.InvalidArgument, "host_id and name are required")
	}
	visibility, err := ValidVisibility(req.GetVisibility())
	if err != nil {
		return nil, err
	}
	voteLicense, err := ValidVoteLicense(req.GetVoteLicense())
	if err != nil {
		return nil, err
	}
	startsAt, endsAt, err := EventWindow(req.GetStartsAt(), req.GetEndsAt(), time.Now())
	if err != nil {
		return nil, err
	}
	venueLatitude := OptionalNumeric(req.GetVenueLatitude())
	venueLongitude := OptionalNumeric(req.GetVenueLongitude())
	windowStart, err := ParseVoteWindowTime(req.GetVoteWindowStart())
	if err != nil {
		return nil, err
	}
	windowEnd, err := ParseVoteWindowTime(req.GetVoteWindowEnd())
	if err != nil {
		return nil, err
	}
	if voteLicense == string(db.VoteLicenseLocationTime) {
		hasVenue := venueLatitude.Valid && venueLongitude.Valid && req.GetVenueRadiusMeters() > 0
		hasWindow := windowStart.Valid && windowEnd.Valid && req.GetVoteWindowTimezone() != ""
		if err := RequireVenueAndWindow(hasVenue, hasWindow); err != nil {
			return nil, err
		}
	}

	queries := db.New(h.tools.Pool)
	var sourceSongIDs []int64
	if req.GetSourcePlaylistId() > 0 {
		sourceSongs, err := queries.GetPlaylistSongsByPlaylistID(ctx, req.GetSourcePlaylistId())
		if err != nil {
			return nil, DatabaseError(err)
		}
		sourceSongIDs = make([]int64, len(sourceSongs))
		for i, song := range sourceSongs {
			sourceSongIDs[i] = song.SongID
		}
	}

	created, err := h.repo.Create(ctx, repositories.EventCreateParams{
		Insert: db.CreateEventSimpleParams{
			PublicID:           pgtype.Text{String: req.GetEventPublicId(), Valid: req.GetEventPublicId() != ""},
			HostID:             req.GetHostId(),
			SourcePlaylistID:   req.GetSourcePlaylistId(),
			Name:               req.GetName(),
			Description:        req.GetDescription(),
			Visibility:         db.ResourceVisibility(visibility),
			VoteLicense:        db.VoteLicense(voteLicense),
			VenueLatitude:      venueLatitude,
			VenueLongitude:     venueLongitude,
			VenueRadiusMeters:  req.GetVenueRadiusMeters(),
			VoteWindowStart:    windowStart,
			VoteWindowEnd:      windowEnd,
			VoteWindowTimezone: req.GetVoteWindowTimezone(),
			StartsAt:           startsAt,
			EndsAt:             endsAt,
		},
		SourceSongIDs: sourceSongIDs,
	})
	if err != nil {
		return nil, DatabaseError(err)
	}

	playback := h.playback.AutoStartIfIdle(ctx, created.ID, req.GetHostId())
	queueDto, err := h.playback.ListQueue(ctx, created.ID, req.GetHostId())
	if err != nil {
		return nil, err
	}

	return &pb.CreateEventResponse{
		Event:    EventDTO(created),
		Playback: playback,
		Queue:    queueDto,
	}, nil
}
