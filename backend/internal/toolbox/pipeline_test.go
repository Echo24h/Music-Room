package toolbox

import (
	"context"
	"testing"

	db "example.com/music-app/db/sqlc"
	pb "example.com/music-app/gen/go/music_room/v1"
	"github.com/stretchr/testify/assert"
)

type mockPublisher struct {
	published []db.EventLog
}

func (m *mockPublisher) PublishEvent(ctx context.Context, eventLog db.EventLog) error {
	m.published = append(m.published, eventLog)
	return nil
}

func TestEventCollector(t *testing.T) {
	collector := newEventCollector("default.event")
	assert.Empty(t, collector.events)

	// Emit with default event type
	collector.Emit("", map[string]string{"foo": "bar"})
	assert.Len(t, collector.events, 1)
	assert.Equal(t, "default.event", collector.events[0].eventType)

	// Emit with explicit event type
	collector.Emit("custom.event", map[string]int{"count": 42})
	assert.Len(t, collector.events, 2)
	assert.Equal(t, "custom.event", collector.events[1].eventType)
}

func TestBuildSuccessAck(t *testing.T) {
	pipe := NewCommandPipeline(nil, nil, nil)
	meta := CommandMeta{
		AggregateType: "Playlist",
		AggregateID:   "playlist-uuid-1",
		CommandID:     "cmd-123",
		ClientID:      "client-xyz",
		LamportClock:  42,
		EventType:     "playlist.test",
	}

	ack := pipe.buildSuccessAck(meta, 105)
	assert.Equal(t, "cmd-123", ack.CommandId)
	assert.Equal(t, "playlist-uuid-1", ack.AggregateId)
	assert.Equal(t, uint64(105), ack.SequenceId)
	assert.Equal(t, uint64(42), ack.LamportClock)
	assert.Equal(t, pb.CommandStatus_COMMAND_STATUS_SUCCESS, ack.Status)
}

func TestDispatchEventsToCollaborators(t *testing.T) {
	mockPub := &mockPublisher{}
	pipe := NewCommandPipeline(nil, nil, mockPub)

	logs := []db.EventLog{
		{ID: 1, SequenceID: 10, EventType: "playlist.created"},
		{ID: 2, SequenceID: 11, EventType: "playlist.song_added"},
	}

	pipe.dispatchEventsToCollaborators(context.Background(), logs)
	assert.Len(t, mockPub.published, 2)
	assert.Equal(t, int64(10), mockPub.published[0].SequenceID)
	assert.Equal(t, int64(11), mockPub.published[1].SequenceID)
}

func TestDuplicateCommand_NoRedis(t *testing.T) {
	pipe := NewCommandPipeline(nil, nil, nil)
	isDup, err := pipe.isDuplicateCommand(context.Background(), "cmd-123")
	assert.NoError(t, err)
	assert.False(t, isDup)
}

func TestRoomManager_NoRedisGraceful(t *testing.T) {
	rm := NewRoomManager(nil)
	ctx := context.Background()

	assert.NoError(t, rm.JoinRoom(ctx, "room-1", "client-1", "user-1"))
	assert.NoError(t, rm.LeaveRoom(ctx, "room-1", "client-1", "user-1"))

	count, err := rm.GetActiveClientCount(ctx, "room-1")
	assert.NoError(t, err)
	assert.Equal(t, int64(0), count)

	clients, err := rm.GetRoomClients(ctx, "room-1")
	assert.NoError(t, err)
	assert.Nil(t, clients)

	users, err := rm.GetRoomUsers(ctx, "room-1")
	assert.NoError(t, err)
	assert.Nil(t, users)

	assert.NoError(t, rm.BroadcastToRoom(ctx, "room-1", []byte("hello")))
}
