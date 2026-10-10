# `permissions` → `dev` — what changed

Summary of the branch for review. `dev` is an ancestor of `permissions`, so the merge is a
fast-forward: nothing on `dev` is rewritten or dropped.

Depth on each topic lives elsewhere: [`permissions.md`](./permissions.md) (the rules),
[`authz-sync-guide.md`](./authz-sync-guide.md) (writing tuples),
[`authz-enforcement.md`](./authz-enforcement.md) (reading them),
[`todo.md`](./todo.md) §4–§6 (what is still missing, with the code).

```
56 files changed, ~5650 insertions, ~870 deletions   (+ 18 new files)
```

| Area | Files | What |
| --- | --- | --- |
| `authz/` | 2 | the OpenFGA model + the store bootstrap |
| `proto/` | 6 | public UUIDs on the wire |
| `backend/internal/` | 32 | tuple constructors, outbox, repositories, interceptor |
| `backend/db/` | 12 | outbox table, public_id columns, resolution queries |
| `docs/` | 12 | 3 new documents, 9 updated |
| `docker-compose.yaml`, `Makefile` | 2 | OpenFGA services, containerised Go targets |

---

## 1. The permission model (committed earlier on the branch)

`authz/model.fga` — six object types, per-field profile visibility as flag pairs, three
mutually exclusive vote licences, and two CEL conditions (`license_active`,
`within_vote_window`). Runs as two compose services (`openfga`, `openfga-postgres`) plus a
one-shot `openfga-init` that imports the store at a fixed id. **The backend refuses to boot
without a reachable store holding a model** — a tuple write that goes nowhere is invisible,
and the first symptom would be a denial with no cause, much later.

## 2. Writing tuples — a transactional outbox

`00015_openfga_outbox.sql` + `backend/internal/authz/outbox/`. A tuple change is written to a
table **inside the same transaction as the domain change**, then delivered: inline after the
commit, and by a worker every 15s for whatever that missed. Rows are deleted on success, so an
empty table means in sync. Ordering is per object key; delivery is idempotent.

`outbox.InTx` is the only sanctioned way in. It hands the callback a `pgx.Tx` and nothing else,
so the one rule that matters — enqueue on the transaction, not the pool — cannot be broken by
a call site.

**19 mutations now sync**, across accounts, social, playlists, events, delegation and images.
Per-slice table in [`authz-sync-summary.md`](./authz-sync-summary.md).

One behaviour change, not just a sync: **`BlockUser` revokes the device-control grants between
the two users**, in Postgres and in the graph. It did not before — delegation is friends-only
only at write time, so a block left an ex-friend driving the speaker.

## 3. Reading tuples — the interceptor

`backend/internal/interceptor/`. Authenticates the `authorization: Bearer <token>` metadata
into an identity, then runs the `Check`s a per-method policy table declares. Covers gRPC and
REST (the gateway dials the same port and forwards the header). `/ws` is **not** covered.

- **An RPC with no policy entry is denied**, and `TestEveryRPCHasAPolicy` walks the proto
  registry so a missing entry fails the build rather than a request.
- **A denied read is `NotFound`**, a denied write is `PermissionDenied`: discovery and read are
  the same permission, so an unviewable object must not be distinguishable from an absent one.
- **A check that cannot be answered is a denial.** The write path retries forever; a check has
  to answer now.

`canViewPlaylist`, `canEditPlaylist`, `canViewEvent` and `canVoteInEvent` are **deleted** rather
than kept as a second opinion. That widened two permissions, because the Go code only knew
"owner or member": a playlist admin can now set a cover, an event admin can now change a vote
licence — both of which `model.fga` has allowed since its first draft.

## 4. API change: public UUIDs on the wire

Every request that names an object carries `*_public_id`, and the REST paths bind to it
(`GET /v1/playlists/{playlist_public_id}`). The interceptor checks that id, resolves it, and
stamps the internal id into the matching `int64` field — so the object authorized and the row
the handler touches are provably the same object. The caller comes from the session; a
`*_public_id` naming someone else is refused rather than silently corrected.

Also: `DeviceDTO` and `EventQueueEntryDTO` gained `public_id` (without it those objects were
unnameable), `SuggestSongRequest` gained suggester coordinates, and every DTO now emits the
canonical dashed UUID — three of them emitted dash-less hex, so the same id had two spellings.

**Breaking for clients.** The `int64` request fields are now server-filled; a client that sends
only them gets `InvalidArgument`. Nothing in `frontend/` is wired to these RPCs yet, so the only
casualty is the Python suite (below).

## 5. Pre-existing defects fixed on the way

None of these were introduced here; the first made the backend unbootable.

| | Was |
| --- | --- |
| `00015_oauth_intra42.sql` / `00015_openfga_outbox.sql` | duplicate goose version → `panic` on boot. Renumbered to 16; its enum value was also missing, so **42 logins were failing** |
| `docker-compose.yaml` | referenced an undeclared volume → the whole project was invalid |
| ports | backend REST and OpenFGA gRPC both claimed host `8081` |
| backend service | no `APP_OPENFGA_*` env and no dependency on `openfga-init` |
| `make help` | advertised seven targets that did not exist (`docker-backend-*`, `openfga`, `fga-*`) |

## 6. Verification

- `make docker-backend-test` — green, including 25 tuple-construction tests and 26 policy/
  interceptor tests. Two of them parse `model.fga`, so a constant that is not a real relation
  fails the build.
- `make docker-backend-test-integration` — green against live Postgres + OpenFGA.
- `make docker-backend-lint` — gofmt and vet clean.
- Live, both transports: 19/19 writes produce the expected `Check` results; 31 read cases
  behave, including both CEL conditions, the block cascade, and `NotFound`-not-`PermissionDenied`
  on unviewable objects. OpenFGA stopped mid-mutation: the request succeeds, the outbox retains,
  the worker drains on restart.

## 7. Known consequences

- **The Python API suite is red: 100 of 118, all 401.** Deliberate. Those tests insert users
  straight into Postgres and call REST with no token, and they cannot log in either because
  `AuthService` is not registered on the gateway. `todo.md` §8 has the fix; it is the first
  item in `project-state.md` §7.
- **`/ws` sees no interceptor** and gRPC streams are denied wholesale. `todo.md` §5.
- **Four residual checks are marked `PLACEHOLDER`, not written**: per-field profile redaction
  (needs `BatchCheck`), delegated playback (a Check on the event OR one on the device),
  `events.status`, and `ListObjects` for listings. Each has its code in `todo.md` §4 and §6.
- **`backend/db/sqlc/` is half-tracked** — the directory is gitignored but three of its
  seventeen generated files are in the index, so they show as modifications on every
  regeneration and a fresh clone gets three files out of seventeen. Left as-is: making it
  consistent (`git rm --cached`) is a repo-hygiene decision, not part of this work.
- `backend/gen/` and `backend/db/sqlc/` must exist for the Docker image to build (`make
  docker-generate`). Unchanged by this branch, but newly load-bearing since the protos moved.
