package repositories

import (
	"context"
	"encoding/json"
	"fmt"

	sqlc "example.com/music-app/db/sqlc"
	"example.com/music-app/internal/authz"
	"example.com/music-app/internal/authz/outbox"
	"example.com/music-app/internal/infra/media"
	"github.com/jackc/pgx/v5"
	"github.com/jackc/pgx/v5/pgtype"
)

// PlaylistRepository holds the playlist mutations that owe permission tuples.
type PlaylistRepository struct {
	db     outbox.DB
	outbox *outbox.Outbox
}

func NewPlaylistRepository(db outbox.DB, ob *outbox.Outbox) *PlaylistRepository {
	return &PlaylistRepository{db: db, outbox: ob}
}

// PlaylistCreateParams is the playlist to insert.
type PlaylistCreateParams struct {
	PublicID    string
	OwnerID     int64
	Name        string
	Description pgtype.Text
	Visibility  sqlc.ResourceVisibility
	EditLicense sqlc.EditLicense
}

// Create inserts the playlist, its owner's membership row, and the tuples both imply.
func (r *PlaylistRepository) Create(ctx context.Context, params PlaylistCreateParams) (sqlc.Playlist, error) {
	return outbox.InTx(ctx, r.outbox, r.db,
		func(ctx context.Context, tx pgx.Tx) (sqlc.Playlist, []authz.Change, error) {
			queries := sqlc.New(tx)
			ownerPublicID, err := queries.GetUserPublicID(ctx, params.OwnerID)
			if err != nil {
				return sqlc.Playlist{}, nil, err
			}

			created, err := queries.CreatePlaylist(ctx, sqlc.CreatePlaylistParams{
				PublicID:    pgtype.Text{String: params.PublicID, Valid: params.PublicID != ""},
				OwnerID:     params.OwnerID,
				Name:        params.Name,
				Description: params.Description,
				Visibility:  params.Visibility,
				EditLicense: params.EditLicense,
			})
			if err != nil {
				return sqlc.Playlist{}, nil, err
			}

			if err := queries.AddPlaylistOwner(ctx, sqlc.AddPlaylistOwnerParams{
				PlaylistID: created.ID,
				UserID:     params.OwnerID,
			}); err != nil {
				return sqlc.Playlist{}, nil, err
			}

			change := authz.NewPlaylist(
				created.PublicID.String(),
				ownerPublicID.String(),
				authz.Visibility(created.Visibility),
				authz.EditLicense(created.EditLicense),
			)
			return created, []authz.Change{change}, nil
		})
}

// SetVisibility flips the playlist between public and private.
func (r *PlaylistRepository) SetVisibility(ctx context.Context, playlistID int64, visibility sqlc.ResourceVisibility) (sqlc.Playlist, error) {
	return outbox.InTx(ctx, r.outbox, r.db,
		func(ctx context.Context, tx pgx.Tx) (sqlc.Playlist, []authz.Change, error) {
			queries := sqlc.New(tx)
			updated, err := queries.SetPlaylistVisibility(ctx, sqlc.SetPlaylistVisibilityParams{
				ID:         playlistID,
				Visibility: visibility,
			})
			if err != nil {
				return sqlc.Playlist{}, nil, err
			}

			if err := appendPlaylistOp(ctx, queries, playlistID, updated.PublicID.String(), updated.Revision, 0,
				"visibility_change", map[string]any{"visibility": string(updated.Visibility)}); err != nil {
				return sqlc.Playlist{}, nil, err
			}

			change := authz.PlaylistVisibility(
				updated.PublicID.String(),
				authz.Visibility(updated.Visibility),
			)
			return updated, []authz.Change{change}, nil
		})
}

