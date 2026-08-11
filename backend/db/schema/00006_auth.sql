-- Credentials, one-shot tokens, refresh-token rotation and login throttling
-- (docs/data-model.md 5).
--
-- Nothing here stores a usable secret. Every *_hash column is a SHA-256 of the
-- value handed to the client, and the OAuth provider tokens are encrypted at
-- rest by the app before they reach the column.

-- +goose Up

-- Linked social identities. Signup by provider, or link a provider afterwards.
CREATE TABLE user_oauth_accounts (
    id                BIGSERIAL      PRIMARY KEY,
    user_id           BIGINT         NOT NULL REFERENCES users (id) ON DELETE CASCADE,
    provider          oauth_provider NOT NULL,
    provider_user_id  TEXT           NOT NULL,
    provider_email    CITEXT,
    access_token_enc  TEXT,
    refresh_token_enc TEXT,
    token_expires_at  TIMESTAMPTZ,
    scopes            JSONB          NOT NULL DEFAULT '[]'::JSONB,
    linked_at         TIMESTAMPTZ    NOT NULL DEFAULT NOW(),

    -- one Music Room account per provider identity
    CONSTRAINT user_oauth_accounts_provider_identity_key UNIQUE (provider, provider_user_id),
    -- one account per provider per user
    CONSTRAINT user_oauth_accounts_user_provider_key UNIQUE (user_id, provider)
);

-- Single-use, expiring tokens emailed to the user.
CREATE TABLE user_tokens (
    id           BIGSERIAL     PRIMARY KEY,
    user_id      BIGINT        NOT NULL REFERENCES users (id) ON DELETE CASCADE,
    purpose      token_purpose NOT NULL,
    token_hash   BYTEA         NOT NULL,
    expires_at   TIMESTAMPTZ   NOT NULL,
    consumed_at  TIMESTAMPTZ,
    requested_ip INET,
    created_at   TIMESTAMPTZ   NOT NULL DEFAULT NOW(),

    CONSTRAINT user_tokens_token_hash_key UNIQUE (token_hash)
);

-- Lookup path for "invalidate any previous unused token of this purpose", which
-- the service does before issuing a new one. Not a unique index: the correct
-- predicate would be "unconsumed AND not yet expired", and NOW() is not
-- immutable so it cannot appear in an index predicate. Enforced in the service.
CREATE INDEX user_tokens_user_purpose_idx
    ON user_tokens (user_id, purpose)
    WHERE consumed_at IS NULL;

-- Refresh-token rotation with reuse detection. Presenting an already-rotated
-- token means theft, and the whole chain for that user is revoked.
CREATE TABLE refresh_tokens (
    id              BIGSERIAL   PRIMARY KEY,
    user_id         BIGINT      NOT NULL REFERENCES users (id) ON DELETE CASCADE,
    device_id       BIGINT      REFERENCES devices (id) ON DELETE SET NULL,
    token_hash      BYTEA       NOT NULL,
    rotated_from_id BIGINT      REFERENCES refresh_tokens (id) ON DELETE SET NULL,
    user_agent      TEXT,
    ip_address      INET,
    expires_at      TIMESTAMPTZ NOT NULL,
    revoked_at      TIMESTAMPTZ,
    created_at      TIMESTAMPTZ NOT NULL DEFAULT NOW(),

    CONSTRAINT refresh_tokens_token_hash_key UNIQUE (token_hash)
);

-- "Revoke the whole family" walks the chain by user; "was this token already
-- rotated?" looks up the successor by rotated_from_id.
CREATE INDEX refresh_tokens_user_id_idx ON refresh_tokens (user_id) WHERE revoked_at IS NULL;
CREATE INDEX refresh_tokens_rotated_from_id_idx ON refresh_tokens (rotated_from_id);

-- Durable audit trail for brute-force throttling. Not an FK on email: failed
-- attempts against unknown addresses are exactly what we need to record. The
-- live rate counter belongs in Redis; this is the history.
CREATE TABLE login_attempts (
    id             BIGSERIAL   PRIMARY KEY,
    email          CITEXT      NOT NULL,
    ip_address     INET,
    succeeded      BOOLEAN     NOT NULL,
    failure_reason TEXT,
    created_at     TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX login_attempts_email_created_at_idx ON login_attempts (email, created_at DESC);
CREATE INDEX login_attempts_ip_created_at_idx ON login_attempts (ip_address, created_at DESC);

-- +goose Down
DROP TABLE IF EXISTS login_attempts;
DROP TABLE IF EXISTS refresh_tokens;
DROP TABLE IF EXISTS user_tokens;
DROP TABLE IF EXISTS user_oauth_accounts;
