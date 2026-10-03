//go:build integration

package cluster_test

import (
	"context"
	"net/http"
	"net/http/httptest"
	"os"
	"sync"
	"testing"
	"time"

	dobermann "github.com/TomWeimer/Dobermann"
	v1 "github.com/TomWeimer/GoodDogs/gen/go/gooddogs/v1"
	infraredis "example.com/music-app/internal/infra/redis"
	"example.com/music-app/internal/media"
	"example.com/music-app/internal/session"
	"github.com/google/uuid"
	"github.com/stretchr/testify/assert"
	"github.com/stretchr/testify/require"
	"google.golang.org/protobuf/proto"
	"google.golang.org/protobuf/types/known/wrapperspb"
)

func getTestRedis(t *testing.T) *infraredis.Client {
	addr := os.Getenv("APP_REDIS_ADDR")
	if addr == "" {
		addr = "127.0.0.1:6379"
	}
	client, err := infraredis.NewClient(context.Background(), infraredis.DefaultConfig(addr, 14))
	if err != nil {
		t.Skipf("skipping cluster test, redis unavailable at %s: %v", addr, err)
	}
	t.Cleanup(func() {
		_ = client.Raw().FlushDB(context.Background()).Err()
		_ = client.Close()
	})
	return client
}

// mockGlobalStream captures events pushed to a connected client's socket.
type mockGlobalStream struct {
	mu           sync.Mutex
	domainEvents []proto.Message
}

func (m *mockGlobalStream) Topic() string             { return "gooddogs.v1.SyncService/ObserveGlobalEvents" }
func (m *mockGlobalStream) Context() context.Context { return context.Background() }
func (m *mockGlobalStream) Close() error              { return nil }

func (m *mockGlobalStream) EmitDomainEvent(payload proto.Message, opts dobermann.DomainEventHeaderOptions) error {
	m.mu.Lock()
	defer m.mu.Unlock()
	m.domainEvents = append(m.domainEvents, payload)
	return nil
}

func (m *mockGlobalStream) EmitACK(payload proto.Message, opts dobermann.AckEventHeaderOptions) error {
	return nil
}

func (m *mockGlobalStream) EmitError(appErr error, opts dobermann.ErrorHeaderOptions) error {
	return nil
}

func (m *mockGlobalStream) EmitPermissionEvent(capabilities *v1.ResourceCapabilitiesPayload, opts dobermann.PermissionEventHeaderOptions) error {
	return nil
}

func (m *mockGlobalStream) EmitSystemEvent(systemControl *v1.SystemControlPayload, opts dobermann.SystemEventHeaderOptions) error {
	return nil
}

func (m *mockGlobalStream) getEvents() []proto.Message {
	m.mu.Lock()
	defer m.mu.Unlock()
	copied := make([]proto.Message, len(m.domainEvents))
	copy(copied, m.domainEvents)
	return copied
}

var _ dobermann.GlobalEventStream = (*mockGlobalStream)(nil)

// ======================================================================
// 1. Client Routing & Intersite Messaging Across Nodes
// ======================================================================

func TestCluster_ClientRoutingAndInboxDiscovery(t *testing.T) {
	rdb := getTestRedis(t)
	ctx := context.Background()

	store := session.NewRedisSessionStore(rdb.Raw())

	// Node 1 & Node 2 registries
	regNode1 := dobermann.NewRegistry()
	regNode1.SetSessionStore(store, "server-node-1")

	regNode2 := dobermann.NewRegistry()
	regNode2.SetSessionStore(store, "server-node-2")

	// Client-A connects to Node 1
	sessA := dobermann.NewClientSession("client-A", "user-42", dobermann.NewGRPCClientConnection())
	regNode1.RegisterSession(sessA)

	// Node 2 discovers Client-A's physical location in Redis
	loc, err := store.GetClientLocation(ctx, "client-A")
	require.NoError(t, err)
	assert.Equal(t, "server-node-1", loc.ServerID)

	// Node 1 subscribes to its inter-server inbox
	node1Inbox, cancelInbox, err := store.SubscribeServerInbox(ctx, "server-node-1")
	require.NoError(t, err)
	defer cancelInbox()

	// Node 2 sends a routed message targeted at Client-A on Node 1
	forwardPayload := []byte(`{"target_client":"client-A","action":"refresh_view"}`)
	err = store.PublishToServer(ctx, loc.ServerID, forwardPayload)
	require.NoError(t, err)

	// Assert Node 1 receives the forwarded message from Node 2
	select {
	case msg := <-node1Inbox:
		assert.Equal(t, forwardPayload, msg)
	case <-time.After(2 * time.Second):
		t.Fatal("timed out waiting for message routed to Node 1 inbox")
	}
}

