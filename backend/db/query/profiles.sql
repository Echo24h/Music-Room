-- Profile with per-field visibility (docs/data-model.md 6).

-- Returns the whole row INCLUDING the *_visibility columns, because resolving
-- what a given viewer may see is a Go decision, not a SQL one: it needs the
-- viewer's friendship status (a PK lookup on friendships with the pair sorted)
-- and it has to blank fields rather than drop them. One row fetch plus one
-- friendship lookup, per the schema comment.
-- name: GetUserProfile :one
SELECT * FROM user_profiles
WHERE user_id = $1;

-- One partial update for the whole profile form.
--
-- sqlc.narg() makes each parameter nullable in Go, and COALESCE(param, column)
-- means "NULL = leave alone". So the handler passes only the fields the client
-- sent and gets one query instead of seven setters or a hand-built UPDATE.
--
-- The tradeoff, and it is a real one: this cannot SET a column back to NULL --
-- passing NULL means "unchanged", not "clear it". Clearing a field needs its own
-- query (or an empty string, if the column allows it).
-- name: UpdateUserProfile :one
UPDATE user_profiles
SET first_name   = COALESCE(sqlc.narg('first_name'),   first_name),
    last_name    = COALESCE(sqlc.narg('last_name'),    last_name),
    bio          = COALESCE(sqlc.narg('bio'),          bio),
    birth_date   = COALESCE(sqlc.narg('birth_date'),   birth_date),
    city         = COALESCE(sqlc.narg('city'),         city),
    country_code = COALESCE(sqlc.narg('country_code'), country_code),
    phone_number = COALESCE(sqlc.narg('phone_number'), phone_number)
WHERE user_id = sqlc.arg('user_id')
RETURNING *;
