package event

import (
	"context"
	"errors"

	db "example.com/music-app/db/sqlc"
	pb "example.com/music-app/gen/go/music_room/v1"
	songservice "example.com/music-app/internal/songs"
	"github.com/jackc/pgx/v5"
	"github.com/jackc/pgx/v5/pgconn"
	"google.golang.org/grpc/codes"
	"google.golang.org/grpc/status"
)

// CreateEvent démarre une playlist en direct. Si source_playlist_id est
// fourni, la file de vote est initialisée avec les morceaux de cette
// playlist.
func (s *Service) CreateEvent(ctx context.Context, req *pb.CreateEventRequest) (*pb.CreateEventResponse, error) {
	if req.GetHostId() <= 0 || req.GetName() == "" {
		return nil, status.Error(codes.InvalidArgument, "host_id and name are required")
	}
	visibility, err := validVisibility(req.GetVisibility())
	if err != nil {
		return nil, err
	}
	voteLicense, err := validVoteLicense(req.GetVoteLicense())
	if err != nil {
		return nil, err
	}
	venueLatitude := optionalNumeric(req.GetVenueLatitude())
	venueLongitude := optionalNumeric(req.GetVenueLongitude())
	windowStart, err := parseVoteWindowTime(req.GetVoteWindowStart())
	if err != nil {
		return nil, err
	}
	windowEnd, err := parseVoteWindowTime(req.GetVoteWindowEnd())
	if err != nil {
		return nil, err
	}
	if voteLicense == string(db.VoteLicenseLocationTime) {
		hasVenue := venueLatitude.Valid && venueLongitude.Valid && req.GetVenueRadiusMeters() > 0
		hasWindow := windowStart.Valid && windowEnd.Valid && req.GetVoteWindowTimezone() != ""
		if err := requireVenueAndWindow(hasVenue, hasWindow); err != nil {
			return nil, err
		}
	}

	tx, queries, err := s.beginTx(ctx)
	if err != nil {
		return nil, err
	}
	defer tx.Rollback(ctx)

	hostExists, err := queries.UserExists(ctx, req.GetHostId())
	if err != nil {
		return nil, databaseError(err)
	}
	if !hostExists {
		return nil, status.Error(codes.NotFound, "host not found")
	}

	var sourceSongs []db.GetPlaylistSongsByPlaylistIDRow
	if req.GetSourcePlaylistId() > 0 {
		if _, err := queries.GetPlaylistByID(ctx, req.GetSourcePlaylistId()); err != nil {
			return nil, databaseError(err)
		}
		sourceSongs, err = queries.GetPlaylistSongsByPlaylistID(ctx, req.GetSourcePlaylistId())
		if err != nil {
			return nil, databaseError(err)
		}
	}

	created, err := queries.CreateEventSimple(ctx, db.CreateEventSimpleParams{
		HostID: req.GetHostId(), SourcePlaylistID: req.GetSourcePlaylistId(),
		Name: req.GetName(), Description: req.GetDescription(),
		Visibility: db.ResourceVisibility(visibility), VoteLicense: db.VoteLicense(voteLicense),
		VenueLatitude: venueLatitude, VenueLongitude: venueLongitude, VenueRadiusMeters: req.GetVenueRadiusMeters(),
		VoteWindowStart: windowStart, VoteWindowEnd: windowEnd, VoteWindowTimezone: req.GetVoteWindowTimezone(),
	})
	if err != nil {
		return nil, databaseError(err)
	}
	if err := queries.AddEventOwner(ctx, db.AddEventOwnerParams{
		EventID: created.ID, UserID: req.GetHostId(),
	}); err != nil {
		return nil, databaseError(err)
	}
	if err := queries.CreateEventPlaybackState(ctx, created.ID); err != nil {
		return nil, databaseError(err)
	}

	for _, song := range sourceSongs {
		if _, err := queries.SuggestSongToQueue(ctx, db.SuggestSongToQueueParams{
			EventID: created.ID, SongID: song.SongID, SuggestedByID: req.GetHostId(),
		}); err != nil {
			return nil, databaseError(err)
		}
	}

	if err := commitTx(ctx, tx, "could not save event"); err != nil {
		return nil, err
	}

	// Seeded from a playlist: let the radio start playing right away instead
	// of sitting silent until a client remembers to call
	// PlayNextInEventQueue.
	playback := s.autoStartIfIdle(ctx, created.ID, req.GetHostId())

	queueDto, err := s.listQueue(ctx, created.ID, req.GetHostId())
	if err != nil {
		return nil, err
	}
	return &pb.CreateEventResponse{Event: eventDTO(created), Queue: queueDto, Playback: playback}, nil
}