// SetEditLicense flips the playlist between everyone and invited_only.
func (r *PlaylistRepository) SetEditLicense(ctx context.Context, playlistID int64, license sqlc.EditLicense) (sqlc.Playlist, error) {
	return outbox.InTx(ctx, r.outbox, r.db,
		func(ctx context.Context, tx pgx.Tx) (sqlc.Playlist, []authz.Change, error) {
			queries := sqlc.New(tx)
			updated, err := queries.SetPlaylistEditLicense(ctx, sqlc.SetPlaylistEditLicenseParams{
				ID:          playlistID,
				EditLicense: license,
			})
			if err != nil {
				return sqlc.Playlist{}, nil, err
			}

			if err := appendPlaylistOp(ctx, queries, playlistID, updated.PublicID.String(), updated.Revision, 0,
				"license_change", map[string]any{"edit_license": string(updated.EditLicense)}); err != nil {
				return sqlc.Playlist{}, nil, err
			}

			change := authz.PlaylistEditLicense(
				updated.PublicID.String(),
				authz.EditLicense(updated.EditLicense),
			)
			return updated, []authz.Change{change}, nil
		})
}

func appendPlaylistOp(ctx context.Context, queries *sqlc.Queries, playlistID int64, playlistPublicID string, revision, actorID int64, opType string, payload map[string]any) error {
	payloadCopy := make(map[string]any, len(payload)+2)
	for k, v := range payload {
		payloadCopy[k] = v
	}
	if actorID > 0 {
		payloadCopy["_actor_id"] = actorID
	}
	encoded, err := json.Marshal(payloadCopy)
	if err != nil {
		return err
	}
	var clientID pgtype.Text
	if actorID > 0 {
		clientID = pgtype.Text{String: fmt.Sprintf("%d", actorID), Valid: true}
	}
	_, err = queries.AppendEventLog(ctx, sqlc.AppendEventLogParams{
		AggregateType: "Playlist",
		AggregateID:   playlistPublicID,
		SequenceID:    revision,
		EventType:     "playlist." + opType,
		Payload:       encoded,
		ClientID:      clientID,
	})
	return err
}

// AddMember adds an invited user to the playlist as an editor.
func (r *PlaylistRepository) AddMember(ctx context.Context, playlistID, userID int64) error {
	_, err := outbox.InTx(ctx, r.outbox, r.db,
		func(ctx context.Context, tx pgx.Tx) (struct{}, []authz.Change, error) {
			queries := sqlc.New(tx)
			playlist, err := queries.GetPlaylistByID(ctx, playlistID)
			if err != nil {
				return struct{}{}, nil, err
			}
			memberPublicID, err := queries.GetUserPublicID(ctx, userID)
			if err != nil {
				return struct{}{}, nil, err
			}

			if err := queries.AddPlaylistMember(ctx, sqlc.AddPlaylistMemberParams{
				PlaylistID: playlistID,
				UserID:     userID,
			}); err != nil {
				return struct{}{}, nil, err
			}

			change := authz.PlaylistMember(
				playlist.PublicID.String(),
				memberPublicID.String(),
				authz.RoleEditor,
			)
			return struct{}{}, []authz.Change{change}, nil
		})
	return err
}

