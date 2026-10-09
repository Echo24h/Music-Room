-- name: AppendEventLog :one
INSERT INTO event_log (
    aggregate_type,
    aggregate_id,
    sequence_id,
    event_type,
    payload,
    client_id
) VALUES (
    $1, $2, $3, $4, $5, $6
)
RETURNING *;

-- name: ListEventLogsSince :many
SELECT * FROM event_log
WHERE aggregate_type = sqlc.arg('aggregate_type')
  AND aggregate_id = sqlc.arg('aggregate_id')
  AND sequence_id > sqlc.arg('since_sequence_id')
ORDER BY sequence_id ASC;

-- name: ListEventLogsForAggregate :many
SELECT * FROM event_log
WHERE aggregate_type = sqlc.arg('aggregate_type')
  AND aggregate_id = sqlc.arg('aggregate_id')
ORDER BY sequence_id ASC;

-- name: GetEventLogBySequence :one
SELECT * FROM event_log
WHERE aggregate_type = sqlc.arg('aggregate_type')
  AND aggregate_id = sqlc.arg('aggregate_id')
  AND sequence_id = sqlc.arg('sequence_id');

-- name: GetLatestEventLogSequence :one
SELECT COALESCE(MAX(sequence_id), 0)::BIGINT AS latest_sequence_id
FROM event_log
WHERE aggregate_type = sqlc.arg('aggregate_type')
  AND aggregate_id = sqlc.arg('aggregate_id');

-- name: ListEventLogsSinceTimestamp :many
SELECT * FROM event_log
WHERE created_at > $1
ORDER BY created_at ASC, id ASC
LIMIT $2;

-- name: AppendGlobalEventLog :one
INSERT INTO event_log (
    aggregate_type,
    aggregate_id,
    event_type,
    payload,
    client_id
) VALUES (
    $1, $2, $3, $4, $5
)
RETURNING *;

-- name: ListGlobalEventLogsSince :many
SELECT * FROM event_log
WHERE sequence_id > $1
ORDER BY sequence_id ASC
LIMIT $2;

-- name: GetLatestGlobalSequenceID :one
SELECT COALESCE(MAX(sequence_id), 0)::BIGINT AS latest_sequence_id
FROM event_log;

-- name: GetLatestSequenceIDForAggregate :one
SELECT COALESCE(MAX(sequence_id), 0)::BIGINT AS latest_sequence_id
FROM event_log
WHERE aggregate_id = $1;

-- name: GetLatestSequenceIDsForAggregates :many
SELECT aggregate_id, COALESCE(MAX(sequence_id), 0)::BIGINT AS latest_sequence_id
FROM event_log
WHERE aggregate_id = ANY($1::varchar[])
GROUP BY aggregate_id;

-- name: GetLatestEventLogsForAggregates :many
SELECT DISTINCT ON (aggregate_id)
    aggregate_id,
    sequence_id,
    client_id
FROM event_log
WHERE aggregate_id = ANY($1::varchar[])
ORDER BY aggregate_id, sequence_id DESC;

