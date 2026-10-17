package event

import (
	"context"
	"log"

	pb "example.com/music-app/gen/go/music_room/v1"
	"example.com/music-app/internal/authz"
	"example.com/music-app/internal/realtime"
	"google.golang.org/grpc/codes"
	"google.golang.org/grpc/status"
)

// WatchEvent envoie l'événement en direct tout de suite, puis à nouveau après
// chaque changement publié sur le hub (vote, suggestion, lecture, statut).
//
// Chaque envoi relit tout avec les lectures unaires : un état complet et
// enregistré, avec le viewer_has_voted et le viewer_can_control de CE viewer.
// event#can_view est vérifié à nouveau avant chaque envoi, l'intercepteur ne
// l'ayant vérifié qu'à l'ouverture : un événement supprimé ferme le flux avec
// le même NotFound que GetMusicEvent.
func (s *Service) WatchEvent(req *pb.WatchEventRequest, stream pb.EventService_WatchEventServer) error {
	if req.GetEventId() <= 0 {
		return status.Error(codes.InvalidArgument, "event_id is required")
	}
	ctx := stream.Context()
	// Avant la première lecture : un changement commité entre les deux
	// réveillera quand même la boucle.
	changed, stop := s.hub.Subscribe(realtime.Event(req.GetEventId()))
	defer stop()
	// L'hôte qui a la page ouverte est celui dont le téléphone joue (presence.go).
	defer s.presence.watch(req.GetEventId(), req.GetViewerId())()

	for first := true; ; first = false {
		// À l'ouverture, l'intercepteur vient de répondre.
		if !first && !s.canView(ctx, req.GetViewerPublicId(), req.GetEventPublicId()) {
			return status.Error(codes.NotFound, "event not found")
		}
		state, err := s.readLiveEvent(ctx, req)
		if err != nil {
			return err
		}
		if err := stream.Send(state); err != nil {
			return err
		}
		select {
		case <-changed:
		case <-ctx.Done():
			return nil
		}
	}
}

// readLiveEvent est GetMusicEvent + GetEventPlayback + ListEventQueue en une
// réponse : les mêmes lectures, donc les mêmes règles.
func (s *Service) readLiveEvent(ctx context.Context, req *pb.WatchEventRequest) (*pb.WatchEventResponse, error) {
	event, err := s.GetMusicEvent(ctx, &pb.GetMusicEventRequest{
		Id: req.GetEventId(), ViewerId: req.GetViewerId(),
		PublicId: req.GetEventPublicId(), ViewerPublicId: req.GetViewerPublicId(),
	})
	if err != nil {
		return nil, err
	}
	playback, err := s.GetEventPlayback(ctx, &pb.GetEventPlaybackRequest{
		EventId: req.GetEventId(), ViewerId: req.GetViewerId(),
		EventPublicId: req.GetEventPublicId(), ViewerPublicId: req.GetViewerPublicId(),
	})
	if err != nil {
		return nil, err
	}
	queue, err := s.listQueue(ctx, req.GetEventId(), req.GetViewerId())
	if err != nil {
		return nil, err
	}
	return &pb.WatchEventResponse{
		Event: event.GetEvent(), Playback: playback.GetPlayback(),
		ViewerCanControl: playback.GetViewerCanControl(), Queue: queue,
	}, nil
}

// canView pose la question de l'intercepteur (event#can_view) pour un flux
// déjà ouvert. Une erreur d'OpenFGA répond "non" : le flux se ferme et l'app
// se reconnecte, plutôt que de continuer à envoyer sans vérification.
func (s *Service) canView(ctx context.Context, viewerPublicID, eventPublicID string) bool {
	publicID, err := authz.NormalizePublicID(eventPublicID)
	if err != nil || s.authz == nil {
		return false
	}
	allowed, err := s.authz.Check(ctx, authz.CheckRequest{
		Subject:    authz.UserRef(viewerPublicID),
		Permission: authz.PermEventView,
		Object:     authz.Object(authz.TypeEvent, publicID),
	})
	if err != nil {
		log.Printf("event: watch can_view: %v", err)
		return false
	}
	return allowed
}
