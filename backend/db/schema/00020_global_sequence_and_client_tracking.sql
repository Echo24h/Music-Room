-- +goose Up
CREATE SEQUENCE IF NOT EXISTS global_event_sequence START WITH 1 INCREMENT BY 1;

ALTER TABLE event_log ALTER COLUMN sequence_id SET DEFAULT nextval('global_event_sequence');

ALTER TABLE event_log ADD CONSTRAINT event_log_sequence_id_key UNIQUE (sequence_id);
CREATE INDEX IF NOT EXISTS event_log_global_seq_idx ON event_log (sequence_id ASC);

CREATE TABLE IF NOT EXISTS client_connections (
    client_id            VARCHAR(128) PRIMARY KEY,
    user_id              BIGINT       REFERENCES users (id) ON DELETE CASCADE,
    last_connected_at    TIMESTAMPTZ  NOT NULL DEFAULT NOW(),
    last_ack_sequence_id BIGINT       NOT NULL DEFAULT 0,
    client_version       VARCHAR(64)  NOT NULL DEFAULT '',
    schema_version       INT          NOT NULL DEFAULT 1,
    created_at           TIMESTAMPTZ  NOT NULL DEFAULT NOW(),
    updated_at           TIMESTAMPTZ  NOT NULL DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS client_connections_user_id_idx ON client_connections (user_id);
CREATE INDEX IF NOT EXISTS client_connections_last_connected_at_idx ON client_connections (last_connected_at);

-- +goose Down
DROP TABLE IF EXISTS client_connections;
ALTER TABLE event_log DROP CONSTRAINT IF EXISTS event_log_sequence_id_key;
DROP SEQUENCE IF EXISTS global_event_sequence;
