-- Music Control Delegation (docs/data-model.md 11).

-- The permission check that runs before every playback command a non-owner sends.
--
-- A grant can be standing (event_id IS NULL, "you can drive my speaker") or scoped
-- to one event (event_id set, "...tonight only"). Both may exist at once, so this
-- matches either and ORDER BY event_id NULLS LAST + LIMIT 1 picks the event-scoped
-- one when there is one: the narrower, more deliberate grant wins.
--
-- Passing a NULL event_id is meaningful rather than a special case. Comparing
-- event_id = NULL yields NULL, never true, so the first branch drops out on its
-- own and only standing grants match -- which is exactly right for a command sent
-- outside any event.
--
-- Both liveness conditions are here rather than in Go: revoked_at IS NULL because
-- revocation is a timestamp, not a delete (who could control what, and when, is
-- what you need after an incident), and the expires_at test because an expired row
-- must stop granting anything the moment it lapses, with no sweep job in between.
-- name: ResolveDeviceControlLicense :one
SELECT * FROM device_control_licenses
WHERE device_id = sqlc.arg('device_id')
  AND grantee_user_id = sqlc.arg('grantee_user_id')
  AND (event_id = sqlc.narg('event_id') OR event_id IS NULL)
  AND revoked_at IS NULL
  AND (expires_at IS NULL OR expires_at > NOW())
ORDER BY event_id NULLS LAST
LIMIT 1;

-- name: GrantDeviceControl :one
INSERT INTO device_control_licenses (device_id, grantee_user_id, granted_by_id, event_id)
VALUES (
    sqlc.arg('device_id'),
    sqlc.arg('grantee_user_id'),
    sqlc.arg('granted_by_id'),
    NULLIF(sqlc.arg('event_id')::bigint, 0)
)
RETURNING *;

-- Only the device owner (granted_by_id) can lift their own grant.
-- name: RevokeDeviceControl :one
UPDATE device_control_licenses
SET revoked_at = NOW()
WHERE id = sqlc.arg('id')
  AND device_id = sqlc.arg('device_id')
  AND granted_by_id = sqlc.arg('revoker_user_id')
  AND revoked_at IS NULL
RETURNING *;

-- "who currently has control of this device".
-- name: ListDeviceControlLicensesByDevice :many
SELECT * FROM device_control_licenses
WHERE device_id = sqlc.arg('device_id') AND revoked_at IS NULL
ORDER BY created_at DESC;
