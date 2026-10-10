-- +goose Up

-- 1. Playlist songs: Fractional indexing, tombstone OR-set, and causality metadata
ALTER TABLE playlist_songs 
    ADD COLUMN IF NOT EXISTS fractional_key TEXT NOT NULL DEFAULT '',
    ADD COLUMN IF NOT EXISTS client_id VARCHAR(128) NOT NULL DEFAULT '',
    ADD COLUMN IF NOT EXISTS lamport_clock BIGINT NOT NULL DEFAULT 0,
    ADD COLUMN IF NOT EXISTS is_deleted BOOLEAN NOT NULL DEFAULT FALSE,
    ADD COLUMN IF NOT EXISTS deleted_at TIMESTAMPTZ;

CREATE INDEX IF NOT EXISTS playlist_songs_fractional_idx 
    ON playlist_songs (playlist_id, fractional_key ASC) 
    WHERE is_deleted = FALSE;

-- 2. Playlists: LWW metadata register fencing
ALTER TABLE playlists
    ADD COLUMN IF NOT EXISTS client_id VARCHAR(128) NOT NULL DEFAULT '',
    ADD COLUMN IF NOT EXISTS lamport_clock BIGINT NOT NULL DEFAULT 0;

-- 3. Event queue entries & event session: Max-wins and LWW tracking
ALTER TABLE event_queue_entries
    ADD COLUMN IF NOT EXISTS client_id VARCHAR(128) NOT NULL DEFAULT '',
    ADD COLUMN IF NOT EXISTS lamport_clock BIGINT NOT NULL DEFAULT 0,
    ADD COLUMN IF NOT EXISTS is_deleted BOOLEAN NOT NULL DEFAULT FALSE,
    ADD COLUMN IF NOT EXISTS deleted_at TIMESTAMPTZ;

ALTER TABLE events
    ADD COLUMN IF NOT EXISTS client_id VARCHAR(128) NOT NULL DEFAULT '',
    ADD COLUMN IF NOT EXISTS lamport_clock BIGINT NOT NULL DEFAULT 0;

-- 4. User profiles: LWW register fencing
ALTER TABLE user_profiles
    ADD COLUMN IF NOT EXISTS client_id VARCHAR(128) NOT NULL DEFAULT '',
    ADD COLUMN IF NOT EXISTS lamport_clock BIGINT NOT NULL DEFAULT 0;

-- 5. Outbox deduplication and command matching in event_log (Unified Event Store)
ALTER TABLE event_log
    ADD COLUMN IF NOT EXISTS command_id VARCHAR(64) NOT NULL DEFAULT '',
    ADD COLUMN IF NOT EXISTS lamport_clock BIGINT NOT NULL DEFAULT 0;

CREATE INDEX IF NOT EXISTS event_log_command_id_idx ON event_log (command_id) WHERE command_id <> '';

-- +goose Down
DROP INDEX IF EXISTS event_log_command_id_idx;
ALTER TABLE event_log DROP COLUMN IF EXISTS lamport_clock, DROP COLUMN IF EXISTS command_id;
ALTER TABLE user_profiles DROP COLUMN IF EXISTS lamport_clock, DROP COLUMN IF EXISTS client_id;
ALTER TABLE events DROP COLUMN IF EXISTS lamport_clock, DROP COLUMN IF EXISTS client_id;
ALTER TABLE event_queue_entries DROP COLUMN IF EXISTS deleted_at, DROP COLUMN IF EXISTS is_deleted, DROP COLUMN IF EXISTS lamport_clock, DROP COLUMN IF EXISTS client_id;
ALTER TABLE playlists DROP COLUMN IF EXISTS lamport_clock, DROP COLUMN IF EXISTS client_id;
DROP INDEX IF EXISTS playlist_songs_fractional_idx;
ALTER TABLE playlist_songs DROP COLUMN IF EXISTS deleted_at, DROP COLUMN IF EXISTS is_deleted, DROP COLUMN IF EXISTS lamport_clock, DROP COLUMN IF EXISTS client_id, DROP COLUMN IF EXISTS fractional_key;
