-- Music Playlist Editor (docs/data-model.md 9).
--
-- Every mutation below follows the same three steps, in one transaction:
--
--   1. BumpPlaylistRevision  -- takes the row lock, returns the new revision
--   2. the actual change     -- AddSongToPlaylist, a rename, a member change...
--   3. AppendPlaylistOp      -- journals it at that revision
--
-- Step 1 first is not a style choice. It serialises concurrent writers on the
-- playlists row, which is what makes revisions gapless and totally ordered, which
-- is what lets a reconnecting client call ListPlaylistOpsSince instead of
-- refetching everything.

-- Insert the playlist. The caller adds the owner's playlist_members row with role
-- 'owner' in the same transaction, so no authorization query ever has to
-- special-case playlists.owner_id.
-- name: CreatePlaylist :one
INSERT INTO playlists (owner_id, name, description, cover_image_id,
                       visibility, edit_license)
VALUES ($1, $2, $3, $4, $5, $6)
RETURNING *;

-- The single authorization read: one query answers "does it exist, may this user
-- see it, and may they edit it?".
--
-- The LEFT JOIN is what makes it one query -- viewer_role comes back NULL for a
-- non-member, which is a legitimate answer (they may still read a public
-- playlist), not a missing row. The handler then decides from three values:
-- visibility, edit_license, and viewer_role.
-- name: GetPlaylistForUser :one
SELECT sqlc.embed(p), m.role AS viewer_role
FROM playlists p
LEFT JOIN playlist_members m
       ON m.playlist_id = p.id
      AND m.user_id = sqlc.arg('viewer_id')
WHERE p.id = sqlc.arg('playlist_id')
  AND p.deleted_at IS NULL;

-- Step 1 of every mutation. UPDATE ... RETURNING takes an exclusive row lock and
-- reads the new value in one statement, so two concurrent editors cannot be handed
-- the same revision number: the second blocks here until the first commits.
--
-- updated_at is not set explicitly -- the playlists_set_updated_at trigger does it.
-- name: BumpPlaylistRevision :one
UPDATE playlists
SET revision = revision + 1
WHERE id = $1
  AND deleted_at IS NULL
RETURNING revision;

-- Step 2, for an insertion. position is NUMERIC and the caller passes the midpoint
-- of the two neighbours (or max+1 to append), so adding a song writes exactly one
-- row and never renumbers the rest -- two users inserting in different places do
-- not conflict at all.
--
-- No uniqueness on (playlist_id, song_id): the same song twice is legitimate.
-- name: AddSongToPlaylist :one
INSERT INTO playlist_songs (playlist_id, song_id, position, added_by_id)
VALUES ($1, $2, $3, $4)
RETURNING *;

-- The playlist read. Ordered by position, which is exactly what
-- playlist_songs_playlist_position_idx serves, so no sort node.
--
-- sqlc.embed(s) yields a whole db.Song struct in the row rather than 15 flattened
-- fields, so the handler maps it to a response DTO directly.
-- name: ListPlaylistSongs :many
SELECT ps.id,
       ps.position,
       ps.created_at AS added_at,
       sqlc.embed(s),
       adder.display_name AS added_by_display_name
FROM playlist_songs ps
JOIN songs s        ON s.id = ps.song_id
LEFT JOIN users adder ON adder.id = ps.added_by_id
WHERE ps.playlist_id = $1
ORDER BY ps.position;

-- Step 3. revision is the value BumpPlaylistRevision returned; the
-- playlist_ops_revision_key unique constraint is the backstop that catches any
-- code path which skipped step 1.
--
-- payload is JSONB and untyped on purpose -- an add_song op carries a song id and
-- a position, a rename carries two strings. The op_type enum tells the client how
-- to read it.
-- name: AppendPlaylistOp :one
INSERT INTO playlist_ops (playlist_id, revision, actor_id, op_type, payload)
VALUES ($1, $2, $3, $4, $5)
RETURNING *;

-- Reconnect replay: a client that was at revision N asks for everything after N
-- and applies it in order. Because revisions are gapless, receiving N+1..N+k
-- proves nothing was missed -- so a client that dropped for 30 seconds catches up
-- with a handful of rows instead of refetching the playlist.
-- name: ListPlaylistOpsSince :many
SELECT * FROM playlist_ops
WHERE playlist_id = sqlc.arg('playlist_id')
  AND revision > sqlc.arg('since_revision')
ORDER BY revision;

-- name: AddPlaylistOwner :exec
INSERT INTO playlist_members (playlist_id, user_id, role)
VALUES ($1, $2, 'owner');

-- Invited users, direct: like event_members, no pending/accept step.
-- name: AddPlaylistMember :exec
INSERT INTO playlist_members (playlist_id, user_id, role)
VALUES (sqlc.arg('playlist_id'), sqlc.arg('user_id'), 'editor')
ON CONFLICT (playlist_id, user_id) DO NOTHING;

-- Appends a song at the end (current max position + 1) in the "proper"
-- concurrency pattern (BumpPlaylistRevision -> this -> AppendPlaylistOp).
-- position stays NUMERIC in storage (gap-based, see MovePlaylistSong). The
-- bigint in RETURNING is not read for ordering: the handler answers with the
-- whole list, whose position is the row's index.
-- name: AppendSongToPlaylist :one
INSERT INTO playlist_songs (playlist_id, song_id, position, added_by_id)
SELECT sqlc.arg('playlist_id'),
       sqlc.arg('song_id'),
       COALESCE((
           SELECT MAX(position) FROM playlist_songs WHERE playlist_id = sqlc.arg('playlist_id')
       ), 0) + 1,
       sqlc.arg('added_by_id')
