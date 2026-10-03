package event

import (
	"context"
	"strconv"
	"sync"
	"time"
)

const autoAdvanceQueue = "event:auto_advance"

// DelayedScheduler defines the interface required to schedule and cancel future actions
// across a cluster of server nodes.
type DelayedScheduler interface {
	ScheduleAt(ctx context.Context, queue string, itemID string, dueAt time.Time) error
	Cancel(ctx context.Context, queue string, itemID string) error
}

// scheduler holds the fallback in-memory state used when no distributed scheduler is provided.
type scheduler struct {
	mu     sync.Mutex
	timers map[int64]*time.Timer
}

func newScheduler() *scheduler {
	return &scheduler{timers: make(map[int64]*time.Timer)}
}

func (s *Service) scheduleAutoAdvance(ctx context.Context, eventID int64, remaining time.Duration) {
	if s.scheduler != nil {
		dueAt := time.Now().Add(remaining)
		_ = s.scheduler.ScheduleAt(ctx, autoAdvanceQueue, strconv.FormatInt(eventID, 10), dueAt)
		return
	}

	// In-memory fallback
	s.sched.mu.Lock()
	defer s.sched.mu.Unlock()
	if t, ok := s.sched.timers[eventID]; ok {
		t.Stop()
	}
	s.sched.timers[eventID] = time.AfterFunc(remaining, func() { s.autoAdvance(eventID) })
}

func (s *Service) cancelAutoAdvance(ctx context.Context, eventID int64) {
	if s.scheduler != nil {
		_ = s.scheduler.Cancel(ctx, autoAdvanceQueue, strconv.FormatInt(eventID, 10))
		return
	}

	// In-memory fallback
	s.sched.mu.Lock()
	defer s.sched.mu.Unlock()
	if t, ok := s.sched.timers[eventID]; ok {
		t.Stop()
		delete(s.sched.timers, eventID)
	}
}

// HandleAutoAdvance is the callback executed by the centralized DelayedScheduler when a song finishes.
func (s *Service) HandleAutoAdvance(ctx context.Context, itemID string) error {
	eventID, err := strconv.ParseInt(itemID, 10, 64)
	if err != nil {
		return err
	}
	_, _, err = s.playNext(ctx, eventID, 0, false)
	return err
}

func (s *Service) autoAdvance(eventID int64) {
	ctx, cancel := context.WithTimeout(context.Background(), 10*time.Second)
	defer cancel()
	if _, _, err := s.playNext(ctx, eventID, 0, false); err != nil {
		return
	}
}

func remainingPlayback(positionMs int32, durationSeconds int32) time.Duration {
	remaining := time.Duration(durationSeconds)*time.Second - time.Duration(positionMs)*time.Millisecond
	if remaining < 0 {
		return 0
	}
	return remaining
}