// SuggestSong ajoute un morceau à la file de vote en direct, en le récupérant
// depuis Deezer et en le mettant en cache si nécessaire (même logique que
// AddSongToPlaylist).
func (s *Service) SuggestSong(ctx context.Context, req *pb.SuggestSongRequest) (*pb.SuggestSongResponse, error) {
	if req.GetEventId() <= 0 || req.GetDeezerSongId() <= 0 {
		return nil, status.Error(codes.InvalidArgument, "event_id and deezer_song_id are required")
	}
	tx, queries, err := s.beginTx(ctx)
	if err != nil {
		return nil, err
	}
	defer tx.Rollback(ctx)

	event, err := queries.GetEventByID(ctx, req.GetEventId())
	if err != nil {
		return nil, databaseError(err)
	}
	canView, err := s.canViewEvent(ctx, queries, event, req.GetUserId())
	if err != nil {
		return nil, err
	}
	if !canView {
		return nil, status.Error(codes.NotFound, "event not found")
	}

	songService := songservice.NewService(s.deezer, tx)
	storedSong, err := songService.GetSongByDeezerID(ctx, req.GetDeezerSongId())
	if err != nil {
		storedSong, err = songService.AddSongFromDeezer(ctx, req.GetDeezerSongId())
		if err != nil {
			return nil, status.Errorf(codes.Internal, "could not add song from Deezer: %v", err)
		}
	}

	if _, err := queries.SuggestSongToQueue(ctx, db.SuggestSongToQueueParams{
		EventID: req.GetEventId(), SongID: storedSong.ID, SuggestedByID: req.GetUserId(),
	}); err != nil {
		var pgErr *pgconn.PgError
		if errors.As(err, &pgErr) && pgErr.Code == "23505" {
			return nil, status.Error(codes.AlreadyExists, "song already queued for this event")
		}
		return nil, databaseError(err)
	}
	if err := commitTx(ctx, tx, "could not save queue entry"); err != nil {
		return nil, err
	}

	// The radio may have been sitting silent (fresh event, or a queue that
	// just ran dry): a new suggestion is a good reason to start it right
	// away rather than making the client call PlayNextInEventQueue itself.
	playback := s.autoStartIfIdle(ctx, req.GetEventId(), req.GetUserId())

	queueDto, err := s.listQueue(ctx, req.GetEventId(), req.GetUserId())
	if err != nil {
		return nil, err
	}
	return &pb.SuggestSongResponse{Event: eventDTO(event), Queue: queueDto, Playback: playback}, nil
}

// CastVote enregistre un vote pour un morceau en attente. Zéro ligne affectée
// est un résultat normal (déjà voté, ou morceau plus en attente) : ce n'est
// pas une erreur, la file est simplement relue.
func (s *Service) CastVote(ctx context.Context, req *pb.CastVoteRequest) (*pb.CastVoteResponse, error) {
	if req.GetEventId() <= 0 || req.GetQueueEntryId() <= 0 || req.GetUserId() <= 0 {
		return nil, status.Error(codes.InvalidArgument, "event_id, queue_entry_id and user_id are required")
	}
	queries := db.New(s.pool)
	event, err := queries.GetEventByID(ctx, req.GetEventId())
	if err != nil {
		return nil, databaseError(err)
	}
	canView, err := s.canViewEvent(ctx, queries, event, req.GetUserId())
	if err != nil {
		return nil, err
	}
	if !canView {
		return nil, status.Error(codes.NotFound, "event not found")
	}
	canVote, err := s.canVoteInEvent(ctx, queries, event, req.GetUserId(), req.GetVoterLatitude(), req.GetVoterLongitude())
	if err != nil {
		return nil, err
	}
	if !canVote {
		return nil, status.Error(codes.PermissionDenied, "not allowed to vote in this event")
	}

	_, err = queries.CastQueueVote(ctx, db.CastQueueVoteParams{
		QueueEntryID:   req.GetQueueEntryId(),
		UserID:         req.GetUserId(),
		VoterLatitude:  optionalNumeric(req.GetVoterLatitude()),
		VoterLongitude: optionalNumeric(req.GetVoterLongitude()),
	})
	accepted := true
	if err != nil {
		if errors.Is(err, pgx.ErrNoRows) {
			accepted = false
		} else {
			return nil, databaseError(err)
		}
	}

	queueDto, err := s.listQueue(ctx, req.GetEventId(), req.GetUserId())
	if err != nil {
		return nil, err
	}
	return &pb.CastVoteResponse{Accepted: accepted, Queue: queueDto}, nil
}

