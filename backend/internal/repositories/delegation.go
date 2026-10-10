package repositories

import (
	"context"

	sqlc "example.com/music-app/db/sqlc"
	"example.com/music-app/internal/authz"
	"example.com/music-app/internal/authz/outbox"
	"github.com/jackc/pgx/v5"
)

// DelegationRepository holds the delegation mutations that owe permission tuples.
type DelegationRepository struct {
	db     outbox.DB
	outbox *outbox.Outbox
}

func NewDelegationRepository(db outbox.DB, ob *outbox.Outbox) *DelegationRepository {
	return &DelegationRepository{db: db, outbox: ob}
}

// RegisterDevice upserts the device and gives it its owner tuple.
func (r *DelegationRepository) RegisterDevice(ctx context.Context, params sqlc.UpsertDeviceParams) (sqlc.Device, error) {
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

			change := authz.NewDevice(device.PublicID.String(), ownerPublicID.String())
			return device, []authz.Change{change}, nil
		})
}

// Grant inserts the licence and writes one conditioned tuple per permitted action.
func (r *DelegationRepository) Grant(ctx context.Context, params sqlc.GrantDeviceControlParams) (sqlc.DeviceControlLicense, error) {
	return outbox.InTx(ctx, r.outbox, r.db,
		func(ctx context.Context, tx pgx.Tx) (sqlc.DeviceControlLicense, []authz.Change, error) {
			queries := sqlc.New(tx)

			device, err := queries.GetDeviceByID(ctx, params.DeviceID)
			if err != nil {
				return sqlc.DeviceControlLicense{}, nil, err
			}
			granteePublicID, err := queries.GetUserPublicID(ctx, params.GranteeUserID)
			if err != nil {
				return sqlc.DeviceControlLicense{}, nil, err
			}

			license, err := queries.GrantDeviceControl(ctx, params)
			if err != nil {
				return sqlc.DeviceControlLicense{}, nil, err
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
					return sqlc.DeviceControlLicense{}, nil, err
				}
				grant.EventPublicID = event.PublicID.String()
			}

			change := authz.GrantDeviceControl(
				device.PublicID.String(), granteePublicID.String(), grant,
			)
			return license, []authz.Change{change}, nil
		})
}

// Revoke stamps revoked_at and deletes all five grant tuples.
func (r *DelegationRepository) Revoke(ctx context.Context, params sqlc.RevokeDeviceControlParams) (sqlc.DeviceControlLicense, error) {
	return outbox.InTx(ctx, r.outbox, r.db,
		func(ctx context.Context, tx pgx.Tx) (sqlc.DeviceControlLicense, []authz.Change, error) {
			queries := sqlc.New(tx)

			license, err := queries.RevokeDeviceControl(ctx, params)
			if err != nil {
				return sqlc.DeviceControlLicense{}, nil, err
			}

			device, err := queries.GetDeviceByID(ctx, license.DeviceID)
			if err != nil {
				return sqlc.DeviceControlLicense{}, nil, err
			}
			granteePublicID, err := queries.GetUserPublicID(ctx, license.GranteeUserID)
			if err != nil {
				return sqlc.DeviceControlLicense{}, nil, err
			}

			change := authz.RevokeDeviceControl(
				device.PublicID.String(), granteePublicID.String(), authz.OriginRevokeControl,
			)
			return license, []authz.Change{change}, nil
		})
}
