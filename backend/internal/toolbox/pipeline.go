package toolbox

import (
	"context"
	"fmt"
	"log"

	db "example.com/music-app/db/sqlc"
	pb "example.com/music-app/gen/go/music_room/v1"
	"github.com/jackc/pgx/v5"
	"github.com/jackc/pgx/v5/pgxpool"
	"github.com/redis/go-redis/v9"
)

// CommandMeta encapsulates causality, idempotency, and routing metadata for a command execution.
type CommandMeta struct {
	AggregateType string
	AggregateID   string
	CommandID     string
	EventType     string
	// ClientID is used strictly as a deterministic tie-breaker for concurrent Lamport clock ties.
	// It is never used as an authentication token or trusted identity claim.
	ClientID     string
	LamportClock int64
}

// EventRecorder allows domain command handlers to attach domain events to the active transaction.
type EventRecorder interface {
	Emit(eventType string, payload any)
}

// EventPublisher abstracts broadcasting persisted domain events to listeners and stream hubs.
type EventPublisher interface {
	PublishEvent(ctx context.Context, eventLog db.EventLog) error
}

// CommandPipeline manages atomic database execution, event journaling, and event fan-out.
type CommandPipeline struct {
	pool      *pgxpool.Pool
	rdb       *redis.Client
	publisher EventPublisher
}

// NewCommandPipeline constructs a new transactional command pipeline.
func NewCommandPipeline(pool *pgxpool.Pool, rdb *redis.Client, publisher EventPublisher) *CommandPipeline {
	return &CommandPipeline{
		pool:      pool,
		rdb:       rdb,
		publisher: publisher,
	}
}

// ExecuteCommand coordinates the atomic lifecycle of a state mutation:
// 1. Validates command idempotency in Redis.
// 2. Starts an isolated database transaction.
// 3. Executes the domain closure to mutate application state.
// 4. Automatically journals emitted domain events into event_log with global sequence IDs.
// 5. Commits the transaction atomically.
// 6. Broadcasts persisted events to collaborators via Redis Streams and Dobermann.
func (p *CommandPipeline) ExecuteCommand(
	ctx context.Context,
	meta CommandMeta,
	fn func(ctx context.Context, tx pgx.Tx, q *db.Queries, rec EventRecorder) error,
) (*pb.CommandAck, error) {
	// Step 1: Idempotency check via Redis
	if isDuplicate, err := p.isDuplicateCommand(ctx, meta.CommandID); err != nil {
		return nil, err
	} else if isDuplicate {
		log.Printf("[Dobermann Pipeline] Command %s (Aggregate: %s/%s) is duplicate, skipping execution", meta.CommandID, meta.AggregateType, meta.AggregateID)
		return p.buildSuccessAck(meta, 0), nil
	}

	// Step 2: Open atomic transaction
	tx, err := p.pool.Begin(ctx)
	if err != nil {
		return nil, fmt.Errorf("failed to begin transaction: %w", err)
	}
	defer tx.Rollback(ctx)

	q := db.New(tx)
	recorder := newEventCollector(meta.EventType)

	// Step 3: Execute domain logic
	if err := fn(ctx, tx, q, recorder); err != nil {
		return nil, err
	}

	// Step 4: Persist domain events to event_log
	emittedLogs, lastSeqID, err := p.persistDomainEvents(ctx, q, meta, recorder.events)
	if err != nil {
		return nil, err
	}

	// Step 5: Commit transaction
	if err := tx.Commit(ctx); err != nil {
		return nil, fmt.Errorf("failed to commit transaction: %w", err)
	}

	// Step 6: Post-commit asynchronous fan-out
	p.dispatchEventsToCollaborators(ctx, emittedLogs)

	return p.buildSuccessAck(meta, lastSeqID), nil
}
