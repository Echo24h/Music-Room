package eventstream

import (
	"context"
	"encoding/json"
	"fmt"
	"strconv"
	"strings"
	"sync"
	"time"

	db "example.com/music-app/db/sqlc"
	dobermann "github.com/TomWeimer/Dobermann"
	gooddogsv1 "github.com/TomWeimer/GoodDogs/gen/go/gooddogs/v1"
	"github.com/jackc/pgx/v5/pgtype"
	"github.com/jackc/pgx/v5/pgxpool"
	"github.com/redis/go-redis/v9"
	"google.golang.org/grpc/metadata"
	"google.golang.org/protobuf/types/known/anypb"
)

var _ dobermann.EventStreamer = (*RedisPostgresEventStreamer)(nil)

type subscriber struct {
	ch       chan *gooddogsv1.GlobalEnvelope
	userID   string
	clientID string
}

// RedisPostgresEventStreamer implements dobermann.EventStreamer backed by Redis Streams
// (for fast hot-cache replay and real-time streaming) and PostgreSQL event_log
// (for durable cold replay and long-offline catchup).
type RedisPostgresEventStreamer struct {
	rdb       *redis.Client
	pool      *pgxpool.Pool
	streamKey string

	mu   sync.RWMutex
	subs map[string]*subscriber
	subCounter uint64
}

// NewStreamer creates a new unified EventStreamer.
func NewStreamer(rdb *redis.Client, pool *pgxpool.Pool, streamKey string) *RedisPostgresEventStreamer {
	if streamKey == "" {
		streamKey = "events:stream"
	}
	return &RedisPostgresEventStreamer{
		rdb:       rdb,
		pool:      pool,
		streamKey: streamKey,
		subs:      make(map[string]*subscriber),
	}
}

// PublishEvent persists an event to the Redis Stream hot cache and notifies in-process listeners.
func (s *RedisPostgresEventStreamer) PublishEvent(ctx context.Context, eventLog db.EventLog) error {
	createdAtMs := eventLog.CreatedAt.Time.UnixMilli()
	if createdAtMs <= 0 {
		createdAtMs = time.Now().UnixMilli()
	}

	clientIDStr := ""
	if eventLog.ClientID.Valid {
		clientIDStr = eventLog.ClientID.String
	}

	// 1. Add to Redis Stream if client available
	if s.rdb != nil {
		values := map[string]interface{}{
			"aggregate_type": eventLog.AggregateType,
			"aggregate_id":   eventLog.AggregateID,
			"sequence_id":    strconv.FormatInt(eventLog.SequenceID, 10),
			"event_type":     eventLog.EventType,
			"payload":        string(eventLog.Payload),
			"client_id":      clientIDStr,
			"created_at_ms":  strconv.FormatInt(createdAtMs, 10),
		}

		_ = s.rdb.XAdd(ctx, &redis.XAddArgs{
			Stream: s.streamKey,
			MaxLen: 10000,
			Approx: true,
			Values: values,
		}).Err()
	}

	// 2. Broadcast to active global subscribers
	s.mu.RLock()
	defer s.mu.RUnlock()

	var clientIDPtr *string
	if clientIDStr != "" {
		clientIDPtr = &clientIDStr
	}

	env := &gooddogsv1.GlobalEnvelope{
		DemuxEvent:  eventLog.EventType,
		AggregateId: &eventLog.AggregateID,
		Payload: &gooddogsv1.GlobalEnvelope_DomainEvent{
			DomainEvent: &anypb.Any{Value: eventLog.Payload},
		},
	}
	if clientIDPtr != nil {
		env.Headers = map[string]string{
			"x-client-id": *clientIDPtr,
		}
	}

	for _, sub := range s.subs {
		select {
		case sub.ch <- env:
		default:
			// Non-blocking drop if consumer buffer is full
		}
	}

	return nil
}

const (
	MaxDeltaGap        = int64(500)
	MaxOfflineDuration = 24 * time.Hour
)

