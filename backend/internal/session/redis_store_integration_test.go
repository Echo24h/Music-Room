//go:build integration

package session_test

import (
	"context"
	"fmt"
	"os"
	"testing"
	"time"

	"example.com/music-app/internal/session"
	dobermann "github.com/TomWeimer/Dobermann"
	"github.com/redis/go-redis/v9"
	"github.com/stretchr/testify/assert"
	"github.com/stretchr/testify/require"
)

func getTestRedisClient(t *testing.T) *redis.Client {
	addr := os.Getenv("APP_REDIS_ADDR")
	if addr == "" {
		addr = "127.0.0.1:6379"
	}
	rdb := redis.NewClient(&redis.Options{Addr: addr, DB: 15})
	ctx, cancel := context.WithTimeout(context.Background(), 2*time.Second)
	defer cancel()

	if err := rdb.Ping(ctx).Err(); err != nil {
		t.Skipf("skipping integration test, redis unavailable at %s: %v", addr, err)
	}
	t.Cleanup(func() {
		_ = rdb.FlushDB(context.Background()).Err()
		_ = rdb.Close()
	})
	return rdb
}

func TestRedisSessionStore_Sessions(t *testing.T) {
	rdb := getTestRedisClient(t)
	store := session.NewRedisSessionStore(rdb)
	ctx := context.Background()

	record := &dobermann.SessionRecord{
		SessionToken: "tok-abc-123",
		UserID:       "user-42",
		ClientID:     "client-1",
		Roles:        []string{"member"},
		CreatedAt:    time.Now().Unix(),
		ExpiresAt:    time.Now().Add(time.Hour).Unix(),
	}

	err := store.SaveSession(ctx, record, 2*time.Second)
	require.NoError(t, err)

	fetched, err := store.GetSession(ctx, "tok-abc-123")
	require.NoError(t, err)
	assert.Equal(t, "user-42", fetched.UserID)
	assert.Equal(t, "client-1", fetched.ClientID)

	err = store.TouchSession(ctx, "tok-abc-123", 5*time.Second)
	require.NoError(t, err)

	err = store.RevokeSession(ctx, "tok-abc-123")
	require.NoError(t, err)

	_, err = store.GetSession(ctx, "tok-abc-123")
	assert.Error(t, err)
}

func TestRedisSessionStore_ClientLocation(t *testing.T) {
	rdb := getTestRedisClient(t)
	store := session.NewRedisSessionStore(rdb)
	ctx := context.Background()

	loc := &dobermann.ClientLocation{
		ServerID:    "srv-alpha",
		NodeAddr:    "10.0.0.1:50051",
		ConnectedAt: time.Now().Unix(),
	}

	err := store.SetClientLocation(ctx, "client-xyz", loc, 2*time.Second)
	require.NoError(t, err)

	got, err := store.GetClientLocation(ctx, "client-xyz")
	require.NoError(t, err)
	assert.Equal(t, "srv-alpha", got.ServerID)
	assert.Equal(t, "10.0.0.1:50051", got.NodeAddr)

	err = store.RefreshClientLocation(ctx, "client-xyz", 10*time.Second)
	require.NoError(t, err)

	err = store.RemoveClientLocation(ctx, "client-xyz")
	require.NoError(t, err)

	_, err = store.GetClientLocation(ctx, "client-xyz")
	assert.Error(t, err)
}

func TestRedisSessionStore_UserClients(t *testing.T) {
	rdb := getTestRedisClient(t)
	store := session.NewRedisSessionStore(rdb)
	ctx := context.Background()

	err := store.AddUserClient(ctx, "usr-1", "cli-a")
	require.NoError(t, err)
	err = store.AddUserClient(ctx, "usr-1", "cli-b")
	require.NoError(t, err)

	clients, err := store.GetUserClients(ctx, "usr-1")
	require.NoError(t, err)
	assert.ElementsMatch(t, []string{"cli-a", "cli-b"}, clients)

	err = store.RemoveUserClient(ctx, "usr-1", "cli-a")
	require.NoError(t, err)

	clients, err = store.GetUserClients(ctx, "usr-1")
	require.NoError(t, err)
	assert.Equal(t, []string{"cli-b"}, clients)
}

func TestRedisSessionStore_ServerInbox(t *testing.T) {
	rdb := getTestRedisClient(t)
	store := session.NewRedisSessionStore(rdb)
	ctx := context.Background()

	inboxCh, cancel, err := store.SubscribeServerInbox(ctx, "node-1")
	require.NoError(t, err)
	defer cancel()

	payload := []byte(`{"event":"ping"}`)
	err = store.PublishToServer(ctx, "node-1", payload)
	require.NoError(t, err)

	select {
	case msg := <-inboxCh:
		assert.Equal(t, payload, msg)
	case <-time.After(2 * time.Second):
		t.Fatal("timed out waiting for inbox payload")
	}
}

