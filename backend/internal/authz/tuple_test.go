package authz

import (
	"os"
	"path/filepath"
	"regexp"
	"testing"
)

// The model file is the contract; these constants are a hand transcription of it.
// Hand transcriptions drift, and this one drifts silently: a relation name that
// no longer exists in the model still writes without error and simply never
// matches a Check. So the tests below read the real file.
const modelPath = "../../../authz/model.fga"

var (
	defineRe = regexp.MustCompile(`(?m)^\s*define\s+([a-z_][a-z0-9_]*)\s*:`)
	typeRe   = regexp.MustCompile(`(?m)^type\s+([a-z_][a-z0-9_]*)\s*$`)
)

func loadModel(t *testing.T) (types, relations map[string]bool) {
	t.Helper()

	source, err := os.ReadFile(filepath.Clean(modelPath))
	if err != nil {
		t.Fatalf("read %s: %v", modelPath, err)
	}

	types, relations = map[string]bool{}, map[string]bool{}
	for _, match := range typeRe.FindAllStringSubmatch(string(source), -1) {
		types[match[1]] = true
	}
	for _, match := range defineRe.FindAllStringSubmatch(string(source), -1) {
		relations[match[1]] = true
	}

	if len(types) == 0 || len(relations) == 0 {
		t.Fatalf("parsed nothing out of %s (%d types, %d relations) -- the regexes "+
			"have gone stale, which would make every assertion below vacuous",
			modelPath, len(types), len(relations))
	}
	return types, relations
}

func TestObjectTypesExistInModel(t *testing.T) {
	types, _ := loadModel(t)

	for _, objectType := range []ObjectType{
		TypeUser, TypePlaylist, TypeEvent, TypeQueueEntry, TypeDevice, TypeImage,
	} {
		if !types[string(objectType)] {
			t.Errorf("ObjectType %q is not declared in %s", objectType, modelPath)
		}
	}
}

func TestRelationConstantsExistInModel(t *testing.T) {
	_, relations := loadModel(t)

	for _, relation := range []Relation{
		RelAccountOwner, RelAnyone, RelFriend, RelBlocked,
		RelPlaylistOwner, RelPlaylistAdmin, RelPlaylistEditor, RelPlaylistViewer,
		RelPlaylistPublic, RelOpenEdit,
		RelEventHost, RelEventAdmin, RelEventEditor, RelEventViewer, RelEventPublic,
		RelOpenVote, RelInvitedVote, RelWindowVote,
		RelParent, RelSuggester,
		RelDeviceOwner, RelPlayPauseGrant, RelSkipGrant, RelSeekGrant,
		RelChangeSongGrant, RelVolumeGrant,
		RelImageOwner, RelImagePublic, RelPlaylistCover, RelEventCover, RelOriginalImage,
	} {
		if !relations[string(relation)] {
			t.Errorf("Relation %q is not declared in %s", relation, modelPath)
		}
	}
}

// The payoff for deriving *_public / *_friends by suffix instead of writing out
// fourteen more constants: the rule is checked once, here, against the real file.
func TestVisibilityRelationsExistInModel(t *testing.T) {
	_, relations := loadModel(t)

	for _, field := range AllVisibilityFields {
		for _, relation := range []Relation{field.publicRelation(), field.friendsRelation()} {
			if !relations[string(relation)] {
				t.Errorf("derived relation %q is not declared in %s", relation, modelPath)
			}
		}
	}
}