RETURNING id, playlist_id, song_id, position::bigint AS position, added_by_id, created_at;

-- name: SetPlaylistVisibility :one
UPDATE playlists
SET visibility = $2
WHERE id = $1
  AND deleted_at IS NULL
RETURNING *;


-- name: IncrementPlaylistStats :exec
UPDATE playlists AS p
SET song_count = song_count + 1,
    total_duration_seconds = total_duration_seconds + COALESCE((
        SELECT s.duration_seconds FROM songs AS s WHERE s.id = $2
    ), 0)
WHERE p.id = $1
  AND p.deleted_at IS NULL;

-- name: GetPlaylistSongDuration :one
SELECT s.duration_seconds
FROM playlist_songs ps
JOIN songs s ON s.id = ps.song_id
WHERE ps.id = $1
  AND ps.playlist_id = $2;

-- name: RemovePlaylistSong :exec
DELETE FROM playlist_songs AS ps
WHERE ps.id = $1
  AND ps.playlist_id = $2;

-- name: DecrementPlaylistStats :exec
UPDATE playlists
SET song_count = GREATEST(song_count - 1, 0),
    total_duration_seconds = GREATEST(total_duration_seconds - $2, 0)
WHERE id = $1;

-- name: GetPlaylistByID :one
SELECT * FROM playlists
WHERE id = $1
  AND deleted_at IS NULL;

-- position comes back as the row's 1-based index, not the stored value: after
-- a move the stored value is a midpoint such as 2.75, which a bigint cast
-- would round onto its neighbour. id breaks ties, which MovePlaylistSong never
-- creates, so the order is the same on every read regardless.
-- name: GetPlaylistSongsByPlaylistID :many
SELECT ps.id,
       ps.playlist_id,
       ps.song_id,
       ROW_NUMBER() OVER (ORDER BY ps.position, ps.id)::bigint AS position,
       ps.added_by_id,
       ps.created_at,
       sqlc.embed(s)
FROM playlist_songs ps
JOIN songs s ON s.id = ps.song_id
WHERE ps.playlist_id = $1
ORDER BY ps.position, ps.id;

-- Step 2 of a move: puts song `id` right after song `after_id`, or at the top
-- when after_id is 0. Only the moved row is written.
--
--   between two songs  (anchor + next) * 0.5
--   after the last one anchor + 1
--   at the top         first - 1 (or unchanged when it is the only song)
--
-- `* 0.5`, never `/ 2`: NUMERIC division rounds its result to a fixed scale
-- (20 digits here), so after ~65 moves into the same gap the midpoint rounds
-- onto its neighbour and two positions are equal (measured:
-- TestMovePlaylistSongMidpointsNeverCollide fails at move 69 with `/ 2`). Multiplication is exact -- the scale grows by one digit per
-- halving -- so midpoints never collide and nothing has to rebalance.
--
-- Every lookup is scoped to playlist_id and excludes the moved row. No row is
-- updated (0 affected) when the song or the anchor is not in this playlist,
-- which the handler reports as NotFound: one of them was removed meanwhile.
-- name: MovePlaylistSong :execrows
WITH anchor AS (
    SELECT position
    FROM playlist_songs
    WHERE id = sqlc.arg('after_id')
      AND playlist_id = sqlc.arg('playlist_id')
),
next_after_anchor AS (
    SELECT MIN(ps.position) AS position
    FROM playlist_songs ps, anchor
    WHERE ps.playlist_id = sqlc.arg('playlist_id')
      AND ps.id <> sqlc.arg('id')
      AND ps.position > anchor.position
),
first_song AS (
    SELECT MIN(position) AS position
    FROM playlist_songs
    WHERE playlist_id = sqlc.arg('playlist_id')
      AND id <> sqlc.arg('id')
)
UPDATE playlist_songs AS moved
SET position = CASE
    WHEN sqlc.arg('after_id')::bigint = 0 THEN
        COALESCE((SELECT position FROM first_song) - 1, moved.position)
    ELSE
        COALESCE(((SELECT position FROM anchor) + (SELECT position FROM next_after_anchor)) * 0.5,
                 (SELECT position FROM anchor) + 1)
END
WHERE moved.id = sqlc.arg('id')
  AND moved.playlist_id = sqlc.arg('playlist_id')
  AND (sqlc.arg('after_id')::bigint = 0 OR EXISTS (SELECT 1 FROM anchor));

-- name: PlaylistSongExists :one
SELECT EXISTS(
  SELECT 1
  FROM playlist_songs
  WHERE playlist_id = $1
    AND song_id = $2
);

-- name: SetPlaylistCover :one
UPDATE playlists
SET cover_image_id = sqlc.arg('cover_image_id')
WHERE id = sqlc.arg('playlist_id')
  AND deleted_at IS NULL
RETURNING *;

-- SetPlaylistCover cannot SET the column back to NULL (a bound param means
-- "this value", never "clear it") -- DeletePlaylistCover needs exactly that,
-- same reasoning as UserService's ClearUserAvatar.
-- name: ClearPlaylistCover :exec
UPDATE playlists
SET cover_image_id = NULL
WHERE id = $1
  AND deleted_at IS NULL;
-- Resolution for the authorization interceptor. See GetUserIDByPublicID.
--
-- Filters deleted_at here rather than leaving it to the handler: a soft-deleted
-- playlist must read as gone, and a Check would happily answer `can_view: true`
-- for one -- `deleted_at` is not a tuple and never will be (authz/model.fga,
-- "What is deliberately NOT here"). No row means NotFound before any permission
-- question is asked, which is also the right answer for a made-up UUID.
-- name: GetPlaylistIDByPublicID :one
SELECT id
FROM playlists
WHERE public_id = $1
  AND deleted_at IS NULL;
