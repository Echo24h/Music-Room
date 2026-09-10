-- Avatar lookups for profile views (docs/data-model.md 6).
-- No upload path yet: user_profiles.avatar_image_id is only ever set by
-- whatever writes to `images` (image-service, not wired to any RPC yet).

-- name: GetImageByID :one
SELECT id, storage_key
FROM images
WHERE id = $1;
