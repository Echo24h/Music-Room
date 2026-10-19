package delegation

import (
	"context"
	"errors"

	sqlc "example.com/music-app/db/sqlc"
	"example.com/music-app/internal/authz"
	"example.com/music-app/internal/authz/outbox"
	"github.com/jackc/pgx/v5"
	"github.com/jackc/pgx/v5/pgtype"
)

// Repository holds the delegation mutations that owe permission tuples.
//
// This is the slice where the graph and the database disagree most easily, for
// one reason: the device_control_licenses row is the audit record and the tuple
// is the permission, and they do not expire the same way.
//
//   - expires_at IS a condition parameter, so an expiring licence stops granting
//     on its own and its tuple can stay.
//   - revoked_at is NOT. Revocation deletes the tuple. A revoked row whose tuple
//     survives is a live permission that nothing will ever re-evaluate.
//
// Every method below exists to keep that straight.
type Repository struct {
	db     outbox.DB
	outbox *outbox.Outbox
}

func NewRepository(db outbox.DB, ob *outbox.Outbox) *Repository {
	return &Repository{db: db, outbox: ob}
}

// RegisterDevice upserts the device, gives it its owner tuple, and binds the
// calling session to it.
//
// The app calls this on every launch with a stable device_identifier, so it
// runs constantly and almost always writes a tuple that already exists. That is
// free (Apply treats a duplicate as success) and it is the system's only
// self-repair path for a device whose tuple was lost.
//
// The session binding is what makes the device known to every later request:
// GetSessionByHash already reads user_sessions.device_id on each call, so the
// activity log (V.6) and playback commands get the device without a header or
// a lookup of their own. Same transaction as the upsert, so a session never
// points at a device row that was rolled back.
func (r *Repository) RegisterDevice(ctx context.Context, params sqlc.UpsertDeviceParams, sessionID int64) (sqlc.Device, error) {
	return outbox.InTx(ctx, r.outbox, r.db,
		func(ctx context.Context, tx pgx.Tx) (sqlc.Device, []authz.Change, error) {
			queries := sqlc.New(tx)

			ownerPublicID, err := queries.GetUserPublicID(ctx, params.UserID)
			if err != nil {
				return sqlc.Device{}, nil, err
			}
			device, err := queries.UpsertDevice(ctx, params)
			if err != nil {
				return sqlc.Device{}, nil, err
			}
			if sessionID > 0 {
				err = queries.AttachSessionDevice(ctx, sqlc.AttachSessionDeviceParams{
					DeviceID: pgtype.Int8{Int64: device.ID, Valid: true}, SessionID: sessionID, UserID: params.UserID,
				})
				if err != nil {
					return sqlc.Device{}, nil, err
				}
			}

			change := authz.NewDevice(device.PublicID.String(), ownerPublicID.String())
			return device, []authz.Change{change}, nil
		})
}

// Grant inserts the licence and writes one conditioned tuple per permitted
// action.
//
// The grant is built from the RETURNED row, never from the request. The five
// boolean columns have non-uniform defaults (play_pause and skip default TRUE,
// the rest FALSE) and GrantDeviceControl does not set them, so the request simply
// does not know what was granted -- only the row does.
//
// The event scope is resolved to the event's PUBLIC id, because the condition
// compares grant_event_id against the request_event_id a client will supply at
// Check time, and a client only ever names an event by its public id.
func (r *Repository) Grant(ctx context.Context, params sqlc.GrantDeviceControlParams) (sqlc.DeviceControlLicense, error) {
	return outbox.InTx(ctx, r.outbox, r.db,
		func(ctx context.Context, tx pgx.Tx) (sqlc.DeviceControlLicense, []authz.Change, error) {
			queries := sqlc.New(tx)

			license, err := queries.GrantDeviceControl(ctx, params)
			if err != nil {
				return sqlc.DeviceControlLicense{}, nil, err
			}
			change, err := grantChange(ctx, queries, license)
			if err != nil {
				return sqlc.DeviceControlLicense{}, nil, err
			}
			return license, []authz.Change{change}, nil
		})
}

// grantChange is [license]'s tuples, built from the row as Grant explains.
func grantChange(ctx context.Context, queries *sqlc.Queries, license sqlc.DeviceControlLicense) (authz.Change, error) {
	device, err := queries.GetDeviceByID(ctx, license.DeviceID)
	if err != nil {
		return authz.Change{}, err
	}
	granteePublicID, err := queries.GetUserPublicID(ctx, license.GranteeUserID)
	if err != nil {
		return authz.Change{}, err
	}
	grant := authz.ControlGrant{
		PlayPause:  license.CanPlayPause,
		Skip:       license.CanSkip,
		Seek:       license.CanSeek,
		ChangeSong: license.CanChangeSong,
		SetVolume:  license.CanSetVolume,
	}
	if license.ExpiresAt.Valid {
		grant.ExpiresAt = license.ExpiresAt.Time
	}
	if license.EventID.Valid {
		event, err := queries.GetEventByID(ctx, license.EventID.Int64)
		if err != nil {
			return authz.Change{}, err
		}
		grant.EventPublicID = event.PublicID.String()
	}
	return authz.GrantDeviceControl(device.PublicID.String(), granteePublicID.String(), grant), nil
}