// ListEventQueue lit la file de vote en direct, triée par nombre de votes
// puis par ordre d'arrivée à ce score (event_queue_entries_ranking_idx).
func (s *Service) ListEventQueue(ctx context.Context, req *pb.ListEventQueueRequest) (*pb.ListEventQueueResponse, error) {
	if req.GetEventId() <= 0 {
		return nil, status.Error(codes.InvalidArgument, "event_id is required")
	}
	queries := db.New(s.pool)
	event, err := queries.GetEventByID(ctx, req.GetEventId())
	if err != nil {
		return nil, databaseError(err)
	}
	canView, err := s.canViewEvent(ctx, queries, event, req.GetViewerId())
	if err != nil {
		return nil, err
	}
	if !canView {
		return nil, status.Error(codes.NotFound, "event not found")
	}
	queueDto, err := s.listQueue(ctx, req.GetEventId(), req.GetViewerId())
	if err != nil {
		return nil, err
	}
	return &pb.ListEventQueueResponse{Queue: queueDto}, nil
}

func (s *Service) GetMusicEvent(ctx context.Context, req *pb.GetMusicEventRequest) (*pb.GetMusicEventResponse, error) {
	if req.GetId() <= 0 {
		return nil, status.Error(codes.InvalidArgument, "id is required")
	}
	queries := db.New(s.pool)
	found, err := queries.GetEventByID(ctx, req.GetId())
	if err != nil {
		return nil, databaseError(err)
	}
	canView, err := s.canViewEvent(ctx, queries, found, req.GetViewerId())
	if err != nil {
		return nil, err
	}
	if !canView {
		return nil, status.Error(codes.NotFound, "event not found")
	}
	return &pb.GetMusicEventResponse{Event: eventDTO(found)}, nil
}

// InviteToEvent ajoute invitee_user_id aux invités d'un événement, pour
// qu'il puisse le trouver et voter même si l'événement est privé (V.2.1 :
// "invited users are the only ones who can find the event and vote"). Seul
// l'hôte peut inviter ; pas de flux d'acceptation séparé, le sujet ne
// décrit que des "invited users", jamais une invitation en attente.
func (s *Service) InviteToEvent(ctx context.Context, req *pb.InviteToEventRequest) (*pb.InviteToEventResponse, error) {
	if req.GetEventId() <= 0 || req.GetInviterUserId() <= 0 || req.GetInviteeUserId() <= 0 {
		return nil, status.Error(codes.InvalidArgument, "event_id, inviter_user_id and invitee_user_id are required")
	}
	queries := db.New(s.pool)
	event, err := queries.GetEventByID(ctx, req.GetEventId())
	if err != nil {
		return nil, databaseError(err)
	}
	if event.HostID != req.GetInviterUserId() {
		return nil, status.Error(codes.PermissionDenied, "only the host can invite users to this event")
	}
	inviteeExists, err := queries.UserExists(ctx, req.GetInviteeUserId())
	if err != nil {
		return nil, databaseError(err)
	}
	if !inviteeExists {
		return nil, status.Error(codes.NotFound, "invitee not found")
	}
	if err := queries.AddEventMember(ctx, db.AddEventMemberParams{
		EventID: req.GetEventId(), UserID: req.GetInviteeUserId(),
	}); err != nil {
		return nil, databaseError(err)
	}
	return &pb.InviteToEventResponse{}, nil
}

// ListEventMembers liste les membres d'un événement (l'hôte inclus), pour
// qu'un appelant puisse savoir qui est invité à un événement privé.
func (s *Service) ListEventMembers(ctx context.Context, req *pb.ListEventMembersRequest) (*pb.ListEventMembersResponse, error) {
	if req.GetEventId() <= 0 {
		return nil, status.Error(codes.InvalidArgument, "event_id is required")
	}
	queries := db.New(s.pool)
	event, err := queries.GetEventByID(ctx, req.GetEventId())
	if err != nil {
		return nil, databaseError(err)
	}
	canView, err := s.canViewEvent(ctx, queries, event, req.GetViewerId())
	if err != nil {
		return nil, err
	}
	if !canView {
		return nil, status.Error(codes.NotFound, "event not found")
	}
	rows, err := queries.ListEventMembers(ctx, req.GetEventId())
	if err != nil {
		return nil, databaseError(err)
	}
	members := make([]*pb.EventMemberDTO, len(rows))
	for i, row := range rows {
		members[i] = &pb.EventMemberDTO{
			UserId: row.UserID, DisplayName: row.DisplayName,
			Role: string(row.Role), JoinedAt: row.JoinedAt.Time.Unix(),
		}
	}
	return &pb.ListEventMembersResponse{Members: members}, nil
}

