-- name: UpsertClientConnection :one
INSERT INTO client_connections (
    client_id,
    user_id,
    last_connected_at,
    last_ack_sequence_id,
    client_version,
    schema_version,
    updated_at
) VALUES (
    $1, $2, $3, $4, $5, $6, NOW()
)
ON CONFLICT (client_id) DO UPDATE SET
    user_id = COALESCE(EXCLUDED.user_id, client_connections.user_id),
    last_connected_at = EXCLUDED.last_connected_at,
    last_ack_sequence_id = GREATEST(client_connections.last_ack_sequence_id, EXCLUDED.last_ack_sequence_id),
    client_version = CASE WHEN EXCLUDED.client_version <> '' THEN EXCLUDED.client_version ELSE client_connections.client_version END,
    schema_version = CASE WHEN EXCLUDED.schema_version > 0 THEN EXCLUDED.schema_version ELSE client_connections.schema_version END,
    updated_at = NOW()
RETURNING *;

-- name: GetClientConnection :one
SELECT * FROM client_connections
WHERE client_id = $1;

-- name: UpdateClientLastAck :exec
UPDATE client_connections
SET last_ack_sequence_id = GREATEST(last_ack_sequence_id, $2),
    last_connected_at = NOW(),
    updated_at = NOW()
WHERE client_id = $1;
