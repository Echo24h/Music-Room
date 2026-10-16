// Lifecycle: scheduled -> live -> paused <-> live -> ended, `ended` terminal,
// and any of the first three -> ended through EndEvent
// (docs/permissions.md §13, docs/todo.md §3). event#can_change_status (host
// or admin) is already checked by the interceptor before any handler below
// runs; each query in db/query/events.sql is its own compare-and-swap on the
// legal source state(s), so the only thing left to decide here is which
// error a rejected transition surfaces as: FailedPrecondition, the same code
// MoveSongInPlaylist uses for a stale base_revision -- the request was
// well-formed and the caller was allowed to ask, the event just is not in a
// state where this particular transition makes sense.
//
// playNext (playback.go) promotes scheduled/paused to live on its own when a
// song actually starts -- that is the automatic side of this same state
// machine, not duplicated here.
package event

import (
	"context"
	"errors"

	db "example.com/music-app/db/sqlc"
	pb "example.com/music-app/gen/go/music_room/v1"
	"example.com/music-app/internal/realtime"
	"github.com/jackc/pgx/v5"
	"google.golang.org/grpc/codes"
	"google.golang.org/grpc/status"
)

func (s *Service) StartEvent(ctx context.Context, req *pb.StartEventRequest) (*pb.StartEventResponse, error) {
	if req.GetEventId() <= 0 {
		return nil, status.Error(codes.InvalidArgument, "event_id is required")
	}
	updated, err := db.New(s.pool).StartEvent(ctx, req.GetEventId())
	if err != nil {
		if errors.Is(err, pgx.ErrNoRows) {
			return nil, status.Error(codes.FailedPrecondition, "event must be scheduled to start")
		}
		return nil, databaseError(err)
	}
	s.hub.Publish(realtime.Event(req.GetEventId()))
	return &pb.StartEventResponse{Event: eventDTO(updated)}, nil
}

// PauseEvent stops the whole session, not just the current song: it cancels
// the auto-advance timer so a stale one-shot from before the pause cannot
// silently resume playback later (playNext would otherwise read the paused
// status as "safe to promote back to live", which is correct for a manual
// ResumeEvent but not for a timer nobody asked to fire).
func (s *Service) PauseEvent(ctx context.Context, req *pb.PauseEventRequest) (*pb.PauseEventResponse, error) {
	if req.GetEventId() <= 0 {
		return nil, status.Error(codes.InvalidArgument, "event_id is required")
	}
	updated, err := db.New(s.pool).PauseEvent(ctx, req.GetEventId())
	if err != nil {
		if errors.Is(err, pgx.ErrNoRows) {
			return nil, status.Error(codes.FailedPrecondition, "event must be live to pause")
		}
		return nil, databaseError(err)
	}
	s.cancelAutoAdvance(req.GetEventId())
	s.hub.Publish(realtime.Event(req.GetEventId()))
	return &pb.PauseEventResponse{Event: eventDTO(updated)}, nil
}

func (s *Service) ResumeEvent(ctx context.Context, req *pb.ResumeEventRequest) (*pb.ResumeEventResponse, error) {
	if req.GetEventId() <= 0 {
		return nil, status.Error(codes.InvalidArgument, "event_id is required")
	}
	updated, err := db.New(s.pool).ResumeEvent(ctx, req.GetEventId())
	if err != nil {
		if errors.Is(err, pgx.ErrNoRows) {
			return nil, status.Error(codes.FailedPrecondition, "event must be paused to resume")
		}
		return nil, databaseError(err)
	}
	s.hub.Publish(realtime.Event(req.GetEventId()))
	return &pb.ResumeEventResponse{Event: eventDTO(updated)}, nil
}

// EndEvent is legal from scheduled, live or paused (db/query/events.sql):
// the app's End event also closes an event that never started.
func (s *Service) EndEvent(ctx context.Context, req *pb.EndEventRequest) (*pb.EndEventResponse, error) {
	if req.GetEventId() <= 0 {
		return nil, status.Error(codes.InvalidArgument, "event_id is required")
	}
	updated, err := db.New(s.pool).EndEvent(ctx, req.GetEventId())
	if err != nil {
		if errors.Is(err, pgx.ErrNoRows) {
			return nil, status.Error(codes.FailedPrecondition, "this event has already ended")
		}
		return nil, databaseError(err)
	}
	s.cancelAutoAdvance(req.GetEventId())
	s.hub.Publish(realtime.Event(req.GetEventId()))
	return &pb.EndEventResponse{Event: eventDTO(updated)}, nil
}

// DeleteEvent marque l'événement supprimé (deleted_at). Host-only
// (event#can_delete, contrairement à can_change_status qui admet aussi
// admin) et légal depuis N'IMPORTE quel statut -- docs/permissions.md §13
// n'y met aucune restriction, contrairement aux quatre transitions
// ci-dessus.
//
// Pas de cascade : deleted_at IS NULL filtre déjà toute lecture et toute
// résolution d'id (GetEventIDByPublicID), donc l'événement devient
// inatteignable par toutes les autres RPC dès ce commit, tuples compris --
// même raisonnement que PlaylistService.DeletePlaylist. Le seul état qui ne
// passe PAS par une requête Postgres, le minuteur d'auto-advance en mémoire
// (scheduler.go), est annulé explicitement : sans ça, un événement supprimé
// en plein morceau laisserait un minuteur vivant échouer silencieusement
// plus tard contre une ligne qu'il ne peut plus lire.
func (s *Service) DeleteEvent(ctx context.Context, req *pb.DeleteEventRequest) (*pb.DeleteEventResponse, error) {
	if req.GetEventId() <= 0 {
		return nil, status.Error(codes.InvalidArgument, "event_id is required")
	}
	deleted, err := db.New(s.pool).DeleteEvent(ctx, req.GetEventId())
	if err != nil {
		return nil, databaseError(err)
	}
	s.cancelAutoAdvance(req.GetEventId())
	s.hub.Publish(realtime.Event(req.GetEventId()))
	return &pb.DeleteEventResponse{Event: eventDTO(deleted)}, nil
}