// ======================================================================
// 2. Cross-Server Room Event Synchronization (Request on Node 2 -> Socket on Node 1)
// ======================================================================

func TestCluster_CrossServerRoomEventSync(t *testing.T) {
	rdb := getTestRedis(t)
	ctx := context.Background()

	store := session.NewRedisSessionStore(rdb.Raw())
	eventBus := infraredis.NewRedisEventBus(rdb)

	// Server Node 1
	regNode1 := dobermann.NewRegistry()
	regNode1.SetSessionStore(store, "server-node-1")
	roomHubNode1 := dobermann.NewRoomHub(regNode1, eventBus)

	// Server Node 2
	regNode2 := dobermann.NewRegistry()
	regNode2.SetSessionStore(store, "server-node-2")
	roomHubNode2 := dobermann.NewRoomHub(regNode2, eventBus)

	// Client-A connects to Node 1 with a live socket/stream
	streamA := &mockGlobalStream{}
	sessA := dobermann.NewClientSession("client-A", "user-A", dobermann.NewGRPCClientConnection())
	sessA.SetGlobalStream(streamA)
	regNode1.RegisterSession(sessA)

	// Client-B connects to Node 2 with a live socket/stream
	streamB := &mockGlobalStream{}
	sessB := dobermann.NewClientSession("client-B", "user-B", dobermann.NewGRPCClientConnection())
	sessB.SetGlobalStream(streamB)
	regNode2.RegisterSession(sessB)

	// Both clients join the same room on their respective server nodes
	roomID := uuid.New().String()
	err := roomHubNode1.JoinRoom(ctx, roomID, "client-A")
	require.NoError(t, err)
	err = roomHubNode2.JoinRoom(ctx, roomID, "client-B")
	require.NoError(t, err)

	// Verify Redis indexes both clients across the cluster
	roomMembers, err := store.GetRoomClients(ctx, roomID)
	require.NoError(t, err)
	assert.ElementsMatch(t, []string{"client-A", "client-B"}, roomMembers)

	// Allow Redis subscription goroutines to establish
	time.Sleep(100 * time.Millisecond)

	// Request arrives on Node 2: broadcast track change to room (excluding caller client-B)
	trackChangeEvt := wrapperspb.String("Track changed: Daft Punk - One More Time")
	err = roomHubNode2.BroadcastToRoom(ctx, roomID, trackChangeEvt, "client-B")
	require.NoError(t, err)

	// Assert Client-A on Node 1 receives the event through Redis Pub/Sub
	require.Eventually(t, func() bool {
		events := streamA.getEvents()
		return len(events) > 0
	}, 2*time.Second, 50*time.Millisecond, "Client A on Node 1 should receive event broadcast from Node 2")

	// Echo suppression check: Client B on Node 2 was the initiator, so it should not receive its own broadcast
	assert.Empty(t, streamB.getEvents(), "Client B on Node 2 should be echo-suppressed")
}

// ======================================================================
// 3. Server Shutdown & Seamless Failover (Node 1 -> Node 2 Reconnection)
// ======================================================================

func TestCluster_ServerShutdownAndSessionFailover(t *testing.T) {
	rdb := getTestRedis(t)
	ctx := context.Background()

	store := session.NewRedisSessionStore(rdb.Raw())

	// Persist authenticated auth session in central Redis (TTL 1 hour)
	sessionToken := "shared-auth-token-12345"
	sessionRecord := &dobermann.SessionRecord{
		SessionToken: sessionToken,
		UserID:       "user-music-lover",
		ClientID:     "mobile-client-99",
		CreatedAt:    time.Now().Unix(),
		ExpiresAt:    time.Now().Add(time.Hour).Unix(),
	}
	err := store.SaveSession(ctx, sessionRecord, time.Hour)
	require.NoError(t, err)

	// 1. Client connects to Server 1
	regNode1 := dobermann.NewRegistry()
	regNode1.SetSessionStore(store, "server-node-1")

	sessNode1 := dobermann.NewClientSession("mobile-client-99", "user-music-lover", dobermann.NewGRPCClientConnection())
	regNode1.RegisterSession(sessNode1)

	// Verify location is Server 1
	loc1, err := store.GetClientLocation(ctx, "mobile-client-99")
	require.NoError(t, err)
	assert.Equal(t, "server-node-1", loc1.ServerID)

	// 2. Server 1 shuts down / terminates connection
	regNode1.UnregisterSession("mobile-client-99")

	// 3. Client reconnects to Server 2 with the same session token
	regNode2 := dobermann.NewRegistry()
	regNode2.SetSessionStore(store, "server-node-2")

	// Server 2 validates session from central Redis without needing Server 1
	recoveredSession, err := store.GetSession(ctx, sessionToken)
	require.NoError(t, err)
	assert.Equal(t, "user-music-lover", recoveredSession.UserID)

	// Server 2 registers the reconnecting client
	sessNode2 := dobermann.NewClientSession("mobile-client-99", recoveredSession.UserID, dobermann.NewGRPCClientConnection())
	regNode2.RegisterSession(sessNode2)

	// 4. Verify Redis routing now points cleanly to Server 2
	loc2, err := store.GetClientLocation(ctx, "mobile-client-99")
	require.NoError(t, err)
	assert.Equal(t, "server-node-2", loc2.ServerID, "Client location should failover to Server 2")
}

