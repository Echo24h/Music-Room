package authz

// Tuple constructors for the social half of the user type: friendships, blocks,
// and profile visibility changes.
//
// Both friendship and blocking are SYMMETRIC in the graph and asymmetric in
// Postgres, so each row here produces two tuples. That makes this file the one
// place where "tuples transcribe rows" bends, and the bend is deliberate:
//
//   - friendships is stored once per pair (an ordered pair, low id first), while
//     `friend` is a directed relation. Both directions are needed, or A sees B's
//     friends-only fields and B does not see A's.
//   - user_blocks is directional by design, but a one-way block is a mute, not a
//     harassment control. The model's comment on `blocked` says so. Enforcement
//     is symmetric, so one row becomes two tuples.
//
// Both also share a problem: the change concerns TWO objects, and ObjectKey only
// holds one. Ordering is per-object, so the key has to be stable across every
// change to the same pair — otherwise two changes to one friendship can be
// ordered against different keys and applied out of order. pairKey picks the
// lexicographically smaller of the two, which is stable regardless of who
// initiated.

// pairKey is the deterministic ObjectKey for a change concerning two users.
func pairKey(aPublicID, bPublicID string) string {
	first, second := UserRef(aPublicID), UserRef(bPublicID)
	if second < first {
		first, second = second, first
	}
	return first
}

// mirrored returns the tuple in both directions.
func mirrored(relation Relation, aPublicID, bPublicID string) []Tuple {
	a, b := UserRef(aPublicID), UserRef(bPublicID)
	return []Tuple{
		{User: b, Relation: relation, Object: a},
		{User: a, Relation: relation, Object: b},
	}
}

// Friendship is the pair of tuples a friendships row owes.
//
// Written when a friend request is ACCEPTED, not when it is sent: `friend` gates
// the friends-only visibility scope, and a pending request grants nothing.
func Friendship(aPublicID, bPublicID string) Change {
	return Change{
		ObjectKey: pairKey(aPublicID, bPublicID),
		Origin:    OriginFriendAccept,
		Writes:    mirrored(RelFriend, aPublicID, bPublicID),
	}
}

// Block writes the symmetric block.
//
// `blocked` subtracts from can_view_profile, can_send_friend_request,
// can_receive_invitation and every can_view_<field>, so these two tuples are the
// only thing standing between a blocked user and a full profile.
//
// It also DELETES the friendship, because BlockUser deletes the friendships row
// before inserting the block -- a block never leaves an friendship behind it. The
// two halves are in one Change deliberately: `friend` grants the friends-only
// visibility scope, so a window where the block is written and the friendship is
// not yet removed is a window where a blocked user can still read friends-only
// fields, and `blocked` subtracting from those relations is what saves it. Doing
// both at once removes the need to reason about that at all.
//
// Still not the whole job: the device grants the friendship authorised are on
// other objects and need their own Changes. See RevokeDeviceControl.
func Block(blockerPublicID, blockedPublicID string) Change {
	return Change{
		ObjectKey: pairKey(blockerPublicID, blockedPublicID),
		Origin:    OriginBlock,
		Writes:    mirrored(RelBlocked, blockerPublicID, blockedPublicID),
		Deletes:   mirrored(RelFriend, blockerPublicID, blockedPublicID),
	}
}

// Unblock removes the symmetric block.
//
// It does NOT restore the friendship: blocking deletes the friendships row, so
// there is nothing to transcribe back. The two users must befriend again, which
// is the product behaviour and not an omission here.
func Unblock(blockerPublicID, blockedPublicID string) Change {
	return Change{
		ObjectKey: pairKey(blockerPublicID, blockedPublicID),
		Origin:    OriginUnblock,
		Deletes:   mirrored(RelBlocked, blockerPublicID, blockedPublicID),
	}
}

// Unfriend removes the pair of `friend` tuples a deleted friendships row owed.
//
// Same pair key as Friendship and Block, so an accept, an unfriend and a block of
// one pair are applied in the order they happened. Like Block, it is not the
// whole job: the device grants the friendship authorised are on other objects
// and need their own Changes (see Repository.Unfriend).
func Unfriend(aPublicID, bPublicID string) Change {
	return Change{
		ObjectKey: pairKey(aPublicID, bPublicID),
		Origin:    OriginUnfriend,
		Deletes:   mirrored(RelFriend, aPublicID, bPublicID),
	}
}

// ProfileVisibilityChange makes every field's flags match the profile row.
//
// It rewrites ALL seven fields, not just the ones the request touched. Two
// reasons, and the second is the real one:
//
//   - It costs nothing. The writes are idempotent and the deletes of absent
//     tuples are free.
//   - The caller passes the row it just read back, so this is the one construct
//     that can bring a drifted profile back into line. A partial update can only
//     ever preserve drift, and drift here means a field reading as public because
//     both of its flags survived an earlier half-applied change.
//
// Same map as NewUser takes, from the same visibilityOf() on the row. A field
// absent from the map is private.
func ProfileVisibilityChange(userPublicID string, visibility map[VisibilityField]Scope) Change {
	object := UserRef(userPublicID)

	change := Change{ObjectKey: object, Origin: OriginProfileUpdate}
	for _, field := range AllVisibilityFields {
		writes, deletes := ProfileVisibility(userPublicID, field, visibility[field])
		change.Writes = append(change.Writes, writes...)
		change.Deletes = append(change.Deletes, deletes...)
	}
	return change
}