func TestProfileVisibility(t *testing.T) {
	const user = "u1"

	// The deletes are the interesting column. Every case clears the flags that
	// must not survive, including the ones the caller may believe are absent --
	// "both flags present" reads as public, so a missed delete fails open.
	cases := []struct {
		scope   Scope
		writes  []Relation
		deletes []Relation
	}{
		{ScopePublic, []Relation{"bio_public"}, []Relation{"bio_friends"}},
		{ScopeFriends, []Relation{"bio_friends"}, []Relation{"bio_public"}},
		{ScopePrivate, nil, []Relation{"bio_public", "bio_friends"}},
		// An unrecognised value must behave as private, not as "leave it alone":
		// the permissive states are the ones spelled with tuples, so silence is
		// the only safe reading.
		{Scope("wat"), nil, []Relation{"bio_public", "bio_friends"}},
	}

	for _, tc := range cases {
		t.Run(string(tc.scope), func(t *testing.T) {
			writes, deletes := ProfileVisibility(user, FieldBio, tc.scope)
			assertRelations(t, "writes", writes, tc.writes)
			assertRelations(t, "deletes", deletes, tc.deletes)

			for _, tuple := range append(append([]Tuple{}, writes...), deletes...) {
				if tuple.User != Everyone {
					t.Errorf("subject = %q, want %q: the flags are wildcards, and a "+
						"per-user subject would make the flag mean nothing", tuple.User, Everyone)
				}
				if tuple.Object != UserRef(user) {
					t.Errorf("object = %q, want %q", tuple.Object, UserRef(user))
				}
			}
		})
	}
}

func TestNewUserWritesAccountOwnerAndAnyone(t *testing.T) {
	// Both are direct relations in the model and both are easy to forget. Without
	// account_owner the user cannot edit their own profile; without anyone they
	// are invisible to everyone else. Neither failure points at this function.
	change := NewUser("u1", nil)

	var hasOwner, hasAnyone bool
	for _, tuple := range change.Writes {
		switch {
		case tuple.Relation == RelAccountOwner && tuple.User == UserRef("u1") && tuple.Object == UserRef("u1"):
			hasOwner = true
		case tuple.Relation == RelAnyone && tuple.User == Everyone && tuple.Object == UserRef("u1"):
			hasAnyone = true
		}
	}
	if !hasOwner {
		t.Error("missing the account_owner self-tuple")
	}
	if !hasAnyone {
		t.Error("missing the anyone wildcard tuple")
	}

	// A nil map means every field is unset, and unset must read as private.
	if len(change.Writes) != 2 {
		t.Errorf("got %d writes for a profile with no visibility given, want exactly the "+
			"two structural tuples -- an absent field must not produce a flag", len(change.Writes))
	}
	if len(change.Deletes) != 0 {
		t.Errorf("got %d deletes, want 0: nothing exists yet for a brand new user", len(change.Deletes))
	}
	if change.ObjectKey != UserRef("u1") {
		t.Errorf("ObjectKey = %q, want %q -- the worker orders by this", change.ObjectKey, UserRef("u1"))
	}
}

// The defaults on user_profiles are public bio and preferences, friends-visible
// name and location, private birth date and phone. That is 2 structural tuples
// plus 5 flags, and no flags at all for the two private fields.
func TestNewUserFromSchemaDefaults(t *testing.T) {
	change := NewUser("u1", map[VisibilityField]Scope{
		FieldFirstName:   ScopeFriends,
		FieldLastName:    ScopeFriends,
		FieldBio:         ScopePublic,
		FieldBirthDate:   ScopePrivate,
		FieldLocation:    ScopeFriends,
		FieldPhone:       ScopePrivate,
		FieldPreferences: ScopePublic,
	})

	got := map[Relation]bool{}
	for _, tuple := range change.Writes {
		got[tuple.Relation] = true
	}

	for _, relation := range []Relation{
		RelAccountOwner, RelAnyone,
		"first_name_friends", "last_name_friends", "location_friends",
		"bio_public", "preferences_public",
	} {
		if !got[relation] {
			t.Errorf("missing write for %q", relation)
		}
	}
	for _, relation := range []Relation{
		"birth_date_public", "birth_date_friends", "phone_public", "phone_friends",
	} {
		if got[relation] {
			t.Errorf("wrote %q for a private field -- private is spelled by absence", relation)
		}
	}
	if len(change.Writes) != 7 {
		t.Errorf("got %d writes, want 7", len(change.Writes))
	}
}

func assertRelations(t *testing.T, label string, tuples []Tuple, want []Relation) {
	t.Helper()

	if len(tuples) != len(want) {
		t.Fatalf("%s: got %d tuples, want %d", label, len(tuples), len(want))
	}
	for i, relation := range want {
		if tuples[i].Relation != relation {
			t.Errorf("%s[%d]: got %q, want %q", label, i, tuples[i].Relation, relation)
		}
	}
}