// ======================================================================
// 4. Shared RustFS S3 Media Across Stateless Nodes
// ======================================================================

func TestCluster_SharedS3MediaAcrossNodes(t *testing.T) {
	endpoint := os.Getenv("APP_S3_ENDPOINT")
	if endpoint == "" {
		endpoint = "http://127.0.0.1:9000"
	}
	bucket := "cluster-test-media"

	cfg := media.S3Config{
		Endpoint:  endpoint,
		Bucket:    bucket,
		AccessKey: "admin",
		SecretKey: "password123",
		Region:    "us-east-1",
	}

	ctx := context.Background()

	// Server Node 1 media store instance
	node1Store, err := media.NewStore(ctx, cfg)
	if err != nil {
		t.Skipf("skipping S3 cluster test, rustfs unavailable: %v", err)
	}

	// Server Node 2 media store instance (separate process handle)
	node2Store, err := media.NewStore(ctx, cfg)
	require.NoError(t, err)

	testKey, err := media.NewObjectKey("covers", "png")
	require.NoError(t, err)
	dummyPNG := []byte("\x89PNG\r\n\x1a\n\x00\x00\x00\rIHDR\x00\x00\x00\x01\x00\x00\x00\x01\x08\x06\x00\x00\x00\x1f\x15c4\x00\x00\x00\nIDATx\x9cc\x00\x01\x00\x00\x05\x00\x01\r\n-\xb4\x00\x00\x00\x00IEND\xaeB`\x82")

	// 1. Node 1 uploads cover image
	err = node1Store.Save(testKey, dummyPNG)
	require.NoError(t, err)

	// 2. Node 2 receives HTTP GET request for the media asset
	node2Handler := node2Store.Handler()
	req := httptest.NewRequest(http.MethodGet, "/media/"+testKey, nil)
	rec := httptest.NewRecorder()
	node2Handler.ServeHTTP(rec, req)

	// Node 2 must serve the exact bytes saved by Node 1
	assert.Equal(t, http.StatusOK, rec.Code)
	assert.Equal(t, "image/png", rec.Header().Get("Content-Type"))
	assert.Equal(t, dummyPNG, rec.Body.Bytes())

	// 3. Node 2 deletes the cover image
	node2Store.Delete(testKey)

	// 4. Node 1 subsequently gets 404
	rec1 := httptest.NewRecorder()
	node1Store.Handler().ServeHTTP(rec1, req)
	assert.Equal(t, http.StatusNotFound, rec1.Code)
}

// ======================================================================
// 5. Distributed Task Scheduler Failover Across Nodes
// ======================================================================

func TestCluster_DistributedSchedulerFailover(t *testing.T) {
	rdb := getTestRedis(t)

	// Node 1 & Node 2 schedulers connected to same Redis instance
	node1Scheduler := infraredis.NewDelayedScheduler(rdb)
	node2Scheduler := infraredis.NewDelayedScheduler(rdb)

	taskExecuted := make(chan string, 1)

	// Register task callback on Node 2
	node2Scheduler.RegisterHandler("event:auto_advance", func(ctx context.Context, itemID string) error {
		taskExecuted <- itemID
		return nil
	})

	// Node 2 worker is running in background
	workerCtx, cancelWorker := context.WithCancel(context.Background())
	defer cancelWorker()
	go node2Scheduler.Start(workerCtx, 50*time.Millisecond)

	// Node 1 schedules auto-advance for event ID 4242 in 100ms
	dueAt := time.Now().Add(100 * time.Millisecond)
	err := node1Scheduler.ScheduleAt(context.Background(), "event:auto_advance", "4242", dueAt)
	require.NoError(t, err)

	// Node 1 is abruptly "killed" (never starts a worker)

	// Assert Node 2's worker picks up the due task atomically from Redis
	select {
	case itemID := <-taskExecuted:
		assert.Equal(t, "4242", itemID, "Node 2 should execute task scheduled by Node 1")
	case <-time.After(2 * time.Second):
		t.Fatal("timed out waiting for Node 2 to claim and execute due task")
	}
}

