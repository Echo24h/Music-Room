-- +goose Up
DROP TABLE IF EXISTS playlist_ops;
DROP TABLE IF EXISTS event_ops;

-- Unified Event Store (Playlists, Events, Rooms, etc.)
CREATE TABLE event_log (
    id             BIGSERIAL        PRIMARY KEY,
    aggregate_type VARCHAR(64)      NOT NULL,
    aggregate_id   VARCHAR(64)      NOT NULL,
    sequence_id    BIGINT           NOT NULL,
    event_type     VARCHAR(128)     NOT NULL,
    payload        JSONB            NOT NULL DEFAULT '{}'::jsonb,
    client_id      VARCHAR(128),
    created_at     TIMESTAMPTZ      NOT NULL DEFAULT NOW(),

    CONSTRAINT event_log_aggregate_seq_key UNIQUE (aggregate_type, aggregate_id, sequence_id)
);

CREATE INDEX event_log_aggregate_idx ON event_log (aggregate_type, aggregate_id, sequence_id);
CREATE INDEX event_log_created_at_idx ON event_log (created_at);

-- +goose Down
DROP TABLE IF EXISTS event_log;