// SetMemberRole changes an existing member's role.
func (r *PlaylistRepository) SetMemberRole(ctx context.Context, playlistID, userID int64, role sqlc.MemberRole) (sqlc.SetPlaylistMemberRoleRow, error) {
	return outbox.InTx(ctx, r.outbox, r.db,
		func(ctx context.Context, tx pgx.Tx) (sqlc.SetPlaylistMemberRoleRow, []authz.Change, error) {
			queries := sqlc.New(tx)
			playlist, err := queries.GetPlaylistByID(ctx, playlistID)
			if err != nil {
				return sqlc.SetPlaylistMemberRoleRow{}, nil, err
			}
			memberPublicID, err := queries.GetUserPublicID(ctx, userID)
			if err != nil {
				return sqlc.SetPlaylistMemberRoleRow{}, nil, err
			}

			updated, err := queries.SetPlaylistMemberRole(ctx, sqlc.SetPlaylistMemberRoleParams{
				PlaylistID: playlistID,
				UserID:     userID,
				Role:       role,
			})
			if err != nil {
				return sqlc.SetPlaylistMemberRoleRow{}, nil, err
			}

			revision, err := queries.BumpPlaylistRevision(ctx, playlistID)
			if err != nil {
				return sqlc.SetPlaylistMemberRoleRow{}, nil, err
			}

			if err := appendPlaylistOp(ctx, queries, playlistID, playlist.PublicID.String(), revision.Revision, 0,
				"member_change",
				map[string]any{"member_user_id": userID, "role": string(role)}); err != nil {
				return sqlc.SetPlaylistMemberRoleRow{}, nil, err
			}

			change := authz.PlaylistMember(
				playlist.PublicID.String(),
				memberPublicID.String(),
				authz.MemberRole(role),
			)
			return updated, []authz.Change{change}, nil
		})
}

// TransferOwnership hands the playlist to an existing member and demotes current owner to admin.
func (r *PlaylistRepository) TransferOwnership(ctx context.Context, playlistID, currentOwnerID, newOwnerID int64) (sqlc.Playlist, error) {
	return outbox.InTx(ctx, r.outbox, r.db,
		func(ctx context.Context, tx pgx.Tx) (sqlc.Playlist, []authz.Change, error) {
			queries := sqlc.New(tx)

			rows, err := queries.PromotePlaylistMemberToOwner(ctx, sqlc.PromotePlaylistMemberToOwnerParams{
				PlaylistID: playlistID, UserID: newOwnerID,
			})
			if err != nil {
				return sqlc.Playlist{}, nil, err
			}
			if rows == 0 {
				return sqlc.Playlist{}, nil, pgx.ErrNoRows
			}

			if err := queries.DemotePlaylistOwnerToAdmin(ctx, sqlc.DemotePlaylistOwnerToAdminParams{
				PlaylistID: playlistID, UserID: currentOwnerID,
			}); err != nil {
				return sqlc.Playlist{}, nil, err
			}

			updated, err := queries.TransferPlaylistOwnership(ctx, sqlc.TransferPlaylistOwnershipParams{
				PlaylistID: playlistID, NewOwnerID: newOwnerID, CurrentOwnerID: currentOwnerID,
			})
			if err != nil {
				return sqlc.Playlist{}, nil, err
			}

			newOwnerPublicID, err := queries.GetUserPublicID(ctx, newOwnerID)
			if err != nil {
				return sqlc.Playlist{}, nil, err
			}
			currentOwnerPublicID, err := queries.GetUserPublicID(ctx, currentOwnerID)
			if err != nil {
				return sqlc.Playlist{}, nil, err
			}

			if err := appendPlaylistOp(ctx, queries, playlistID, updated.PublicID.String(), updated.Revision, currentOwnerID,
				"ownership_transfer",
				map[string]any{"new_owner_user_id": newOwnerID, "previous_owner_user_id": currentOwnerID}); err != nil {
				return sqlc.Playlist{}, nil, err
			}

			changes := []authz.Change{
				authz.PlaylistMember(updated.PublicID.String(), newOwnerPublicID.String(), authz.RoleOwner),
				authz.PlaylistMember(updated.PublicID.String(), currentOwnerPublicID.String(), authz.RoleAdmin),
			}
			return updated, changes, nil
		})
}

// PlaylistCoverUpload contains upload info for setting a playlist cover.
type PlaylistCoverUpload struct {
	PlaylistID           int64
	OwnerID              int64
	ContentType          string
	OriginalKey          string
	OriginalSize         int
	ThumbKey             string
	ThumbSize            int
	ThumbPixels          int
	PreviousCoverImageID pgtype.Int8
}