// ======================================================================
// 6. Socket / Stream Connection Reconnection and Failover Across Nodes
// ======================================================================

func TestCluster_SocketStreamAutoReconnectAndResubscribe(t *testing.T) {
	rdb := getTestRedis(t)
	ctx := context.Background()

	store := session.NewRedisSessionStore(rdb.Raw())
	eventBus := infraredis.NewRedisEventBus(rdb)

	sessionToken := "reconnect-token-xyz"
	sessionRecord := &dobermann.SessionRecord{
		SessionToken: sessionToken,
		UserID:       "user-audiophile",
		ClientID:     "chihuahua-client-1",
		CreatedAt:    time.Now().Unix(),
		ExpiresAt:    time.Now().Add(time.Hour).Unix(),
	}
	err := store.SaveSession(ctx, sessionRecord, time.Hour)
	require.NoError(t, err)

	roomID := uuid.New().String()

	// --- Step 1: Client connects to Node 1 ---
	regNode1 := dobermann.NewRegistry()
	regNode1.SetSessionStore(store, "server-node-1")
	roomHubNode1 := dobermann.NewRoomHub(regNode1, eventBus)

	streamNode1 := &mockGlobalStream{}
	sess1 := dobermann.NewClientSession("chihuahua-client-1", "user-audiophile", dobermann.NewGRPCClientConnection())
	sess1.SetGlobalStream(streamNode1)
	regNode1.RegisterSession(sess1)
	err = roomHubNode1.JoinRoom(ctx, roomID, "chihuahua-client-1")
	require.NoError(t, err)

	// Verify initial lease on Node 1
	loc1, err := store.GetClientLocation(ctx, "chihuahua-client-1")
	require.NoError(t, err)
	assert.Equal(t, "server-node-1", loc1.ServerID)

	time.Sleep(50 * time.Millisecond)

	// Broadcast Event 1 to room from Node 1 -> Client receives it
	evt1 := wrapperspb.String("Track 1: Miles Davis - So What")
	err = roomHubNode1.BroadcastToRoom(ctx, roomID, evt1, "other-producer")
	require.NoError(t, err)

	require.Eventually(t, func() bool {
		return len(streamNode1.getEvents()) == 1
	}, 2*time.Second, 20*time.Millisecond)

	// --- Step 2: Node 1 Server crashes / closes connection abruptly ---
	regNode1.UnregisterSession("chihuahua-client-1")

	// --- Step 3: Client Chihuahua auto-reconnects to Node 2 ---
	regNode2 := dobermann.NewRegistry()
	regNode2.SetSessionStore(store, "server-node-2")
	roomHubNode2 := dobermann.NewRoomHub(regNode2, eventBus)

	// Node 2 validates session from Redis (stateless auth)
	recovered, err := store.GetSession(ctx, sessionToken)
	require.NoError(t, err)
	assert.Equal(t, "user-audiophile", recovered.UserID)

	// New stream established on Node 2 (resuming the active subscription)
	streamNode2 := &mockGlobalStream{}
	sess2 := dobermann.NewClientSession("chihuahua-client-1", recovered.UserID, dobermann.NewGRPCClientConnection())
	sess2.SetGlobalStream(streamNode2)
	regNode2.RegisterSession(sess2)
	err = roomHubNode2.JoinRoom(ctx, roomID, "chihuahua-client-1")
	require.NoError(t, err)

	// Verify location lease automatically migrated to Node 2
	loc2, err := store.GetClientLocation(ctx, "chihuahua-client-1")
	require.NoError(t, err)
	assert.Equal(t, "server-node-2", loc2.ServerID)

	time.Sleep(50 * time.Millisecond)

	// --- Step 4: Event 2 broadcast to room -> Client on Node 2 receives it seamlessly ---
	evt2 := wrapperspb.String("Track 2: John Coltrane - Blue Train")
	err = roomHubNode2.BroadcastToRoom(ctx, roomID, evt2, "other-producer")
	require.NoError(t, err)

	require.Eventually(t, func() bool {
		return len(streamNode2.getEvents()) == 1
	}, 2*time.Second, 20*time.Millisecond)

	assert.True(t, proto.Equal(evt2, streamNode2.getEvents()[0]))
}

