package infraredis

import (
	"context"
	"encoding/json"
	"errors"
	"fmt"
	"strconv"
	"time"

	dobermann "github.com/TomWeimer/Dobermann"
	"github.com/redis/go-redis/v9"
)

// RedisSessionStore implements dobermann.DistributedSessionStore using Redis as the central backing store.
type RedisSessionStore struct {
	rdb *redis.Client
}

// NewRedisSessionStore creates a new RedisSessionStore.
func NewRedisSessionStore(rdb *redis.Client) *RedisSessionStore {
	return &RedisSessionStore{rdb: rdb}
}

var _ dobermann.DistributedSessionStore = (*RedisSessionStore)(nil)

// ======================================================================
// 1. Session Auth & Metadata (session:{token})
// ======================================================================

func (s *RedisSessionStore) SaveSession(ctx context.Context, record *dobermann.SessionRecord, ttl time.Duration) error {
	if record == nil || record.SessionToken == "" {
		return errors.New("cannot save nil session or empty session token")
	}

	data, err := json.Marshal(record)
	if err != nil {
		return fmt.Errorf("marshal session record: %w", err)
	}

	key := "session:" + record.SessionToken
	return s.rdb.Set(ctx, key, data, ttl).Err()
}

func (s *RedisSessionStore) GetSession(ctx context.Context, token string) (*dobermann.SessionRecord, error) {
	if token == "" {
		return nil, errors.New("empty session token")
	}

	key := "session:" + token
	data, err := s.rdb.Get(ctx, key).Bytes()
	if err != nil {
		if errors.Is(err, redis.Nil) {
			return nil, fmt.Errorf("session token not found: %s", token)
		}
		return nil, err
	}

	var record dobermann.SessionRecord
	if err := json.Unmarshal(data, &record); err != nil {
		return nil, fmt.Errorf("unmarshal session record: %w", err)
	}

	return &record, nil
}

func (s *RedisSessionStore) TouchSession(ctx context.Context, token string, ttl time.Duration) error {
	if token == "" {
		return errors.New("empty session token")
	}

	key := "session:" + token
	ok, err := s.rdb.Expire(ctx, key, ttl).Result()
	if err != nil {
		return err
	}
	if !ok {
		return fmt.Errorf("session token not found: %s", token)
	}
	return nil
}

func (s *RedisSessionStore) RevokeSession(ctx context.Context, token string) error {
	if token == "" {
		return nil
	}
	return s.rdb.Del(ctx, "session:"+token).Err()
}

// ======================================================================
// 2. Client Connection Location (client:location:{client_id})
// ======================================================================

func (s *RedisSessionStore) SetClientLocation(ctx context.Context, clientID string, loc *dobermann.ClientLocation, ttl time.Duration) error {
	if clientID == "" || loc == nil {
		return errors.New("clientID and loc must not be empty")
	}

	data, err := json.Marshal(loc)
	if err != nil {
		return fmt.Errorf("marshal client location: %w", err)
	}

	key := "client:location:" + clientID
	return s.rdb.Set(ctx, key, data, ttl).Err()
}

func (s *RedisSessionStore) GetClientLocation(ctx context.Context, clientID string) (*dobermann.ClientLocation, error) {
	if clientID == "" {
		return nil, errors.New("empty clientID")
	}

	key := "client:location:" + clientID
	data, err := s.rdb.Get(ctx, key).Bytes()
	if err != nil {
		if errors.Is(err, redis.Nil) {
			return nil, fmt.Errorf("client location not found: %s", clientID)
		}
		return nil, err
	}

	var loc dobermann.ClientLocation
	if err := json.Unmarshal(data, &loc); err != nil {
		return nil, fmt.Errorf("unmarshal client location: %w", err)
	}

	return &loc, nil
}

func (s *RedisSessionStore) RefreshClientLocation(ctx context.Context, clientID string, ttl time.Duration) error {
	if clientID == "" {
		return errors.New("empty clientID")
	}

	key := "client:location:" + clientID
	ok, err := s.rdb.Expire(ctx, key, ttl).Result()
	if err != nil {
		return err
	}
	if !ok {
		return fmt.Errorf("client location not found: %s", clientID)
	}
	return nil
}

func (s *RedisSessionStore) RemoveClientLocation(ctx context.Context, clientID string) error {
	if clientID == "" {
		return nil
	}
	return s.rdb.Del(ctx, "client:location:"+clientID).Err()
}

// ======================================================================
// 3. User Devices Index (user:clients:{user_id})
// ======================================================================

