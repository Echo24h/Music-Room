# Tuple sync — developer guide

How to keep the OpenFGA permission graph in step with Postgres when you add or change a
mutation. Background and rationale: [`authz-sync-summary.md`](./authz-sync-summary.md),
[`data-model.md` §14](./data-model.md), [`permissions.md`](./permissions.md).

---

## The one rule

> **Enqueue the tuple change on the same `pgx.Tx` as the domain change, and deliver it
> after the commit.**

Everything else in this document follows from that. Passing the pool to `Enqueue` instead
of the transaction compiles, runs, passes your tests, and quietly removes the entire
guarantee — the outbox row would commit separately from the data it describes.

---

## The pattern

Any repository method that mutates a table listed in `data-model.md` §14 looks like this.
`internal/user/repository.go` is the working example.

```go
func (r *Repository) DoSomething(ctx context.Context, ...) (Thing, error) {
	tx, err := r.db.Begin(ctx)
	if err != nil {
		return Thing{}, err
	}
	defer func() { _ = tx.Rollback(ctx) }() // no-op after a successful Commit

	queries := sqlc.New(tx)

	// 1. the domain change
	row, err := queries.InsertTheThing(ctx, ...)
	if err != nil {
		return Thing{}, err
	}

	// 2. the tuple intent, on the SAME tx
	change := authz.Change{
		ObjectKey: authz.Object(authz.TypePlaylist, row.PublicID.String()),
		Origin:    authz.OriginPlaylistCreate, // add this constant to tuple.go
		Writes:    []authz.Tuple{ /* ... */ },
	}
	pending, err := r.outbox.Enqueue(ctx, tx, change)
	if err != nil {
		return Thing{}, err
	}

	// 3. commit, THEN deliver (on the pool -- the tx is finished)
	if err := tx.Commit(ctx); err != nil {
		return Thing{}, err
	}
	r.outbox.Deliver(ctx, r.db, pending)

	return Thing{...}, nil
}
```

`Deliver` returns nothing on purpose. Once the commit lands, both the data and the intent
are durable; a delivery failure is a delay, not a lost write, and failing the user's
request because a secondary system is slow trades a self-healing problem for a
user-visible one.

Your repository needs `internal/user.DB` (or an equivalent): `sqlc.DBTX` plus
`Begin(ctx)`. `*pgxpool.Pool` satisfies it. Take `*outbox.Outbox` in the constructor and
wire it from `cmd/main.go`.

---

## Building a `Change`

```go
type Change struct {
	Writes    []Tuple
	Deletes   []Tuple
	ObjectKey string // required
	Origin    string // required in practice
}
```

- **`ObjectKey`** is the FGA object the change is *about* — `authz.Object(type, publicID)`.
  The worker uses it to keep changes to the same object in order. `Enqueue` errors without it.
- **`Origin`** is a short label for whoever debugs a stuck row. Add a constant to the
  `Origin*` block in `tuple.go` rather than inlining a string — today it holds only
  `OriginRegister`, so the ones in the examples here are yours to add.
- **Object ids are always public UUIDs**, never the `BIGSERIAL` primary key.

Tuples:

```go
authz.Tuple{
	User:     authz.UserRef(userPublicID), // or authz.Everyone for a [user:*] relation
	Relation: authz.RelPlaylistOwner,
	Object:   authz.Object(authz.TypePlaylist, playlistPublicID),
}
```

Only **directly assignable** relations have constants — the ones declared with a type
restriction, like `define owner: [user]`. Computed relations (`can_view`, `can_edit_songs`)
are derived by the server and cannot be written.

### Conditions

Two relations carry a CEL condition. The parameters split across two moments:

| Condition | Written on the tuple | Supplied at `Check` time |
| --- | --- | --- |
| `license_active` | `expires_at`, `grant_event_id` | `current_time`, `request_event_id` |
| `within_vote_window` | `window_start_minutes`, `window_end_minutes`, `venue_timezone` | `current_time` |

```go
authz.Tuple{
	User:     authz.UserRef(granteeID),
	Relation: authz.RelSkipGrant,
	Object:   authz.Object(authz.TypeDevice, devicePublicID),
	Condition: &authz.Condition{
		Name: "license_active",
		Context: map[string]any{
			"expires_at":     "9999-12-31T23:59:59Z", // sentinel: CEL has no null
			"grant_event_id": "",                     // "" = standing grant
		},
	},
}
```

---

## Rules you must not break

**1. Mutually exclusive flags: delete the others in the same `Change`.**