func TestRedisSessionStore_RoomMembership(t *testing.T) {
	rdb := getTestRedisClient(t)
	store := session.NewRedisSessionStore(rdb)
	ctx := context.Background()

	err := store.AddRoomClient(ctx, "room-99", "cli-1")
	require.NoError(t, err)
	err = store.AddRoomClient(ctx, "room-99", "cli-2")
	require.NoError(t, err)

	roomClients, err := store.GetRoomClients(ctx, "room-99")
	require.NoError(t, err)
	assert.ElementsMatch(t, []string{"cli-1", "cli-2"}, roomClients)

	clientRooms, err := store.GetClientRooms(ctx, "cli-1")
	require.NoError(t, err)
	assert.Equal(t, []string{"room-99"}, clientRooms)

	err = store.RemoveRoomClient(ctx, "room-99", "cli-1")
	require.NoError(t, err)

	roomClients, err = store.GetRoomClients(ctx, "room-99")
	require.NoError(t, err)
	assert.Equal(t, []string{"cli-2"}, roomClients)
}

func TestRedisSessionStore_ClientMessageCacheAndAck(t *testing.T) {
	rdb := getTestRedisClient(t)
	store := session.NewRedisSessionStore(rdb)
	ctx := context.Background()

	clientID := "client-ack-test"
	msg1 := []byte(`{"type":"response","cmd":"add_song","id":"cmd-1"}`)
	msg2 := []byte(`{"type":"response","cmd":"add_song","id":"cmd-2"}`)

	// Cache two messages
	err := store.CacheClientMessage(ctx, clientID, "msg-1", msg1, 10*time.Minute)
	require.NoError(t, err)
	err = store.CacheClientMessage(ctx, clientID, "msg-2", msg2, 10*time.Minute)
	require.NoError(t, err)

	// Verify both exist
	pending, err := store.GetPendingClientMessages(ctx, clientID)
	require.NoError(t, err)
	assert.Len(t, pending, 2)
	assert.Equal(t, msg1, pending["msg-1"])
	assert.Equal(t, msg2, pending["msg-2"])

	// Acknowledge msg-1
	err = store.AcknowledgeClientMessage(ctx, clientID, "msg-1")
	require.NoError(t, err)

	// Verify msg-1 was evicted and msg-2 remains
	pendingAfterAck, err := store.GetPendingClientMessages(ctx, clientID)
	require.NoError(t, err)
	assert.Len(t, pendingAfterAck, 1)
	assert.Nil(t, pendingAfterAck["msg-1"])
	assert.Equal(t, msg2, pendingAfterAck["msg-2"])

	// Clean up msg-2
	err = store.AcknowledgeClientMessage(ctx, clientID, "msg-2")
	require.NoError(t, err)
}

func TestRedisSessionStore_CollaboratorCommandLogAndCatchup(t *testing.T) {
	rdb := getTestRedisClient(t)
	store := session.NewRedisSessionStore(rdb)
	ctx := context.Background()

	roomID := fmt.Sprintf("room-catchup-%d", time.Now().UnixNano())

	// Other collaborators send commands 1, 2, 3
	seq1, err := store.AppendRoomCommand(ctx, roomID, []byte(`{"actor":"user-A","action":"add_track","trackId":"T1"}`))
	require.NoError(t, err)
	assert.Equal(t, int64(1), seq1)

	seq2, err := store.AppendRoomCommand(ctx, roomID, []byte(`{"actor":"user-B","action":"reorder_track","trackId":"T1"}`))
	require.NoError(t, err)
	assert.Equal(t, int64(2), seq2)

	seq3, err := store.AppendRoomCommand(ctx, roomID, []byte(`{"actor":"user-C","action":"rename_playlist","title":"New Title"}`))
	require.NoError(t, err)
	assert.Equal(t, int64(3), seq3)

	// Client reconnects having last seen sequence 1
	missed, err := store.GetRoomCommandsSince(ctx, roomID, 1, 50)
	require.NoError(t, err)
	require.Len(t, missed, 2)
	assert.Equal(t, int64(2), missed[0].SequenceID)
	assert.Equal(t, int64(3), missed[1].SequenceID)

	// Client reconnects up-to-date (last seen sequence 3)
	upToDate, err := store.GetRoomCommandsSince(ctx, roomID, 3, 50)
	require.NoError(t, err)
	assert.Empty(t, upToDate)
}
