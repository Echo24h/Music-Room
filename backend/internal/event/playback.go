package event

import (
	"context"
	"errors"

	db "example.com/music-app/db/sqlc"
	pb "example.com/music-app/gen/go/music_room/v1"
	"github.com/jackc/pgx/v5"
	"github.com/jackc/pgx/v5/pgtype"
	"google.golang.org/grpc/codes"
	"google.golang.org/grpc/status"
)

// GetEventPlayback est la "radio station" : ce qui joue actuellement pour cet
// événement, avec la position de lecture au moment de updated_at.
// Si aucun morceau n'est en cours, current_queue_entry_id vaut 0 et current_song est nil.
func (s *Service) GetEventPlayback(ctx context.Context, req *pb.GetEventPlaybackRequest) (*pb.GetEventPlaybackResponse, error) {
	if req.GetEventId() <= 0 {
		return nil, status.Error(codes.InvalidArgument, "event_id is required")
	}
	// event#can_view a déjà répondu, et l'événement existe : son UUID vient
	// d'être résolu.
	queries := db.New(s.pool)
	dto, err := s.loadPlaybackDTO(ctx, queries, req.GetEventId())
	if err != nil {
		return nil, err
	}
	// viewer_can_control : l'app n'affiche les commandes qu'à qui peut s'en
	// servir. Appareil 0 : seul l'hôte répond oui pour l'instant -- un délégué
	// tient sa licence sur un appareil, et l'appareil par lequel l'événement
	// joue n'est pas encore enregistré (docs/todo.md §4.3).
	event, err := queries.GetEventByID(ctx, req.GetEventId())
	if err != nil {
		return nil, databaseError(err)
	}
	canControl, err := s.canControlPlayback(ctx, queries, event, req.GetViewerId(), 0)
	if err != nil {
		return nil, err
	}
	return &pb.GetEventPlaybackResponse{Playback: dto, ViewerCanControl: canControl}, nil
}

// PlayNextInEventQueue termine le morceau en cours (s'il y en a un) et lance
// le morceau le mieux voté de la file, faisant réellement jouer la playlist
// en direct.
func (s *Service) PlayNextInEventQueue(ctx context.Context, req *pb.PlayNextInEventQueueRequest) (*pb.PlayNextInEventQueueResponse, error) {
	if req.GetEventId() <= 0 {
		return nil, status.Error(codes.InvalidArgument, "event_id is required")
	}
	queries := db.New(s.pool)
	event, err := queries.GetEventByID(ctx, req.GetEventId())
	if err != nil {
		return nil, databaseError(err)
	}
	canControl, err := s.canControlPlayback(ctx, queries, event, req.GetUserId(), req.GetDeviceId())
	if err != nil {
		return nil, err
	}
	if !canControl {
		return nil, status.Error(codes.PermissionDenied, "not allowed to control playback for this event")
	}

	playback, queueDto, err := s.playNext(ctx, req.GetEventId(), req.GetUserId(), false)
	if err != nil {
		return nil, err
	}
	return &pb.PlayNextInEventQueueResponse{Playback: playback, Queue: queueDto}, nil
}

// errAlreadyPlaying signale un no-op de playNext(onlyIfIdle=true) : la radio
// jouait déjà quelque chose, ce n'est pas une erreur pour l'appelant.
var errAlreadyPlaying = errors.New("event playback: already playing")

// autoStartIfIdle démarre la lecture si la radio est silencieuse (aucun
// morceau en cours), pour qu'un événement qui vient d'être créé ou dont la
// file vient de se vider reparte tout seul dès qu'un morceau devient
// disponible, sans qu'un client ait besoin d'appeler PlayNextInEventQueue à
// la main. Ne fait jamais rien si un morceau est déjà en cours ou en pause :
// un simple ajout à la file ne doit jamais couper ce qui joue.
func (s *Service) autoStartIfIdle(ctx context.Context, eventID, controllerUserID int64) *pb.EventPlaybackDTO {
	playback, _, err := s.playNext(ctx, eventID, controllerUserID, true)
	if err != nil {
		return nil // rien à jouer, ou déjà en cours : ce n'est qu'un coup de pouce.
	}
	return playback
}

