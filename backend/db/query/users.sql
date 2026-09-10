-- Identity queries (docs/data-model.md 5).
--
-- Column lists are explicit rather than SELECT *, so password_hash only appears
-- where a query actually needs it. With SELECT * it would land in every DTO the
-- handlers build, and the first person to json.Marshal a User would leak it.

-- Signup with a password. password_hash is nullable in the schema (an OAuth-first
-- signup has none), so the same table serves both paths; only the RETURNING list
-- differs -- the caller never needs the hash it just wrote.
-- name: CreateUser :one
INSERT INTO users (display_name, email, password_hash)
VALUES ($1, $2, $3)
RETURNING id, public_id, display_name, email, status,
          email_verified_at, last_login_at, created_at, updated_at;

-- The login lookup. email is CITEXT, so no LOWER() here or at the call site.
-- Returns status as well as the hash: a suspended account must fail the login
-- even when the password is correct, and that decision belongs to the handler.
-- name: GetUserByEmail :one
SELECT id, public_id, display_name, email, password_hash, status,
       email_verified_at, last_login_at, created_at, updated_at
FROM users
WHERE email = $1
  AND status <> 'deleted';

-- name: UserExists :one
SELECT EXISTS(
  SELECT 1
  FROM users
  WHERE id = $1
    AND status <> 'deleted'
);

-- Fetch for UserService reads (profile, friends). No password_hash, no email:
-- this is a public-facing lookup, not the login path.
-- name: GetUserByID :one
SELECT id, public_id, display_name, status
FROM users
WHERE id = $1
  AND status <> 'deleted';
