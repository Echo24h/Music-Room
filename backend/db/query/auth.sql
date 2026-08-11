-- Refresh-token rotation (docs/data-model.md 5).
--
-- token_hash is a SHA-256 of the opaque string handed to the client. The plaintext
-- token never reaches the database, so a dump of this table cannot be replayed.

-- Issued at login and again on every refresh. rotated_from_id is NULL for the
-- first token of a chain and set to the predecessor's id on each rotation, which
-- is what makes GetRefreshTokenSuccessor-style theft detection possible later.
-- name: CreateRefreshToken :one
INSERT INTO refresh_tokens (user_id, device_id, token_hash, rotated_from_id,
                            user_agent, ip_address, expires_at)
VALUES ($1, $2, $3, $4, $5, $6, $7)
RETURNING *;

-- Validation on refresh. Deliberately does NOT filter on revoked_at or
-- expires_at: the handler has to distinguish "unknown token" (garbage, 401) from
-- "known but already revoked" (theft, revoke the whole family) from "expired"
-- (normal, ask the user to log in). Filtering here would collapse all three into
-- ErrNoRows.
-- name: GetRefreshTokenByHash :one
SELECT id, user_id, device_id, rotated_from_id, expires_at, revoked_at, created_at
FROM refresh_tokens
WHERE token_hash = $1;
