package event

import (
	"context"
	"sync"
	"time"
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