// SetCover writes the image rows, updates playlist cover, and removes previous cover.
func (r *PlaylistRepository) SetCover(ctx context.Context, upload PlaylistCoverUpload) (sqlc.Playlist, []string, error) {
	type result struct {
		playlist   sqlc.Playlist
		staleFiles []string
	}

	out, err := outbox.InTx(ctx, r.outbox, r.db,
		func(ctx context.Context, tx pgx.Tx) (result, []authz.Change, error) {
			queries := sqlc.New(tx)
			ownerPublicID, err := queries.GetUserPublicID(ctx, upload.OwnerID)
			if err != nil {
				return result{}, nil, err
			}
			playlist, err := queries.GetPlaylistByID(ctx, upload.PlaylistID)
			if err != nil {
				return result{}, nil, err
			}
			attachment := authz.PlaylistCoverAttachment(playlist.PublicID.String())

			original, err := queries.CreateImage(ctx, sqlc.CreateImageParams{
				OwnerUserID: upload.OwnerID,
				StorageKey:  upload.OriginalKey,
				ContentType: upload.ContentType,
				ByteSize:    pgtype.Int4{Int32: int32(upload.OriginalSize), Valid: true},
				Variant:     "original",
			})
			if err != nil {
				return result{}, nil, err
			}
			thumb, err := queries.CreateImage(ctx, sqlc.CreateImageParams{
				OwnerUserID:   upload.OwnerID,
				StorageKey:    upload.ThumbKey,
				ContentType:   "image/png",
				Width:         pgtype.Int4{Int32: int32(upload.ThumbPixels), Valid: true},
				Height:        pgtype.Int4{Int32: int32(upload.ThumbPixels), Valid: true},
				ByteSize:      pgtype.Int4{Int32: int32(upload.ThumbSize), Valid: true},
				Variant:       "thumb",
				SourceImageID: pgtype.Int8{Int64: original.ID, Valid: true},
			})
			if err != nil {
				return result{}, nil, err
			}

			updated, err := queries.SetPlaylistCover(ctx, sqlc.SetPlaylistCoverParams{
				PlaylistID:   upload.PlaylistID,
				CoverImageID: pgtype.Int8{Int64: thumb.ID, Valid: true},
			})
			if err != nil {
				return result{}, nil, err
			}

			changes := media.NewImagePair(original, thumb, ownerPublicID.String(), attachment, authz.OriginPlaylistCover)

			staleFiles, staleChanges, err := media.DeleteImagePair(
				ctx, queries, upload.PreviousCoverImageID,
				ownerPublicID.String(), attachment, authz.OriginPlaylistCover,
			)
			if err != nil {
				return result{}, nil, err
			}
			changes = append(changes, staleChanges...)

			return result{playlist: updated, staleFiles: staleFiles}, changes, nil
		})

	return out.playlist, out.staleFiles, err
}

// ClearCover removes the playlist's cover.
func (r *PlaylistRepository) ClearCover(ctx context.Context, playlistID, ownerID int64, coverImageID pgtype.Int8) ([]string, error) {
	return outbox.InTx(ctx, r.outbox, r.db,
		func(ctx context.Context, tx pgx.Tx) ([]string, []authz.Change, error) {
			queries := sqlc.New(tx)
			if !coverImageID.Valid {
				return nil, nil, nil
			}

			ownerPublicID, err := queries.GetUserPublicID(ctx, ownerID)
			if err != nil {
				return nil, nil, err
			}
			playlist, err := queries.GetPlaylistByID(ctx, playlistID)
			if err != nil {
				return nil, nil, err
			}

			if err := queries.ClearPlaylistCover(ctx, playlistID); err != nil {
				return nil, nil, err
			}

			staleFiles, changes, err := media.DeleteImagePair(
				ctx, queries, coverImageID, ownerPublicID.String(),
				authz.PlaylistCoverAttachment(playlist.PublicID.String()),
				authz.OriginPlaylistCoverClear,
			)
			if err != nil {
				return nil, nil, err
			}
			return staleFiles, changes, nil
		})
}
