package event

import (
	"context"
	"log"
	"sync"
	"time"

	db "example.com/music-app/db/sqlc"
	"example.com/music-app/internal/realtime"
)

// L'avancement automatique de la file : un minuteur par événement en direct
// qui appelle playNext quand le morceau en cours se termine, sans dépendre
// d'un client pour déclencher l'appel (sinon la "radio" resterait bloquée sur
// le dernier morceau joué).
type scheduler struct {
	mu     sync.Mutex
	timers map[int64]*time.Timer
}

func newScheduler() *scheduler {
	return &scheduler{timers: make(map[int64]*time.Timer)}
}

func (s *Service) scheduleAutoAdvance(eventID int64, remaining time.Duration) {
	s.sched.mu.Lock()
	defer s.sched.mu.Unlock()
	if t, ok := s.sched.timers[eventID]; ok {
		t.Stop()
	}
	s.sched.timers[eventID] = time.AfterFunc(remaining, func() { s.autoAdvance(eventID) })
}

func (s *Service) cancelAutoAdvance(eventID int64) {
	s.sched.mu.Lock()
	defer s.sched.mu.Unlock()
	if t, ok := s.sched.timers[eventID]; ok {
		t.Stop()
		delete(s.sched.timers, eventID)
	}
}

// EndOverdueEvents termine les événements live ou paused dont l'heure de fin
// prévue est passée -- ce que ferait EndEvent, sans attendre qu'un hôte
// appuie dessus -- et arrête leur minuteur. Sans ça, un événement que personne
// ne termine reste "en cours" pour toujours dans les listes. Renvoie combien
// ont été terminés.
func (s *Service) EndOverdueEvents(ctx context.Context) (int, error) {
	ids, err := db.New(s.pool).EndOverdueEvents(ctx)
	if err != nil {
		return 0, err
	}
	for _, id := range ids {
		s.cancelAutoAdvance(id)
		s.hub.Publish(realtime.Event(id))
	}
	return len(ids), nil
}

// RunEventEnder appelle EndOverdueEvents toutes les [every], jusqu'à ce que
// ctx soit annulé. À lancer dans sa propre goroutine.
func (s *Service) RunEventEnder(ctx context.Context, every time.Duration) {
	ticker := time.NewTicker(every)
	defer ticker.Stop()
	for {
		select {
		case <-ctx.Done():
			return
		case <-ticker.C:
			if ended, err := s.EndOverdueEvents(ctx); err != nil {
				log.Printf("event: could not end overdue events: %v", err)
			} else if ended > 0 {
				log.Printf("event: ended %d event(s) past their planned end", ended)
			}
		}
	}
}

// RearmAutoAdvance réarme, au démarrage, le minuteur de chaque événement en
// direct qui joue un morceau : les minuteurs vivent en mémoire, un redémarrage
// du backend les perd tous, et sans eux chaque événement resterait sur son
// morceau une fois celui-ci fini (barre à 30/30) jusqu'à un Next manuel. Un
// morceau déjà terminé passe au suivant tout de suite. Renvoie le nombre
// d'événements réarmés.
func (s *Service) RearmAutoAdvance(ctx context.Context) (int, error) {
	rows, err := db.New(s.pool).ListPlayingEvents(ctx)
	if err != nil {
		return 0, err
	}
	for _, row := range rows {
		s.scheduleAutoAdvance(row.EventID, max(0, time.Duration(row.RemainingMs)*time.Millisecond))
	}
	return len(rows), nil
}

// autoAdvance tourne dans la goroutine du minuteur : aucune requête cliente
// ne l'a déclenché, controllerUserID reste donc à 0 (personne).
func (s *Service) autoAdvance(eventID int64) {
	ctx, cancel := context.WithTimeout(context.Background(), 10*time.Second)
	defer cancel()
	if _, _, err := s.playNext(ctx, eventID, 0, false); err != nil {
		return // file vide ou erreur transitoire : on attend un déclenchement manuel.
	}
}

func remainingPlayback(positionMs int32, durationSeconds int32) time.Duration {
	remaining := time.Duration(durationSeconds)*time.Second - time.Duration(positionMs)*time.Millisecond
	if remaining < 0 {
		return 0
	}
	return remaining
}
