package toolbox

import (
	"context"
	"fmt"
	"time"

	"github.com/redis/go-redis/v9"
)

// RoomManager provides high-level collaborative session tracking and fan-out via Redis.
type RoomManager struct {
	rdb *redis.Client
}

// NewRoomManager constructs a new RoomManager.
func NewRoomManager(rdb *redis.Client) *RoomManager {
	return &RoomManager{rdb: rdb}
}

// JoinRoom registers a client connection as an active participant in a room with a 2-hour TTL.
func (m *RoomManager) JoinRoom(ctx context.Context, roomID, clientID, userID string) error {
	if m.rdb == nil || roomID == "" || clientID == "" {
		return nil
	}
	pipe := m.rdb.TxPipeline()
	pipe.SAdd(ctx, fmt.Sprintf("room:%s:clients", roomID), clientID)
	if userID != "" {
		pipe.SAdd(ctx, fmt.Sprintf("room:%s:users", roomID), userID)
	}
	pipe.SAdd(ctx, fmt.Sprintf("client:%s:rooms", clientID), roomID)
	pipe.Expire(ctx, fmt.Sprintf("room:%s:clients", roomID), 2*time.Hour)
	_, err := pipe.Exec(ctx)
	return err
}

// LeaveRoom removes a client connection from a room.
func (m *RoomManager) LeaveRoom(ctx context.Context, roomID, clientID, userID string) error {
	if m.rdb == nil || roomID == "" || clientID == "" {
		return nil
	}
	pipe := m.rdb.TxPipeline()
	pipe.SRem(ctx, fmt.Sprintf("room:%s:clients", roomID), clientID)
	if userID != "" {
		pipe.SRem(ctx, fmt.Sprintf("room:%s:users", roomID), userID)
	}
	pipe.SRem(ctx, fmt.Sprintf("client:%s:rooms", clientID), roomID)
	_, err := pipe.Exec(ctx)
	return err
}

// GetActiveClientCount returns the number of connected clients in a room.
func (m *RoomManager) GetActiveClientCount(ctx context.Context, roomID string) (int64, error) {
	if m.rdb == nil || roomID == "" {
		return 0, nil
	}
	return m.rdb.SCard(ctx, fmt.Sprintf("room:%s:clients", roomID)).Result()
}

// GetRoomClients returns all client connection IDs in a room.
func (m *RoomManager) GetRoomClients(ctx context.Context, roomID string) ([]string, error) {
	if m.rdb == nil || roomID == "" {
		return nil, nil
	}
	return m.rdb.SMembers(ctx, fmt.Sprintf("room:%s:clients", roomID)).Result()
}

// GetRoomUsers returns all unique user IDs currently connected to a room.
func (m *RoomManager) GetRoomUsers(ctx context.Context, roomID string) ([]string, error) {
	if m.rdb == nil || roomID == "" {
		return nil, nil
	}
	return m.rdb.SMembers(ctx, fmt.Sprintf("room:%s:users", roomID)).Result()
}

// BroadcastToRoom publishes a payload string across Redis to all nodes serving participants of roomID.
func (m *RoomManager) BroadcastToRoom(ctx context.Context, roomID string, payload []byte) error {
	if m.rdb == nil || roomID == "" {
		return nil
	}
	return m.rdb.Publish(ctx, fmt.Sprintf("room:channel:%s", roomID), payload).Err()
}
