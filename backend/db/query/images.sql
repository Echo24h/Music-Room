-- Avatar lookups for profile views (docs/data-model.md 6).

-- name: GetImageByID :one
SELECT id, storage_key
FROM images
WHERE id = $1;

-- One row per stored file (original upload, or a derived variant produced
-- by the Rust image-service -- see internal/media/client.go). The CHECK
-- constraint images_variant_source_check requires source_image_id on every
-- non-original row, so UploadAvatar always inserts the original first.
-- name: CreateImage :one
INSERT INTO images (owner_user_id, storage_key, content_type, width, height, byte_size, variant, source_image_id)
VALUES ($1, $2, $3, $4, $5, $6, $7, $8)
RETURNING *;

-- Returns source_image_id so the caller can walk from a variant back to its
-- original and delete both rows (and both files) in one replacement --
-- see internal/user/service.go:UploadAvatar, which does this twice (the old
-- thumb, then the old original it points to).
-- name: DeleteImage :one
DELETE FROM images
WHERE id = $1
RETURNING storage_key, source_image_id;
