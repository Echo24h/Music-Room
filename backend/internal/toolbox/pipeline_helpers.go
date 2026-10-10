package toolbox

import (
	"context"
	"encoding/json"
	"fmt"
	"time"

	db "example.com/music-app/db/sqlc"
	pb "example.com/music-app/gen/go/music_room/v1"
	"github.com/jackc/pgx/v5/pgtype"
)

type pendingEvent struct {
	eventType string
	payload   any
}

type eventCollector struct {
	defaultType string
	events      []pendingEvent
}

func newEventCollector(defaultType string) *eventCollector {
	return &eventCollector{
		defaultType: defaultType,
		events:      make([]pendingEvent, 0, 4),
	}
}

func (c *eventCollector) Emit(eventType string, payload any) {
	if eventType == "" {
		eventType = c.defaultType
	}
	c.events = append(c.events, pendingEvent{
		eventType: eventType,
		payload:   payload,
	})
}

// isDuplicateCommand checks Redis to see if commandID has already been received within the TTL window.
func (p *CommandPipeline) isDuplicateCommand(ctx context.Context, commandID string) (bool, error) {
	if p.rdb == nil || commandID == "" {
		return false, nil
	}
	idempKey := "cmd:idemp:" + commandID
	set, err := p.rdb.SetNX(ctx, idempKey, "1", 60*time.Second).Result()
	if err != nil {
		return false, fmt.Errorf("idempotency check error: %w", err)
	}
	return !set, nil
}

// persistDomainEvents marshals each emitted domain event, writes to event_log, and returns the rows.
func (p *CommandPipeline) persistDomainEvents(
	ctx context.Context,
	q *db.Queries,
	meta CommandMeta,
	events []pendingEvent,
) ([]db.EventLog, int64, error) {
	var emitted []db.EventLog
	var lastSeq int64

	for _, evt := range events {
		payloadBytes, err := json.Marshal(evt.payload)
		if err != nil {
			return nil, 0, fmt.Errorf("failed to marshal event payload: %w", err)
		}

		// ClientID is passed strictly for CRDT tie-breaking when two events share identical Lamport clocks.
		var clientIDPg pgtype.Text
		if meta.ClientID != "" {
			clientIDPg = pgtype.Text{String: meta.ClientID, Valid: true}
		}

		row, err := q.AppendGlobalEventLog(ctx, db.AppendGlobalEventLogParams{
			AggregateType: meta.AggregateType,
			AggregateID:   meta.AggregateID,
			EventType:     evt.eventType,
			Payload:       payloadBytes,
			ClientID:      clientIDPg,
		})
		if err != nil {
			return nil, 0, fmt.Errorf("failed to append event log: %w", err)
		}
		lastSeq = row.SequenceID
		emitted = append(emitted, row)
	}

	return emitted, lastSeq, nil
}

// dispatchEventsToCollaborators publishes newly recorded events to in-memory streams and Redis.
func (p *CommandPipeline) dispatchEventsToCollaborators(ctx context.Context, logs []db.EventLog) {
	if p.publisher == nil {
		return
	}
	for _, row := range logs {
		_ = p.publisher.PublishEvent(ctx, row)
	}
}

// buildSuccessAck constructs a standardized CommandAck with causality headers.
func (p *CommandPipeline) buildSuccessAck(meta CommandMeta, sequenceID int64) *pb.CommandAck {
	return &pb.CommandAck{
		CommandId:    meta.CommandID,
		AggregateId:  meta.AggregateID,
		SequenceId:   uint64(sequenceID),
		LamportClock: uint64(meta.LamportClock),
		Status:       pb.CommandStatus_COMMAND_STATUS_SUCCESS,
	}
}
