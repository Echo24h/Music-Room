-- Social graph (docs/data-model.md 7).

-- The service must check user_blocks in both directions before calling this.
-- The friend_requests_one_open_per_pair index then rejects a crossed request
-- (A->B while B->A is still pending) with a unique violation, so the handler maps
-- 23505 to "there is already a pending request" instead of racing on a SELECT.
-- name: CreateFriendRequest :one
INSERT INTO friend_requests (requester_id, addressee_id, message)
VALUES ($1, $2, $3)
RETURNING *;

-- Half one of the accept transaction.
--
-- addressee_id and status are in the WHERE clause, not checked in Go: only the
-- addressee may accept, and only a pending request can be accepted. Both
-- conditions therefore live in the statement that performs the write, so no
-- interleaved request can slip between the check and the update. Zero rows back
-- means "not yours, or already answered".
-- name: AcceptFriendRequest :one
UPDATE friend_requests
SET status = 'accepted', responded_at = NOW()
WHERE id = sqlc.arg('id')
  AND addressee_id = sqlc.arg('addressee_id')
  AND status = 'pending'
RETURNING id, requester_id, addressee_id;

-- Half two, same transaction, fed the ids returned above.
--
-- LEAST/GREATEST normalise the pair to satisfy friendships_canonical_order_check,
-- so callers pass the two ids in whatever order they have them. Doing it here
-- rather than in Go means the invariant cannot be violated by a caller that
-- forgets to sort -- there is exactly one row per pair, and the PK enforces it.
-- name: CreateFriendship :one
INSERT INTO friendships (user_a_id, user_b_id, created_from_request_id)
VALUES (
    LEAST(sqlc.arg('user_id')::BIGINT, sqlc.arg('friend_id')::BIGINT),
    GREATEST(sqlc.arg('user_id')::BIGINT, sqlc.arg('friend_id')::BIGINT),
    sqlc.narg('request_id')
)
RETURNING *;

-- name: AreFriends :one
SELECT EXISTS(
    SELECT 1 FROM friendships
    WHERE user_a_id = LEAST(sqlc.arg('user_id')::bigint, sqlc.arg('other_user_id')::bigint)
      AND user_b_id = GREATEST(sqlc.arg('user_id')::bigint, sqlc.arg('other_user_id')::bigint)
);

-- friendships is undirected, so "my friends" has to match either column and then
-- pick the other one -- that is what the CASE in the JOIN condition does. The OR
-- in the WHERE clause is served by two indexes (the PK for user_a_id, and
-- friendships_user_b_id_idx for the other side), which Postgres combines.
--
-- The avatar is reached through user_profiles to images with LEFT JOINs, so a
-- friend with no profile row or no avatar still appears, with a NULL storage key.
-- name: ListFriends :many
SELECT u.id,
       u.public_id,
       u.display_name,
       img.storage_key AS avatar_storage_key,
       f.created_at    AS friends_since
FROM friendships f
JOIN users u
  ON u.id = CASE WHEN f.user_a_id = sqlc.arg('user_id') THEN f.user_b_id
                                                        ELSE f.user_a_id END
LEFT JOIN user_profiles p ON p.user_id = u.id
LEFT JOIN images img      ON img.id = p.avatar_image_id
WHERE (f.user_a_id = sqlc.arg('user_id') OR f.user_b_id = sqlc.arg('user_id'))
  AND u.status = 'active'
ORDER BY u.display_name;