// Revoke stamps revoked_at and deletes all five grant tuples.
//
// All five, not the ones the licence granted. The row is already revoked by the
// time the tuples are named, so reading which actions it permitted would be
// reading a row that no longer means anything -- and naming a tuple that was
// never written costs nothing.
func (r *Repository) Revoke(ctx context.Context, params sqlc.RevokeDeviceControlParams) (sqlc.DeviceControlLicense, error) {
	return outbox.InTx(ctx, r.outbox, r.db,
		func(ctx context.Context, tx pgx.Tx) (sqlc.DeviceControlLicense, []authz.Change, error) {
			queries := sqlc.New(tx)

			license, err := queries.RevokeDeviceControl(ctx, params)
			if err != nil {
				return sqlc.DeviceControlLicense{}, nil, err
			}
			change, err := revokeChange(ctx, queries, license)
			if err != nil {
				return sqlc.DeviceControlLicense{}, nil, err
			}
			return license, []authz.Change{change}, nil
		})
}

// revokeChange deletes [license]'s tuples: all five, as Revoke explains.
func revokeChange(ctx context.Context, queries *sqlc.Queries, license sqlc.DeviceControlLicense) (authz.Change, error) {
	device, err := queries.GetDeviceByID(ctx, license.DeviceID)
	if err != nil {
		return authz.Change{}, err
	}
	granteePublicID, err := queries.GetUserPublicID(ctx, license.GranteeUserID)
	if err != nil {
		return authz.Change{}, err
	}
	return authz.RevokeDeviceControl(
		device.PublicID.String(), granteePublicID.String(), authz.OriginRevokeControl,
	), nil
}

// SetEventSpeaker makes deviceID the event's speaker, and moves the event's
// licences from the speaker it replaces: each one is revoked there and given
// again on deviceID, unless the friend already controls deviceID for this
// event (an event licence, or a standing one). One transaction, so the
// speaker and its licences never disagree.
//
// Revoking deletes all five of the friend's tuples on the old device, a
// standing grant's too, as RevokeDeviceControl does: the row of a standing
// grant stays, and so does ResolveDeviceControlLicense's answer from it.
func (r *Repository) SetEventSpeaker(ctx context.Context, eventID, deviceID, hostID int64) error {
	_, err := outbox.InTx(ctx, r.outbox, r.db,
		func(ctx context.Context, tx pgx.Tx) (struct{}, []authz.Change, error) {
			queries := sqlc.New(tx)

			previous, err := queries.SetEventSpeaker(ctx, sqlc.SetEventSpeakerParams{
				EventID: eventID, DeviceID: pgtype.Int8{Int64: deviceID, Valid: true},
			})
			if err != nil || previous == 0 || previous == deviceID {
				return struct{}{}, nil, err
			}
			licenses, err := queries.ListEventLicensesOnDevice(ctx, sqlc.ListEventLicensesOnDeviceParams{
				DeviceID: previous, EventID: pgtype.Int8{Int64: eventID, Valid: true},
			})
			if err != nil {
				return struct{}{}, nil, err
			}
			var changes []authz.Change
			for _, license := range licenses {
				revoked, err := queries.RevokeDeviceControl(ctx, sqlc.RevokeDeviceControlParams{
					ID: license.ID, DeviceID: previous, RevokerUserID: license.GrantedByID,
				})
				if err != nil {
					return struct{}{}, nil, err
				}
				change, err := revokeChange(ctx, queries, revoked)
				if err != nil {
					return struct{}{}, nil, err
				}
				changes = append(changes, change)

				_, err = queries.ResolveDeviceControlLicense(ctx, sqlc.ResolveDeviceControlLicenseParams{
					DeviceID: deviceID, GranteeUserID: license.GranteeUserID,
					EventID: pgtype.Int8{Int64: eventID, Valid: true},
				})
				if err == nil {
					continue // already in control of the new speaker.
				}
				if !errors.Is(err, pgx.ErrNoRows) {
					return struct{}{}, nil, err
				}
				moved, err := queries.GrantDeviceControl(ctx, sqlc.GrantDeviceControlParams{
					DeviceID: deviceID, GranteeUserID: license.GranteeUserID,
					GrantedByID: hostID, EventID: eventID,
				})
				if err != nil {
					return struct{}{}, nil, err
				}
				change, err = grantChange(ctx, queries, moved)
				if err != nil {
					return struct{}{}, nil, err
				}
				changes = append(changes, change)
			}
			return struct{}{}, changes, nil
		})
	return err
}