// playNext contient la logique partagée entre l'appel manuel (RPC),
// l'avancement automatique du minuteur (scheduler.go) et le démarrage
// automatique d'une radio silencieuse (autoStartIfIdle ci-dessus). Si
// onlyIfIdle est vrai, elle ne touche à rien quand un morceau est déjà en
// cours et renvoie errAlreadyPlaying.
func (s *Service) playNext(ctx context.Context, eventID, controllerUserID int64, onlyIfIdle bool) (*pb.EventPlaybackDTO, []*pb.EventQueueEntryDTO, error) {
	tx, queries, err := s.beginTx(ctx)
	if err != nil {
		return nil, nil, err
	}
	defer tx.Rollback(ctx)

	// Verrouille la ligne : deux avancées concurrentes pour le même événement
	// (le minuteur d'auto-advance face à un skip manuel, ou deux suggestions
	// qui tentent toutes deux de démarrer une radio silencieuse) se
	// sérialisent au lieu de démarrer chacune un morceau.
	current, err := queries.GetEventPlaybackStateForUpdate(ctx, eventID)
	if err != nil {
		return nil, nil, databaseError(err)
	}
	if onlyIfIdle && current.CurrentEntryID.Valid {
		return nil, nil, errAlreadyPlaying
	}
	next, err := queries.GetNextQueuedEntry(ctx, eventID)
	if err != nil {
		if errors.Is(err, pgx.ErrNoRows) {
			// La file est à sec : si un morceau était en cours, on arrête
			// proprement la radio plutôt que de le laisser affiché comme
			// "en cours" avec une position qui dérive au-delà de sa durée.
			if current.CurrentEntryID.Valid {
				if err := queries.MarkQueueEntryPlayed(ctx, current.CurrentEntryID.Int64); err != nil {
					return nil, nil, databaseError(err)
				}
				if _, err := queries.StopEventPlayback(ctx, eventID); err != nil {
					return nil, nil, databaseError(err)
				}
				if err := commitTx(ctx, tx, "could not stop the event playback"); err != nil {
					return nil, nil, err
				}
				s.cancelAutoAdvance(eventID)
			}
			return nil, nil, status.Error(codes.FailedPrecondition, "the queue is empty")
		}
		return nil, nil, databaseError(err)
	}

	if current.CurrentEntryID.Valid {
		if err := queries.MarkQueueEntryPlayed(ctx, current.CurrentEntryID.Int64); err != nil {
			return nil, nil, databaseError(err)
		}
	}
	if err := queries.MarkQueueEntryPlaying(ctx, next.ID); err != nil {
		return nil, nil, databaseError(err)
	}
	playback, err := queries.StartEventPlayback(ctx, db.StartEventPlaybackParams{
		EventID: eventID, CurrentEntryID: pgtype.Int8{Int64: next.ID, Valid: true},
		ControllerUserID: controllerUserID,
	})
	if err != nil {
		return nil, nil, databaseError(err)
	}
	if err := commitTx(ctx, tx, "could not advance the event playback"); err != nil {
		return nil, nil, err
	}

	queueDto, err := s.listQueue(ctx, eventID, controllerUserID)
	if err != nil {
		return nil, nil, err
	}

	// Programme la fin de ce morceau : la radio avancera toute seule.
	s.scheduleAutoAdvance(eventID, remainingPlayback(0, next.Song.DurationSeconds))

	return playbackStateDTO(playback, &next.Song), queueDto, nil
}

// SetEventPlayback met en pause, reprend ou déplace la tête de lecture du
// morceau en cours.
func (s *Service) SetEventPlayback(ctx context.Context, req *pb.SetEventPlaybackRequest) (*pb.SetEventPlaybackResponse, error) {
	if req.GetEventId() <= 0 {
		return nil, status.Error(codes.InvalidArgument, "event_id is required")
	}
	queries := db.New(s.pool)
	event, err := queries.GetEventByID(ctx, req.GetEventId())
	if err != nil {
		return nil, databaseError(err)
	}
	canControl, err := s.canControlPlayback(ctx, queries, event, req.GetUserId(), req.GetDeviceId())
	if err != nil {
		return nil, err
	}
	if !canControl {
		return nil, status.Error(codes.PermissionDenied, "not allowed to control playback for this event")
	}

	if _, err := queries.SetEventPlaybackState(ctx, db.SetEventPlaybackStateParams{
		EventID: req.GetEventId(), IsPaused: req.GetIsPaused(), PositionMs: req.GetPositionMs(),
		ControllerUserID: req.GetUserId(),
	}); err != nil {
		return nil, databaseError(err)
	}

	row, err := queries.GetEventPlaybackState(ctx, req.GetEventId())
	if err != nil {
		return nil, databaseError(err)
	}
	if !row.CurrentEntryID.Valid || row.IsPaused {
		s.cancelAutoAdvance(req.GetEventId())
		return &pb.SetEventPlaybackResponse{Playback: playbackStateDTO(row, nil)}, nil
	}
	song, err := queries.GetQueueEntrySong(ctx, row.CurrentEntryID.Int64)
	if err != nil {
		return nil, databaseError(err)
	}
	s.scheduleAutoAdvance(req.GetEventId(), remainingPlayback(row.PositionMs, song.DurationSeconds))
	return &pb.SetEventPlaybackResponse{Playback: playbackStateDTO(row, &song)}, nil
}

// loadPlaybackDTO charge l'état de lecture puis, s'il y a un morceau courant,
// le récupère séparément (pas de LEFT JOIN à scanner en NULL).
func (s *Service) loadPlaybackDTO(ctx context.Context, queries *db.Queries, eventID int64) (*pb.EventPlaybackDTO, error) {
	row, err := queries.GetEventPlaybackState(ctx, eventID)
	if err != nil {
		return nil, databaseError(err)
	}
	if !row.CurrentEntryID.Valid {
		return playbackStateDTO(row, nil), nil
	}
	song, err := queries.GetQueueEntrySong(ctx, row.CurrentEntryID.Int64)
	if err != nil {
		return nil, databaseError(err)
	}
	return playbackStateDTO(row, &song), nil
}

// playbackStateDTO convertit un état de lecture, avec le morceau courant s'il
// y en a un (nil sinon).
func playbackStateDTO(p db.EventPlaybackState, song *db.Song) *pb.EventPlaybackDTO {
	dto := &pb.EventPlaybackDTO{
		EventId: p.EventID, CurrentQueueEntryId: p.CurrentEntryID.Int64, IsPaused: p.IsPaused,
		PositionMs: p.PositionMs, ControllerUserId: p.ControllerUserID.Int64,
		StartedAt: unixOrZero(p.StartedAt), UpdatedAt: unixOrZero(p.UpdatedAt),
	}
	if song != nil {
		dto.CurrentSong = songDTO(*song)
	}
	return dto
}

func unixOrZero(t pgtype.Timestamptz) int64 {
	if !t.Valid {
		return 0
	}
	return t.Time.Unix()
}
