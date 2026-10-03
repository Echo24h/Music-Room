package infraredis

import (
	"context"
	"fmt"
	"log"
	"sync"

	dobermann "github.com/TomWeimer/Dobermann"
	v1 "github.com/TomWeimer/GoodDogs/gen/go/gooddogs/v1"
	"google.golang.org/protobuf/proto"
)

// RedisEventBus implements dobermann.EventBus (transport.EventBus) backed by Redis PUB/SUB.
// It allows all Dobermann nodes in a cluster to broadcast and receive real-time domain events,
// collaborative room updates, and streaming messages across servers.
type RedisEventBus struct {
	client      *Client
	mu          sync.RWMutex
	subscribers map[string][]chan proto.Message
	activeSubs  map[string]func() // topic -> pubsub cancellation
}

// NewRedisEventBus creates a new distributed EventBus.
func NewRedisEventBus(client *Client) *RedisEventBus {
	return &RedisEventBus{
		client:      client,
		subscribers: make(map[string][]chan proto.Message),
		activeSubs:  make(map[string]func()),
	}
}

var _ dobermann.EventBus = (*RedisEventBus)(nil)

// Subscribe registers a listener for a specific topic and returns a read-only channel.
func (b *RedisEventBus) Subscribe(ctx context.Context, topic string) <-chan proto.Message {
	ch := make(chan proto.Message, 64)

	b.mu.Lock()
	b.subscribers[topic] = append(b.subscribers[topic], ch)
	needsRedisSub := len(b.subscribers[topic]) == 1
	b.mu.Unlock()

	if needsRedisSub {
		b.startRedisSubscription(topic)
	}

	go func() {
		<-ctx.Done()
		b.Unsubscribe(topic, ch)
	}()

	return ch
}

// Unsubscribe detaches a channel listener and stops the underlying Redis subscription if no listeners remain.
func (b *RedisEventBus) Unsubscribe(topic string, ch <-chan proto.Message) {
	b.mu.Lock()
	subs, exists := b.subscribers[topic]
	if !exists {
		b.mu.Unlock()
		return
	}

	for i, sub := range subs {
		if sub == ch {
			b.subscribers[topic] = append(subs[:i], subs[i+1:]...)
			close(sub)
			break
		}
	}

	shouldStopRedis := len(b.subscribers[topic]) == 0
	if shouldStopRedis {
		delete(b.subscribers, topic)
		if cancel, ok := b.activeSubs[topic]; ok {
			delete(b.activeSubs, topic)
			cancel()
		}
	}
	b.mu.Unlock()
}

// Publish serializes the protobuf message and broadcasts it across all Redis nodes on the topic channel.
func (b *RedisEventBus) Publish(ctx context.Context, topic string, msg proto.Message) error {
	data, err := proto.Marshal(msg)
	if err != nil {
		return fmt.Errorf("marshal event for bus: %w", err)
	}

	channel := "eventbus:" + topic
	return b.client.rdb.Publish(ctx, channel, data).Err()
}

func (b *RedisEventBus) startRedisSubscription(topic string) {
	channel := "eventbus:" + topic
	pubsub := b.client.rdb.Subscribe(context.Background(), channel)

	subCtx, cancel := context.WithCancel(context.Background())
	b.mu.Lock()
	b.activeSubs[topic] = func() {
		cancel()
		_ = pubsub.Close()
	}
	b.mu.Unlock()

	go func() {
		defer func() {
			_ = pubsub.Close()
		}()

		msgCh := pubsub.Channel()
		for {
			select {
			case <-subCtx.Done():
				return
			case redisMsg, ok := <-msgCh:
				if !ok {
					return
				}
				b.fanOut(topic, []byte(redisMsg.Payload))
			}
		}
	}()
}

func (b *RedisEventBus) fanOut(topic string, data []byte) {
	var env v1.GlobalEnvelope
	var msg proto.Message

	if err := proto.Unmarshal(data, &env); err == nil && env.DemuxEvent != "" {
		msg = &env
	} else {
		// Fallback for plain envelope
		msg = &env
	}

	b.mu.RLock()
	subs := append([]chan proto.Message(nil), b.subscribers[topic]...)
	b.mu.RUnlock()

	for _, ch := range subs {
		select {
		case ch <- msg:
		default:
			log.Printf("eventbus: subscriber on topic %s buffer full, dropping message", topic)
		}
	}
}
