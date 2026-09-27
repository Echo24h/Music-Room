-- name: RecordLoginAttempt :exec
INSERT INTO login_attempts (email, succeeded, failure_reason)
VALUES ($1, $2, $3);

-- name: CountRecentLoginFailures :one
SELECT COUNT(*)
FROM login_attempts f
WHERE f.email = sqlc.arg('email')
  AND f.succeeded = FALSE
  AND f.created_at > sqlc.arg('since')::timestamptz
  AND f.created_at > COALESCE(
      (SELECT MAX(s.created_at)
       FROM login_attempts s
       WHERE s.email = sqlc.arg('email')
         AND s.succeeded = TRUE),
      '-infinity'::timestamptz
  );
