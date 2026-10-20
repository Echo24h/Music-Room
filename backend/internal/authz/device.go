package authz

import "time"

// Tuple constructors for the device type — control delegation.
//
// This is the only place in the model where a tuple carries a lifetime. A
// device_control_licenses row is one licence -- the whole player of one event:
// play / pause, next, seek -- with an optional expiry and its event scope, and
// the model spells it as one control_grant tuple carrying the license_active
// condition.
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
	ExpiresAt     time.Time
	EventPublicID string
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

// GrantDeviceControl transcribes one licence row: one conditioned write, the
// licence's expiry and event scope in its condition.
func GrantDeviceControl(devicePublicID, granteePublicID string, grant ControlGrant) Change {
	object := Object(TypeDevice, devicePublicID)
	return Change{
		ObjectKey: object, Origin: OriginGrantControl,
		Writes: []Tuple{{
			User: UserRef(granteePublicID), Relation: RelControlGrant, Object: object,
			Condition: grant.condition(),
		}},
	}
}

// RevokeDeviceControl deletes the grant tuple of one grantee.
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
		Deletes: []Tuple{{User: UserRef(granteePublicID), Relation: RelControlGrant, Object: object}},
	}
}