func (s *RedisSessionStore) AddUserClient(ctx context.Context, userID, clientID string) error {
	if userID == "" || clientID == "" {
		return errors.New("userID and clientID must not be empty")
	}
	return s.rdb.SAdd(ctx, "user:clients:"+userID, clientID).Err()
}

func (s *RedisSessionStore) RemoveUserClient(ctx context.Context, userID, clientID string) error {
	if userID == "" || clientID == "" {
		return nil
	}
	return s.rdb.SRem(ctx, "user:clients:"+userID, clientID).Err()
}

func (s *RedisSessionStore) GetUserClients(ctx context.Context, userID string) ([]string, error) {
	if userID == "" {
		return []string{}, nil
	}
	return s.rdb.SMembers(ctx, "user:clients:"+userID).Result()
}

// ======================================================================
// 4. Inter-Server Messaging (server:inbox:{server_id})
// ======================================================================

func (s *RedisSessionStore) PublishToServer(ctx context.Context, targetServerID string, payload []byte) error {
	if targetServerID == "" {
		return errors.New("empty targetServerID")
	}
	channel := "server:inbox:" + targetServerID
	return s.rdb.Publish(ctx, channel, payload).Err()
}

func (s *RedisSessionStore) SubscribeServerInbox(ctx context.Context, serverID string) (<-chan []byte, func(), error) {
	if serverID == "" {
		return nil, nil, errors.New("empty serverID")
	}

	channel := "server:inbox:" + serverID
	pubsub := s.rdb.Subscribe(ctx, channel)

	// Verify subscription was created
	_, err := pubsub.Receive(ctx)
	if err != nil {
		_ = pubsub.Close()
		return nil, nil, fmt.Errorf("subscribe to server inbox %s: %w", serverID, err)
	}

	msgCh := make(chan []byte, 64)
	stopOnce := false

	go func() {
		defer close(msgCh)
		ch := pubsub.Channel()
		for msg := range ch {
			msgCh <- []byte(msg.Payload)
		}
	}()

	cancel := func() {
		if !stopOnce {
			stopOnce = true
			_ = pubsub.Close()
		}
	}

	return msgCh, cancel, nil
}

// ======================================================================
// 5. Room / Aggregate Membership (room:clients:{room_id}, client:rooms:{client_id})
// ======================================================================

func (s *RedisSessionStore) AddRoomClient(ctx context.Context, roomID, clientID string) error {
	if roomID == "" || clientID == "" {
		return errors.New("roomID and clientID must not be empty")
	}

	pipe := s.rdb.TxPipeline()
	pipe.SAdd(ctx, "room:clients:"+roomID, clientID)
	pipe.SAdd(ctx, "client:rooms:"+clientID, roomID)
	_, err := pipe.Exec(ctx)
	return err
}

func (s *RedisSessionStore) RemoveRoomClient(ctx context.Context, roomID, clientID string) error {
	if roomID == "" || clientID == "" {
		return nil
	}

	pipe := s.rdb.TxPipeline()
	pipe.SRem(ctx, "room:clients:"+roomID, clientID)
	pipe.SRem(ctx, "client:rooms:"+clientID, roomID)
	_, err := pipe.Exec(ctx)
	return err
}

func (s *RedisSessionStore) GetRoomClients(ctx context.Context, roomID string) ([]string, error) {
	if roomID == "" {
		return []string{}, nil
	}
	return s.rdb.SMembers(ctx, "room:clients:"+roomID).Result()
}

func (s *RedisSessionStore) GetClientRooms(ctx context.Context, clientID string) ([]string, error) {
	if clientID == "" {
		return []string{}, nil
	}
	return s.rdb.SMembers(ctx, "client:rooms:"+clientID).Result()
}

// ======================================================================
// 6. Server-to-Client Message Cache & ACK (client:messages:{client_id})
// ======================================================================

func (s *RedisSessionStore) CacheClientMessage(ctx context.Context, clientID string, messageID string, payload []byte, ttl time.Duration) error {
	if clientID == "" || messageID == "" {
		return errors.New("clientID and messageID must not be empty")
	}

	key := "client:messages:" + clientID
	pipe := s.rdb.TxPipeline()
	pipe.HSet(ctx, key, messageID, payload)
	if ttl > 0 {
		pipe.Expire(ctx, key, ttl)
	}
	_, err := pipe.Exec(ctx)
	return err
}

func (s *RedisSessionStore) AcknowledgeClientMessage(ctx context.Context, clientID string, messageID string) error {
	if clientID == "" || messageID == "" {
		return nil
	}
	return s.rdb.HDel(ctx, "client:messages:"+clientID, messageID).Err()
}

