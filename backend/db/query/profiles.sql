-- Profile with per-field visibility (docs/data-model.md 6).

-- Called in the same transaction as CreateUser. Registration used to insert only
-- the users row, which meant the carefully chosen *_visibility defaults on this
-- table never applied to anybody -- the row they default on was never created,
-- and GetUserProfile returned no rows for every account in the system.
--
-- Every column is left to its default, and the whole row comes back, because the
-- caller derives the new user's FGA visibility tuples from it. Reading the values
-- rather than restating them in Go is the point: the defaults live in exactly one
-- place, and changing one here cannot silently disagree with the graph.
-- name: CreateUserProfile :one
INSERT INTO user_profiles (user_id)
VALUES ($1)
RETURNING *;

-- Returns the whole row INCLUDING the *_visibility columns, because resolving
-- what a given viewer may see is a Go decision, not a SQL one: it needs the
-- viewer's friendship status (a PK lookup on friendships with the pair sorted)
-- and it has to blank fields rather than drop them. One row fetch plus one
-- friendship lookup, per the schema comment.
-- name: GetUserProfile :one
SELECT * FROM user_profiles
WHERE user_id = $1;

-- One partial upsert for the whole profile form.
--
-- sqlc.narg() makes each parameter nullable in Go, and COALESCE(param, column)
-- means "NULL = leave alone". So the handler passes only the fields the client
-- sent and gets one query instead of seven setters or a hand-built UPDATE.
-- INSERT ... ON CONFLICT covers the first edit too: user_profiles has no row
-- until someone writes to it (no default row is created at signup).
--
-- The tradeoff, and it is a real one: this cannot SET a column back to NULL --
-- passing NULL means "unchanged", not "clear it". Clearing a field needs its own
-- query (or an empty string, if the column allows it).
-- name: UpsertUserProfile :one
INSERT INTO user_profiles (
    user_id, first_name, last_name, bio, birth_date, city, country_code, phone_number,
    avatar_image_id,
    first_name_visibility, last_name_visibility, bio_visibility, birth_date_visibility,
    location_visibility, phone_visibility, preferences_visibility
) VALUES (
    sqlc.arg('user_id'), sqlc.narg('first_name'), sqlc.narg('last_name'), sqlc.narg('bio'),
    sqlc.narg('birth_date'), sqlc.narg('city'), sqlc.narg('country_code'), sqlc.narg('phone_number'),
    sqlc.narg('avatar_image_id'),
    COALESCE(sqlc.narg('first_name_visibility')::visibility_scope, 'friends'),
    COALESCE(sqlc.narg('last_name_visibility')::visibility_scope, 'friends'),
    COALESCE(sqlc.narg('bio_visibility')::visibility_scope, 'public'),
    COALESCE(sqlc.narg('birth_date_visibility')::visibility_scope, 'private'),
    COALESCE(sqlc.narg('location_visibility')::visibility_scope, 'friends'),
    COALESCE(sqlc.narg('phone_visibility')::visibility_scope, 'private'),
    COALESCE(sqlc.narg('preferences_visibility')::visibility_scope, 'public')
)
ON CONFLICT (user_id) DO UPDATE
SET first_name             = COALESCE(sqlc.narg('first_name'),             user_profiles.first_name),
    last_name              = COALESCE(sqlc.narg('last_name'),              user_profiles.last_name),
    bio                    = COALESCE(sqlc.narg('bio'),                    user_profiles.bio),
    birth_date             = COALESCE(sqlc.narg('birth_date'),             user_profiles.birth_date),
    city                   = COALESCE(sqlc.narg('city'),                   user_profiles.city),
    country_code           = COALESCE(sqlc.narg('country_code'),           user_profiles.country_code),
    phone_number           = COALESCE(sqlc.narg('phone_number'),           user_profiles.phone_number),
    avatar_image_id        = COALESCE(sqlc.narg('avatar_image_id'),        user_profiles.avatar_image_id),
    first_name_visibility  = COALESCE(sqlc.narg('first_name_visibility')::visibility_scope,  user_profiles.first_name_visibility),
    last_name_visibility   = COALESCE(sqlc.narg('last_name_visibility')::visibility_scope,   user_profiles.last_name_visibility),
    bio_visibility         = COALESCE(sqlc.narg('bio_visibility')::visibility_scope,         user_profiles.bio_visibility),
    birth_date_visibility  = COALESCE(sqlc.narg('birth_date_visibility')::visibility_scope,  user_profiles.birth_date_visibility),
    location_visibility    = COALESCE(sqlc.narg('location_visibility')::visibility_scope,    user_profiles.location_visibility),
    phone_visibility       = COALESCE(sqlc.narg('phone_visibility')::visibility_scope,       user_profiles.phone_visibility),
    preferences_visibility = COALESCE(sqlc.narg('preferences_visibility')::visibility_scope, user_profiles.preferences_visibility)
WHERE user_profiles.user_id = sqlc.arg('user_id')
RETURNING *;

-- UpsertUserProfile cannot SET a column back to NULL (see its comment
-- above) -- DeleteAvatar needs exactly that, so it gets its own query.
-- name: ClearUserAvatar :exec
UPDATE user_profiles
SET avatar_image_id = NULL
WHERE user_id = $1;
