//go:build integration

package infraredis_test

import (
	"context"
	"os"
	"sync/atomic"
	"testing"
	"time"

	infraredis "example.com/music-app/internal/infra/redis"
	v1 "github.com/TomWeimer/GoodDogs/gen/go/gooddogs/v1"
)

func getTestClient(t *testing.T) *infraredis.Client {
	t.Helper()

	addr := os.Getenv("APP_REDIS_ADDR")
	if addr == "" {
		addr = "127.0.0.1:6379"
	}

	cfg := infraredis.DefaultConfig(addr, 15) // Isolated DB 15
	ctx, cancel := context.WithTimeout(context.Background(), 2*time.Second)
	defer cancel()

	client, err := infraredis.NewClient(ctx, cfg)
	if err != nil {
		t.Skipf("Redis not available at %s (%v), skipping integration test", addr, err)
	}

	t.Cleanup(func() {
		cleanCtx, cleanCancel := context.WithTimeout(context.Background(), 2*time.Second)
		defer cleanCancel()
		_ = client.Raw().FlushDB(cleanCtx).Err()
		_ = client.Close()
	})

	return client
}

func TestLocker(t *testing.T) {
	client := getTestClient(t)
	locker := infraredis.NewLocker(client)
	ctx := context.Background()

	resource := "playlist:42"

	// 1. Acquire lock
	lock1, err := locker.Acquire(ctx, resource, 5*time.Second)
	if err != nil {
		t.Fatalf("first acquire failed: %v", err)
	}

	// 2. Second acquire on same resource must fail
	_, err = locker.Acquire(ctx, resource, 5*time.Second)
	if err != infraredis.ErrLockNotAcquired {
		t.Fatalf("expected ErrLockNotAcquired, got: %v", err)
	}

	// 3. Release lock
	if err := lock1.Release(ctx); err != nil {
		t.Fatalf("release failed: %v", err)
	}

	// 4. Re-acquire should now succeed
	lock2, err := locker.Acquire(ctx, resource, 5*time.Second)
	if err != nil {
		t.Fatalf("second acquire after release failed: %v", err)
	}
	_ = lock2.Release(ctx)
}

func TestDelayedScheduler(t *testing.T) {
	client := getTestClient(t)
	scheduler := infraredis.NewDelayedScheduler(client)
	ctx, cancel := context.WithCancel(context.Background())
	defer cancel()

	var processedCount int32
	receivedItem := make(chan string, 1)

	scheduler.RegisterHandler("test_queue", func(taskCtx context.Context, itemID string) error {
		atomic.AddInt32(&processedCount, 1)
		receivedItem <- itemID
		return nil
	})

	// Schedule item due in 200ms
	dueAt := time.Now().Add(200 * time.Millisecond)
	if err := scheduler.ScheduleAt(ctx, "test_queue", "item_abc", dueAt); err != nil {
		t.Fatalf("ScheduleAt failed: %v", err)
	}

	// Start worker in background
	go scheduler.Start(ctx, 50*time.Millisecond)

	select {
	case id := <-receivedItem:
		if id != "item_abc" {
			t.Errorf("expected item_abc, got %s", id)
		}
	case <-time.After(2 * time.Second):
		t.Fatal("timed out waiting for scheduled task execution")
	}

	// Test cancellation: schedule and cancel before due
	longDue := time.Now().Add(10 * time.Second)
	_ = scheduler.ScheduleAt(ctx, "test_queue", "item_cancel_me", longDue)
	_ = scheduler.Cancel(ctx, "test_queue", "item_cancel_me")
}

func TestRedisEventBus(t *testing.T) {
	client := getTestClient(t)
	bus := infraredis.NewRedisEventBus(client)
	ctx, cancel := context.WithCancel(context.Background())
	defer cancel()

	topic := "room:test-room-123"
	subCh := bus.Subscribe(ctx, topic)

	env := &v1.GlobalEnvelope{
		DemuxEvent: topic,
	}

	// Allow subscription registration in Redis
	time.Sleep(50 * time.Millisecond)

	if err := bus.Publish(ctx, topic, env); err != nil {
		t.Fatalf("Publish failed: %v", err)
	}

	select {
	case msg := <-subCh:
		receivedEnv, ok := msg.(*v1.GlobalEnvelope)
		if !ok {
			t.Fatalf("expected *v1.GlobalEnvelope, got %T", msg)
		}
		if receivedEnv.DemuxEvent != topic {
			t.Errorf("envelope topic mismatch: got %s, want %s", receivedEnv.DemuxEvent, topic)
		}
	case <-time.After(2 * time.Second):
		t.Fatal("timed out waiting for eventbus message")
	}
}