func (s *RedisSessionStore) GetPendingClientMessages(ctx context.Context, clientID string) (map[string][]byte, error) {
	if clientID == "" {
		return map[string][]byte{}, nil
	}

	res, err := s.rdb.HGetAll(ctx, "client:messages:"+clientID).Result()
	if err != nil {
		return nil, err
	}

	out := make(map[string][]byte, len(res))
	for k, v := range res {
		out[k] = []byte(v)
	}
	return out, nil
}

// ======================================================================
// 7. Collaborator Command Sequence Log for Catchup (room:commands:{room_id})
// ======================================================================

func (s *RedisSessionStore) AppendRoomCommand(ctx context.Context, roomID string, payload []byte) (int64, error) {
	if roomID == "" {
		return 0, errors.New("roomID must not be empty")
	}

	seqKey := "room:sequence:" + roomID
	seq, err := s.rdb.Incr(ctx, seqKey).Result()
	if err != nil {
		return 0, fmt.Errorf("incr sequence for room %s: %w", roomID, err)
	}

	record := &dobermann.OrderedCommand{
		SequenceID: seq,
		RoomID:     roomID,
		Payload:    payload,
		CreatedAt:  time.Now().UnixMilli(),
	}

	data, err := json.Marshal(record)
	if err != nil {
		return 0, fmt.Errorf("marshal ordered command: %w", err)
	}

	cmdKey := "room:commands:" + roomID
	err = s.rdb.ZAdd(ctx, cmdKey, redis.Z{
		Score:  float64(seq),
		Member: data,
	}).Err()
	if err != nil {
		return 0, fmt.Errorf("zadd command for room %s: %w", roomID, err)
	}

	return seq, nil
}

func (s *RedisSessionStore) GetRoomCommandsSince(ctx context.Context, roomID string, lastSequenceID int64, limit int64) ([]*dobermann.OrderedCommand, error) {
	if roomID == "" {
		return nil, errors.New("roomID must not be empty")
	}

	cmdKey := "room:commands:" + roomID
	opt := &redis.ZRangeBy{
		Min:    fmt.Sprintf("(%d", lastSequenceID),
		Max:    "+inf",
		Offset: 0,
		Count:  limit,
	}

	rawItems, err := s.rdb.ZRangeByScore(ctx, cmdKey, opt).Result()
	if err != nil {
		return nil, fmt.Errorf("zrangebyscore for room %s: %w", roomID, err)
	}

	commands := make([]*dobermann.OrderedCommand, 0, len(rawItems))
	for _, raw := range rawItems {
		var cmd dobermann.OrderedCommand
		if err := json.Unmarshal([]byte(raw), &cmd); err != nil {
			continue // Skip malformed item gracefully
		}
		commands = append(commands, &cmd)
	}

	return commands, nil
}

// ======================================================================
// 8. Client Sync State (sync:state:{client_id})
// ======================================================================

// setLastSyncScript only moves the watermark forward: a late or duplicate ack
// with a lower sequence id is ignored.
var setLastSyncScript = redis.NewScript(`
local cur = tonumber(redis.call('HGET', KEYS[1], 'last_seq') or '-1')
if tonumber(ARGV[2]) >= cur then
  redis.call('HSET', KEYS[1], 'last_sync_at', ARGV[1], 'last_seq', ARGV[2])
  return 1
end
return 0
`)

func (s *RedisSessionStore) SetLastSync(ctx context.Context, clientID string, ts time.Time, seqID int64) error {
	if clientID == "" {
		return errors.New("empty clientID")
	}
	key := "sync:state:" + clientID
	return setLastSyncScript.Run(ctx, s.rdb, []string{key}, ts.UnixMilli(), seqID).Err()
}

func (s *RedisSessionStore) GetLastSync(ctx context.Context, clientID string) (time.Time, int64, bool, error) {
	if clientID == "" {
		return time.Time{}, 0, false, errors.New("empty clientID")
	}
	res, err := s.rdb.HGetAll(ctx, "sync:state:"+clientID).Result()
	if err != nil {
		return time.Time{}, 0, false, err
	}
	if len(res) == 0 {
		return time.Time{}, 0, false, nil
	}
	ms, err := strconv.ParseInt(res["last_sync_at"], 10, 64)
	if err != nil {
		return time.Time{}, 0, false, fmt.Errorf("parse last_sync_at: %w", err)
	}
	seq, _ := strconv.ParseInt(res["last_seq"], 10, 64)
	return time.UnixMilli(ms), seq, true, nil
}
