// Package event implémente le service "Music Track Vote" : une playlist en
// direct où les membres suggèrent des morceaux et votent pour la suite de la
// file d'écoute (docs/data-model.md §10).
package event

import (
	"context"
	"encoding/hex"
	"errors"
	"strconv"

	db "example.com/music-app/db/sqlc"
	pb "example.com/music-app/gen/go/music_room/v1"
	"example.com/music-app/internal/music_provider"
	songservice "example.com/music-app/internal/songs"
	"github.com/jackc/pgx/v5"
	"github.com/jackc/pgx/v5/pgconn"
	"github.com/jackc/pgx/v5/pgtype"
	"github.com/jackc/pgx/v5/pgxpool"
	"google.golang.org/grpc/codes"
	"google.golang.org/grpc/status"
)

type Service struct {
	pb.UnimplementedEventServiceServer
	pool   *pgxpool.Pool
	deezer *music_provider.DeezerClient
}

func NewService(pool *pgxpool.Pool, deezer *music_provider.DeezerClient) *Service {
	return &Service{pool: pool, deezer: deezer}
}

// beginTx démarre une transaction et retourne un Queries qui y est lié.
// L'appelant doit faire `defer tx.Rollback(ctx)` puis appeler commitTx en cas de succès.
func (s *Service) beginTx(ctx context.Context) (pgx.Tx, *db.Queries, error) {
	tx, err := s.pool.Begin(ctx)
	if err != nil {
		return nil, nil, status.Error(codes.Internal, "could not start transaction")
	}
	return tx, db.New(tx), nil
}

func commitTx(ctx context.Context, tx pgx.Tx, failureMsg string) error {
	if err := tx.Commit(ctx); err != nil {
		return status.Error(codes.Internal, failureMsg)
	}
	return nil
}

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
	})
	if err != nil {
		return nil, databaseError(err)
	}
	if err := queries.AddEventOwner(ctx, db.AddEventOwnerParams{
		EventID: created.ID, UserID: req.GetHostId(),
	}); err != nil {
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

	queueDto, err := s.listQueue(ctx, created.ID, req.GetHostId())
	if err != nil {
		return nil, err
	}
	return &pb.CreateEventResponse{Event: eventDTO(created), Queue: queueDto}, nil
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

	exists, err := queries.EventExists(ctx, req.GetEventId())
	if err != nil {
		return nil, databaseError(err)
	}
	if !exists {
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

	event, err := db.New(s.pool).GetEventByID(ctx, req.GetEventId())
	if err != nil {
		return nil, databaseError(err)
	}
	queueDto, err := s.listQueue(ctx, req.GetEventId(), req.GetUserId())
	if err != nil {
		return nil, err
	}
	return &pb.SuggestSongResponse{Event: eventDTO(event), Queue: queueDto}, nil
}

// CastVote enregistre un vote pour un morceau en attente. Zéro ligne affectée
// est un résultat normal (déjà voté, ou morceau plus en attente) : ce n'est
// pas une erreur, la file est simplement relue.
func (s *Service) CastVote(ctx context.Context, req *pb.CastVoteRequest) (*pb.CastVoteResponse, error) {
	if req.GetEventId() <= 0 || req.GetQueueEntryId() <= 0 || req.GetUserId() <= 0 {
		return nil, status.Error(codes.InvalidArgument, "event_id, queue_entry_id and user_id are required")
	}
	queries := db.New(s.pool)
	_, err := queries.CastQueueVote(ctx, db.CastQueueVoteParams{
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
	found, err := db.New(s.pool).GetEventByID(ctx, req.GetId())
	if err != nil {
		return nil, databaseError(err)
	}
	return &pb.GetMusicEventResponse{Event: eventDTO(found)}, nil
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

func songDTO(song db.Song) *pb.SongDTO {
	return &pb.SongDTO{
		Id: song.ID, DeezerSongId: song.DeezerSongID, Title: song.Title,
		DurationSeconds: int64(song.DurationSeconds), ArtistName: song.ArtistName,
		DeezerArtistId: song.DeezerArtistID.Int64, AlbumTitle: song.AlbumTitle,
		DeezerAlbumId: song.DeezerAlbumID.Int64, CoverUrl: song.CoverUrl.String,
		PreviewUrl: song.PreviewUrl.String, DeezerLink: song.DeezerLink.String,
	}
}

func eventDTO(e db.Event) *pb.MusicEventDTO {
	return &pb.MusicEventDTO{
		Id: e.ID, PublicId: hex.EncodeToString(e.PublicID.Bytes[:]), HostId: e.HostID,
		SourcePlaylistId: e.SourcePlaylistID.Int64, Name: e.Name, Description: e.Description.String,
		Visibility: string(e.Visibility), VoteLicense: string(e.VoteLicense), Status: string(e.Status),
		Revision: e.Revision, CreatedAt: e.CreatedAt.Time.Unix(), UpdatedAt: e.UpdatedAt.Time.Unix(),
	}
}

func validVisibility(value string) (string, error) {
	if value == "" {
		return "public", nil
	}
	if value != "public" && value != "private" {
		return "", status.Error(codes.InvalidArgument, "visibility must be public or private")
	}
	return value, nil
}

func validVoteLicense(value string) (string, error) {
	if value == "" {
		return "everyone", nil
	}
	// location_time requires venue/window fields not yet exposed on this API.
	if value != "everyone" && value != "invited_only" {
		return "", status.Error(codes.InvalidArgument, "vote_license must be everyone or invited_only")
	}
	return value, nil
}

// optionalNumeric convertit une coordonnée facultative en pgtype.Numeric.
// 0 est traité comme "non fourni", par cohérence avec le reste du code
// (added_by_id, source_playlist_id, ...).
func optionalNumeric(value float64) pgtype.Numeric {
	var n pgtype.Numeric
	if value == 0 {
		return n
	}
	_ = n.Scan(strconv.FormatFloat(value, 'f', 6, 64))
	return n
}

func databaseError(err error) error {
	if errors.Is(err, pgx.ErrNoRows) {
		return status.Error(codes.NotFound, "event or queue entry not found")
	}
	return status.Error(codes.Internal, "event database operation failed")
}
