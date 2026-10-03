package infraredis

import (
	"context"
	"errors"
	"log"
	"sync"
	"time"

	"github.com/redis/go-redis/v9"
)

// TaskHandler is invoked when a scheduled task's due timestamp has elapsed.
type TaskHandler func(ctx context.Context, itemID string) error

// DelayedScheduler manages delayed events across a cluster of server nodes using Redis Sorted Sets.
type DelayedScheduler struct {
	client   *Client
	handlers map[string]TaskHandler
	mu       sync.RWMutex
}

// NewDelayedScheduler creates a new delayed task scheduler engine.
func NewDelayedScheduler(client *Client) *DelayedScheduler {
	return &DelayedScheduler{
		client:   client,
		handlers: make(map[string]TaskHandler),
	}
}

// ScheduleAt queues a task with an itemID to be triggered at or after dueAt.
// If itemID already exists in this queue, its due timestamp is updated.
func (s *DelayedScheduler) ScheduleAt(ctx context.Context, queue string, itemID string, dueAt time.Time) error {
	if queue == "" || itemID == "" {
		return errors.New("queue and itemID cannot be empty")
	}

	key := "scheduler:queue:" + queue
	score := float64(dueAt.UnixMilli())

	return s.client.rdb.ZAdd(ctx, key, redis.Z{
		Score:  score,
		Member: itemID,
	}).Err()
}

// Cancel removes a scheduled task from the queue.
func (s *DelayedScheduler) Cancel(ctx context.Context, queue string, itemID string) error {
	if queue == "" || itemID == "" {
		return nil
	}

	key := "scheduler:queue:" + queue
	return s.client.rdb.ZRem(ctx, key, itemID).Err()
}

// RegisterHandler binds a domain consumer to a specific scheduled queue.
func (s *DelayedScheduler) RegisterHandler(queue string, handler TaskHandler) {
	s.mu.Lock()
	defer s.mu.Unlock()
	s.handlers[queue] = handler
}

// Start begins polling all registered queues for due tasks.
// Multiple server nodes can run Start concurrently; the atomic script ensures exactly one node claims each task.
func (s *DelayedScheduler) Start(ctx context.Context, pollInterval time.Duration) {
	if pollInterval <= 0 {
		pollInterval = 500 * time.Millisecond
	}

	ticker := time.NewTicker(pollInterval)
	defer ticker.Stop()

	for {
		select {
		case <-ctx.Done():
			return
		case <-ticker.C:
			s.pollQueues(ctx)
		}
	}
}

func (s *DelayedScheduler) pollQueues(ctx context.Context) {
	s.mu.RLock()
	queues := make(map[string]TaskHandler, len(s.handlers))
	for q, h := range s.handlers {
		queues[q] = h
	}
	s.mu.RUnlock()

	nowMs := time.Now().UnixMilli()

	for queue, handler := range queues {
		if ctx.Err() != nil {
			return
		}

		key := "scheduler:queue:" + queue
		dueItems, err := s.client.scripts.ExecPopDueTasks(ctx, s.client.rdb, key, nowMs, 20)
		if err != nil {
			if !errors.Is(err, redis.Nil) && !errors.Is(err, context.Canceled) {
				log.Printf("scheduler poll error for queue %s: %v", queue, err)
			}
			continue
		}

		for _, itemID := range dueItems {
			go func(q, id string, h TaskHandler) {
				taskCtx, cancel := context.WithTimeout(context.Background(), 10*time.Second)
				defer cancel()
				if err := h(taskCtx, id); err != nil {
					log.Printf("scheduler error handling item %s in queue %s: %v", id, q, err)
				}
			}(queue, itemID, handler)
		}
	}
}