// SetEventVoteLicense change la licence de vote (et son lieu/créneau pour
// location_time) après création. Réservé à l'hôte.
func (s *Service) SetEventVoteLicense(ctx context.Context, req *pb.SetEventVoteLicenseRequest) (*pb.SetEventVoteLicenseResponse, error) {
	if req.GetEventId() <= 0 || req.GetUserId() <= 0 {
		return nil, status.Error(codes.InvalidArgument, "event_id and user_id are required")
	}
	voteLicense, err := validVoteLicense(req.GetVoteLicense())
	if err != nil {
		return nil, err
	}
	venueLatitude := optionalNumeric(req.GetVenueLatitude())
	venueLongitude := optionalNumeric(req.GetVenueLongitude())
	windowStart, err := parseVoteWindowTime(req.GetVoteWindowStart())
	if err != nil {
		return nil, err
	}
	windowEnd, err := parseVoteWindowTime(req.GetVoteWindowEnd())
	if err != nil {
		return nil, err
	}
	if voteLicense == string(db.VoteLicenseLocationTime) {
		hasVenue := venueLatitude.Valid && venueLongitude.Valid && req.GetVenueRadiusMeters() > 0
		hasWindow := windowStart.Valid && windowEnd.Valid && req.GetVoteWindowTimezone() != ""
		if err := requireVenueAndWindow(hasVenue, hasWindow); err != nil {
			return nil, err
		}
	}

	queries := db.New(s.pool)
	event, err := queries.GetEventByID(ctx, req.GetEventId())
	if err != nil {
		return nil, databaseError(err)
	}
	if event.HostID != req.GetUserId() {
		return nil, status.Error(codes.PermissionDenied, "only the host can change this event's vote license")
	}
	updated, err := queries.SetEventVoteLicense(ctx, db.SetEventVoteLicenseParams{
		ID: req.GetEventId(), VoteLicense: db.VoteLicense(voteLicense),
		VenueLatitude: venueLatitude, VenueLongitude: venueLongitude, VenueRadiusMeters: req.GetVenueRadiusMeters(),
		VoteWindowStart: windowStart, VoteWindowEnd: windowEnd, VoteWindowTimezone: req.GetVoteWindowTimezone(),
	})
	if err != nil {
		return nil, databaseError(err)
	}
	return &pb.SetEventVoteLicenseResponse{Event: eventDTO(updated)}, nil
}

// GetMusicEvents liste les playlists en direct dont l'utilisateur est l'hôte.
func (s *Service) GetMusicEvents(ctx context.Context, req *pb.GetMusicEventsRequest) (*pb.GetMusicEventsResponse, error) {
	if req.GetUserId() <= 0 {
		return nil, status.Error(codes.InvalidArgument, "user_id is required")
	}
	found, err := db.New(s.pool).ListEventsByHost(ctx, req.GetUserId())
	if err != nil {
		return nil, databaseError(err)
	}
	events := make([]*pb.MusicEventDTO, len(found))
	for i, e := range found {
		events[i] = eventDTO(e)
	}
	return &pb.GetMusicEventsResponse{Events: events}, nil
}

// listQueue charge la file de vote d'un événement, déjà convertie en DTO.
func (s *Service) listQueue(ctx context.Context, eventID, viewerID int64) ([]*pb.EventQueueEntryDTO, error) {
	rows, err := db.New(s.pool).ListEventQueue(ctx, db.ListEventQueueParams{
		EventID: eventID, ViewerID: viewerID,
	})
	if err != nil {
		return nil, databaseError(err)
	}
	dtos := make([]*pb.EventQueueEntryDTO, len(rows))
	for i, row := range rows {
		dtos[i] = &pb.EventQueueEntryDTO{
			Id: row.ID, EventId: eventID, VoteCount: int64(row.VoteCount),
			ScoreReachedAt: row.ScoreReachedAt.Time.Unix(), SuggestedById: row.SuggestedByID.Int64,
			ViewerHasVoted: row.ViewerHasVoted, Song: songDTO(row.Song),
		}
	}
	return dtos, nil
}