// ReplayEvents implements dual-mode catchup:
// 1. Snapshot catchup: triggered if sequence gap > MaxDeltaGap or client last connection > MaxOfflineDuration.
// 2. Delta catchup: replays missed incremental events with client-side echo filtering.
func (s *RedisPostgresEventStreamer) ReplayEvents(ctx context.Context, lastSyncTimestamp int64) ([]*gooddogsv1.CatchupFrameDTO, int64, bool, error) {
	const batchLimit = 500

	clientID := extractClientIDFromContext(ctx)

	if s.pool != nil {
		queries := db.New(s.pool)
		latestGlobalSeq, _ := queries.GetLatestGlobalSequenceID(ctx)

		// 1. Check client connection metadata to decide catchup mode
		var clientAckSeq int64
		if lastSyncTimestamp > 0 && lastSyncTimestamp < 1_000_000_000_000 {
			clientAckSeq = lastSyncTimestamp
		}

		conn, err := queries.GetClientConnection(ctx, clientID)
		if err == nil {
			if conn.LastAckSequenceID > clientAckSeq {
				clientAckSeq = conn.LastAckSequenceID
			}

			gap := latestGlobalSeq - clientAckSeq
			offlineDuration := time.Since(conn.LastConnectedAt.Time)

			// Snapshot Catchup triggered if gap exceeds threshold or client was offline too long
			if gap > MaxDeltaGap || (conn.LastConnectedAt.Valid && offlineDuration > MaxOfflineDuration) {
				snapshotPayload, _ := json.Marshal(map[string]any{
					"catchup_mode":         "snapshot",
					"reason":               "gap_or_offline_duration_exceeded",
					"gap":                  gap,
					"offline_duration_sec": int64(offlineDuration.Seconds()),
					"latest_sequence_id":   latestGlobalSeq,
				})

				status200 := int32(200)
				snapshotFrame := &gooddogsv1.CatchupFrameDTO{
					DemuxEvent:  "system.snapshot_required",
					FrameId:     fmt.Sprintf("system:%d", latestGlobalSeq),
					SequenceId:  latestGlobalSeq,
					Timestamp:   time.Now().UnixMilli(),
					Event:       "system.snapshot_required",
					Payload:     &anypb.Any{Value: snapshotPayload},
					AggregateId: "system",
					StatusCode:  &status200,
				}

				// Refresh client last connection date on server
				_, _ = queries.UpsertClientConnection(ctx, db.UpsertClientConnectionParams{
					ClientID:          clientID,
					LastConnectedAt:   pgtype.Timestamptz{Time: time.Now(), Valid: true},
					LastAckSequenceID: latestGlobalSeq,
				})

				return []*gooddogsv1.CatchupFrameDTO{snapshotFrame}, latestGlobalSeq, false, nil
			}
		} else {
			// Register newly connected client
			if clientID != "" {
				_, _ = queries.UpsertClientConnection(ctx, db.UpsertClientConnectionParams{
					ClientID:          clientID,
					LastConnectedAt:   pgtype.Timestamptz{Time: time.Now(), Valid: true},
					LastAckSequenceID: clientAckSeq,
				})
			}
		}

		// 2. Delta Catchup mode: query sequence-ordered events from event_log
		rows, err := queries.ListGlobalEventLogsSince(ctx, db.ListGlobalEventLogsSinceParams{
			SequenceID: clientAckSeq,
			Limit:      int32(batchLimit),
		})
		if err == nil && len(rows) > 0 {
			var events []*gooddogsv1.CatchupFrameDTO
			var latestSeqID = clientAckSeq
			for _, row := range rows {
				// Echo cancellation: filter out events originated by the calling client
				if row.ClientID.Valid && row.ClientID.String != "" && row.ClientID.String == clientID {
					if row.SequenceID > latestSeqID {
						latestSeqID = row.SequenceID
					}
					continue
				}

				status200 := int32(200)
				frame := &gooddogsv1.CatchupFrameDTO{
					DemuxEvent:  row.EventType,
					FrameId:     fmt.Sprintf("%s:%d", row.AggregateID, row.SequenceID),
					SequenceId:  row.SequenceID,
					Timestamp:   row.CreatedAt.Time.UnixMilli(),
					Event:       row.EventType,
					Payload:     &anypb.Any{Value: row.Payload},
					AggregateId: row.AggregateID,
					StatusCode:  &status200,
				}
				if row.ClientID.Valid && row.ClientID.String != "" {
					cid := row.ClientID.String
					frame.ClientId = &cid
				}
				if row.SequenceID > latestSeqID {
					latestSeqID = row.SequenceID
				}
				events = append(events, frame)
			}

			// Update client connection timestamp
			if clientID != "" {
				_ = queries.UpdateClientLastAck(ctx, db.UpdateClientLastAckParams{
					ClientID:          clientID,
					LastAckSequenceID: latestSeqID,
				})
			}

			hasMore := len(rows) >= batchLimit
			return events, latestSeqID, hasMore, nil
		}
	}

	return nil, 0, false, nil
}

