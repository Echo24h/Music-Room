package eventstream

import (
	"context"
	"testing"

	"github.com/redis/go-redis/v9"
	"github.com/stretchr/testify/assert"
	"google.golang.org/grpc/metadata"
)

func TestExtractClientIDFromContext(t *testing.T) {
	t.Run("Empty context returns empty string", func(t *testing.T) {
		assert.Equal(t, "", extractClientIDFromContext(context.Background()))
	})

	t.Run("Extracts from x-client-id header", func(t *testing.T) {
		ctx := metadata.NewIncomingContext(context.Background(), metadata.Pairs("x-client-id", "client-device-123"))
		assert.Equal(t, "client-device-123", extractClientIDFromContext(ctx))
	})

	t.Run("Extracts from client_id header", func(t *testing.T) {
		ctx := metadata.NewIncomingContext(context.Background(), metadata.Pairs("client_id", "client-web-456"))
		assert.Equal(t, "client-web-456", extractClientIDFromContext(ctx))
	})
}

func TestParseRedisXMessageToCatchupFrame(t *testing.T) {
	msg := redis.XMessage{
		ID: "1697000000000-0",
		Values: map[string]interface{}{
			"aggregate_id":  "agg-uuid-1",
			"sequence_id":   "42",
			"event_type":    "playlist.song_added",
			"payload":       `{"song_id": 100}`,
			"client_id":     "client-1",
			"created_at_ms": "1697000000000",
		},
	}

	frame, err := parseRedisXMessageToCatchupFrame(msg)
	assert.NoError(t, err)
	assert.NotNil(t, frame)
	assert.Equal(t, "playlist.song_added", frame.DemuxEvent)
	assert.Equal(t, "agg-uuid-1:42", frame.FrameId)
	assert.Equal(t, int64(42), frame.SequenceId)
	assert.Equal(t, int64(1697000000000), frame.Timestamp)
	assert.Equal(t, "agg-uuid-1", frame.AggregateId)
	assert.NotNil(t, frame.ClientId)
	assert.Equal(t, "client-1", *frame.ClientId)
}
