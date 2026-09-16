package authz

import "time"

// Tuple constructors for the device type — control delegation.
//
// This is the only place in the model where a tuple carries a lifetime. A
// device_control_licenses row has five independent boolean columns, an optional
// expiry and an optional event scope, and the model spells each boolean as its
// own relation carrying the license_active condition.
//
// Two things about that condition are easy to get wrong and both fail open:
//
//   - revoked_at is NOT a condition parameter. Revocation DELETES the tuple. A
//     revoked licence whose tuple survives is a live permission, and there is
//     nothing in the graph that would ever re-evaluate it.
//   - Friends-only delegation is a WRITE-time precondition, not part of the
//     model: there is nothing for a Check to re-evaluate. So unfriending and
//     blocking must delete these tuples too, or a revoked friend keeps driving
//     the speaker forever. RevokeAllDeviceGrants exists for that cascade.

var grantRelations = []Relation{
	RelPlayPauseGrant, RelSkipGrant, RelSeekGrant, RelChangeSongGrant, RelVolumeGrant,
}

// neverExpires is the sentinel for a NULL expires_at.
//
// CEL has no null and the condition compares `current_time < expires_at`, so an
// absent expiry has to be spelled as a date that will not arrive. Postgres
// timestamptz tops out well above this, so the value round-trips.
const neverExpires = "9999-12-31T23:59:59Z"

// ControlGrant is one device_control_licenses row, in the terms the graph needs.
//
// ExpiresAt zero means no expiry. EventPublicID empty means a standing grant --
// the condition reads "" as "not scoped to one event", so an empty string here is
// meaningful data and not a missing value.
type ControlGrant struct {
	PlayPause  bool
	Skip       bool
	Seek       bool
	ChangeSong bool
	SetVolume  bool

	ExpiresAt     time.Time
	EventPublicID string
}

func (g ControlGrant) relations() map[Relation]bool {
	return map[Relation]bool{
		RelPlayPauseGrant:  g.PlayPause,
		RelSkipGrant:       g.Skip,
		RelSeekGrant:       g.Seek,
		RelChangeSongGrant: g.ChangeSong,
		RelVolumeGrant:     g.SetVolume,
	}
}

func (g ControlGrant) condition() *Condition {
	expires := neverExpires
	if !g.ExpiresAt.IsZero() {
		expires = g.ExpiresAt.UTC().Format(time.RFC3339)
	}
	return &Condition{
		Name: "license_active",
		Context: map[string]any{
			"expires_at":     expires,
			"grant_event_id": g.EventPublicID,
		},
	}
}

// NewDevice gives a device its owner.
//
// One tuple, and every can_* on the device resolves through it — including
// can_grant_control, so without it the owner cannot delegate their own speaker.
func NewDevice(devicePublicID, ownerPublicID string) Change {
	object := Object(TypeDevice, devicePublicID)
	return Change{
		ObjectKey: object, Origin: OriginDeviceRegister,
		Writes: []Tuple{{User: UserRef(ownerPublicID), Relation: RelDeviceOwner, Object: object}},
	}
}

// GrantDeviceControl transcribes one licence row: a conditioned write for each
// permitted action, a delete for each of the rest.
//
// The deletes are what makes this usable for an UPDATE as well as an insert. A
// licence edited from skip=true to skip=false must remove the tuple; leaving it
// and relying on the condition would not help, because the condition knows
// nothing about which actions were granted.
//
// Every write carries the same condition instance's data, built once — the
// licence's expiry and scope apply to all five actions, since they are columns on
// one row.
func GrantDeviceControl(devicePublicID, granteePublicID string, grant ControlGrant) Change {
	object := Object(TypeDevice, devicePublicID)
	subject := UserRef(granteePublicID)
	condition := grant.condition()
	permitted := grant.relations()

	change := Change{ObjectKey: object, Origin: OriginGrantControl}
	for _, relation := range grantRelations {
		if permitted[relation] {
			change.Writes = append(change.Writes, Tuple{
				User: subject, Relation: relation, Object: object, Condition: condition,
			})
		} else {
			change.Deletes = append(change.Deletes, Tuple{
				User: subject, Relation: relation, Object: object,
			})
		}
	}
	return change
}

// RevokeDeviceControl deletes all five grant tuples for one grantee.
//
// Called when revoked_at is set, and also when a friendship ends. It is not
// optional and it is not deferred to an expiry: the condition has no revocation
// parameter, so the tuple IS the licence.
//
// origin is a parameter because the same deletion is owed by two different
// handlers -- an explicit revoke, and the cascade when blocking someone. The
// outbox's origin column is the only record of which one is responsible for a
// stuck row, so they must not share a label.
//
// That cascade is not optional either. Delegation is friends-only at WRITE time
// and the model has no friendship precondition for a Check to re-evaluate, so
// ending the friendship has to reach into the graph and remove what it
// authorised. Otherwise a blocked ex-friend keeps driving the speaker.
func RevokeDeviceControl(devicePublicID, granteePublicID, origin string) Change {
	object := Object(TypeDevice, devicePublicID)
	return Change{
		ObjectKey: object, Origin: origin,
		Deletes: grantDeletes(object, UserRef(granteePublicID)),
	}
}

func grantDeletes(object, subject string) []Tuple {
	deletes := make([]Tuple, 0, len(grantRelations))
	for _, relation := range grantRelations {
		deletes = append(deletes, Tuple{User: subject, Relation: relation, Object: object})
	}
	return deletes
}