The model spells a tri-state as flag pairs. Profile visibility: neither flag present means
private, **both present reads as public**. Vote licence: exactly one of `open_vote` /
`invited_vote` / `window_vote`. Splitting the delete and the write across two `Change`
values reintroduces a window where the graph is wrong in the *permissive* direction.

`authz.ProfileVisibility` already returns both halves — use it:

```go
writes, deletes := authz.ProfileVisibility(userPublicID, authz.FieldBio, authz.ScopeFriends)
change := authz.Change{ObjectKey: object, Origin: authz.OriginProfileUpdate,
	Writes: writes, Deletes: deletes}
```

**2. Derive from the row, not from the defaults.**

Read the value you just wrote and map it, rather than restating the column defaults in Go.
`visibilityOf(profile)` in `user/repository.go` does this. A default changed in a migration
must not be able to silently disagree with the graph.

**3. Some deletions have no trigger in the model — the handler must do them.**

FGA has no friendship precondition to re-evaluate. If you write code for any of these, the
tuple deletion is *your* job:

- **Unfriending** must delete that user's `device_control_licenses` tuples, or a revoked
  friend keeps driving the speaker forever.
- **Revoking a licence** sets `revoked_at` **and** deletes the tuple. Revocation is not a
  condition parameter.
- **Blocking** — same cascade (`permissions.md` §5).

**4. A `Check` passing is necessary, never sufficient.**

The third column of every table in `permissions.md` lists what must *also* be true —
`events.status`, `deleted_at`, entry status, the venue radius. Read it before wiring a
handler.

**5. Never author a tuple that isn't a transcription of a row.**

The only sanctioned exception is `user#blocked`, where one directional `user_blocks` row
becomes two tuples.

---

## Adding a new object type or relation

1. Edit `authz/model.fga`.
2. `make fga-validate` — **necessary, not sufficient**: it does not catch the server's
   512-byte cap on condition expressions.
3. `make fga-model` to push it. This is the real check.
4. Add the constant to `tuple.go`. `TestRelationConstantsExistInModel` parses the model
   file and will fail if the name does not match.

If the type's table has no `public_id` column (`devices`, `images`,
`event_queue_entries`), add one first.

---

## Testing

```bash
make docker-backend-test              # unit; no services needed
make docker-backend-test-integration  # brings up Postgres + OpenFGA first
make docker-backend-lint              # gofmt + go vet
```

There is no Go toolchain assumed on the host — these run in a container. The repo **root**
is mounted, not `backend/`, because `internal/authz`'s tests read `authz/model.fga`.

Integration tests are behind `//go:build integration`. Use a fake `outbox.Applier` when the
test is about outbox behaviour, and the real client when it is about the graph.

Two things worth testing for any new mutation:

- The tuples land, and the *derived* permission resolves — check `can_view`, not `viewer`.
- The change survives OpenFGA being down. `docker compose stop openfga`, mutate, confirm
  the request succeeds and the outbox row is retained.

---

## Operating it

```bash
# backlog -- in a healthy system this is empty
docker exec music-room-postgres psql -U postgres -d music_room -c \
  "SELECT id, origin, object_key, status, attempts, last_error, next_attempt_at
     FROM openfga_tuple_outbox ORDER BY id"

# what the graph actually holds for one object
curl -s -X POST http://localhost:8082/stores/$STORE/read \
  -H 'Content-Type: application/json' -d '{"tuple_key":{"object":"user:<uuid>"}}'
```

The backend logs the backlog at boot and every failed delivery. A row stuck with a high
`attempts` is holding back **every later change to the same object** — that is intentional
(ordering), and it means a poisoned row needs a human, not just patience.

Delivery is eventual. A `Check` can lag a mutation by the retry backoff (30s doubling to
10min). If a flow needs the graph to be current *now*, it must be a mutation whose inline
`Deliver` succeeded — which is the normal case, but not a guarantee.

### Config

| Variable | Default | Notes |
| --- | --- | --- |
| `APP_OPENFGA_API_URL` | `http://localhost:8082` | `http://openfga:8080` inside compose |
| `APP_OPENFGA_STORE_ID` | `01MRAVTHZ00000000000000000` | the fixed ULID `openfga-init` imports into |
| `APP_OPENFGA_MODEL_ID` | *(empty)* | empty = always latest. Pin it in production; the id is logged at boot |
| `APP_OPENFGA_SYNC_INTERVAL_SECONDS` | `15` | worker tick |
| `APP_OPENFGA_SYNC_BATCH` | `20` | rows per pass |

The backend **fails to boot** if the store is unreachable or has no authorization model.
That is deliberate: a tuple write that goes nowhere is invisible, and the first symptom
would be a permission denied for no reason, much later.