// SubscribeGlobal registers an observer for real-time envelopes.
func (s *RedisPostgresEventStreamer) SubscribeGlobal(ctx context.Context, userID, clientID string) (<-chan *gooddogsv1.GlobalEnvelope, func(), error) {
	ch := make(chan *gooddogsv1.GlobalEnvelope, 64)

	s.mu.Lock()
	s.subCounter++
	subID := fmt.Sprintf("sub-%d", s.subCounter)
	s.subs[subID] = &subscriber{
		ch:       ch,
		userID:   userID,
		clientID: clientID,
	}
	s.mu.Unlock()

	unsubscribe := func() {
		s.mu.Lock()
		if sub, ok := s.subs[subID]; ok {
			delete(s.subs, subID)
			close(sub.ch)
		}
		s.mu.Unlock()
	}

	return ch, unsubscribe, nil
}

// Acknowledge records the client watermark sequence progression.
func (s *RedisPostgresEventStreamer) Acknowledge(ctx context.Context, streamID string, sequenceID int64) error {
	if s.rdb != nil && streamID != "" {
		_ = s.rdb.HSet(ctx, "watermarks:"+streamID, "sequence_id", sequenceID).Err()
	}
	return nil
}

func parseRedisXMessageToCatchupFrame(msg redis.XMessage) (*gooddogsv1.CatchupFrameDTO, error) {
	aggregateID, _ := msg.Values["aggregate_id"].(string)
	eventType, _ := msg.Values["event_type"].(string)
	seqStr, _ := msg.Values["sequence_id"].(string)
	seqID, _ := strconv.ParseInt(seqStr, 10, 64)

	payloadStr, _ := msg.Values["payload"].(string)
	createdAtStr, _ := msg.Values["created_at_ms"].(string)
	createdAtMs, _ := strconv.ParseInt(createdAtStr, 10, 64)
	if createdAtMs == 0 {
		parts := strings.Split(msg.ID, "-")
		if len(parts) > 0 {
			createdAtMs, _ = strconv.ParseInt(parts[0], 10, 64)
		}
	}

	status200 := int32(200)
	frame := &gooddogsv1.CatchupFrameDTO{
		DemuxEvent:  eventType,
		FrameId:     fmt.Sprintf("%s:%d", aggregateID, seqID),
		SequenceId:  seqID,
		Timestamp:   createdAtMs,
		Event:       eventType,
		Payload:     &anypb.Any{Value: []byte(payloadStr)},
		AggregateId: aggregateID,
		StatusCode:  &status200,
	}

	if clientIDVal, ok := msg.Values["client_id"].(string); ok && clientIDVal != "" {
		frame.ClientId = &clientIDVal
	}

	return frame, nil
}

func extractClientIDFromContext(ctx context.Context) string {
	if md, ok := metadata.FromIncomingContext(ctx); ok {
		for _, key := range []string{"x-client-id", "client_id", "client-id"} {
			if vals := md.Get(key); len(vals) > 0 && vals[0] != "" {
				return vals[0]
			}
		}
	}
	return ""
}
