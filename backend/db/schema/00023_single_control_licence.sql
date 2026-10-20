-- One licence, one permission: a delegate drives the whole player of the event
-- (play / pause, next, seek). The per-action columns were never offered by the
-- API nor read by the check (event/access.go canControlPlayback), so they go.
--
-- The graph follows (authz/model.fga): the five device#*_grant relations become
-- one, control_grant. The live licences are written again under it through the
-- outbox, like any other change. Their old tuples stay in the store, under
-- relations the model no longer has: nothing can reach them.

-- +goose Up
ALTER TABLE device_control_licenses
    DROP COLUMN can_play_pause,
    DROP COLUMN can_skip,
    DROP COLUMN can_seek,
    DROP COLUMN can_change_song,
    DROP COLUMN can_set_volume;

-- Same tuple as authz.GrantDeviceControl writes.
INSERT INTO openfga_tuple_outbox (payload, object_key, origin)
SELECT jsonb_build_object('writes', jsonb_build_array(jsonb_build_object(
           'user', 'user:' || u.public_id,
           'relation', 'control_grant',
           'object', 'device:' || d.public_id,
           'condition', jsonb_build_object(
               'name', 'license_active',
               'context', jsonb_build_object(
                   'expires_at', COALESCE(
                       to_char(l.expires_at AT TIME ZONE 'UTC', 'YYYY-MM-DD"T"HH24:MI:SS"Z"'),
                       '9999-12-31T23:59:59Z'),
                   'grant_event_id', COALESCE(e.public_id::text, '')))))),
       'device:' || d.public_id,
       'single_control_licence'
FROM device_control_licenses l
JOIN devices d ON d.id = l.device_id
JOIN users u ON u.id = l.grantee_user_id
LEFT JOIN events e ON e.id = l.event_id
WHERE l.revoked_at IS NULL;

-- +goose Down
ALTER TABLE device_control_licenses
    ADD COLUMN can_play_pause  BOOLEAN NOT NULL DEFAULT TRUE,
    ADD COLUMN can_skip        BOOLEAN NOT NULL DEFAULT TRUE,
    ADD COLUMN can_seek        BOOLEAN NOT NULL DEFAULT FALSE,
    ADD COLUMN can_change_song BOOLEAN NOT NULL DEFAULT FALSE,
    ADD COLUMN can_set_volume  BOOLEAN NOT NULL DEFAULT FALSE;
