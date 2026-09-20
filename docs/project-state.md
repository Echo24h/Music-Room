# Music Room — Project state

A snapshot of where the project stands, written to be read after time away.
Detail lives in the linked documents; this file is the map, not the territory.

- [`docs/api/`](api/README.md) — the API, RPC by RPC
- [`docs/data-model.md`](data-model.md) — the database schema and why it looks like that
- [`docs/permissions.md`](permissions.md) — the permission rules in plain language
- [`docs/authz-sync-summary.md`](authz-sync-summary.md) — how Postgres and OpenFGA stay in step
- [`docs/auth-client.md`](auth-client.md) — how the Flutter app holds a session
- [`docs/todo.md`](todo.md) — the gap list against the subject

---

## 1. Shape of the repo

| Path | Stack | Role |
| --- | --- | --- |
| `proto/` | Protobuf + buf | The client/server contract. Source of truth for both sides. |
| `backend/` | Go 1.25 | The API: gRPC + a REST/JSON gateway generated from the same protos |
| `frontend/app/` | Flutter | The client (mobile / desktop / web) |
| `frontend/packages/chihuahua/` | Dart | WebSocket client that imitates gRPC call shapes — extraction in progress |
| `frontend/packages/protoc-gen-commands/` | Dart | Custom code generator for frontend boilerplate — WIP |
| `image-service/` | Rust (axum) | Image resizing, one endpoint (`POST /resize`) |
| `authz/` | OpenFGA DSL | The permission model |
| `tests/` | Python + pytest | Black-box API test suite (128 tests) |
| `docs/` | — | The written record: data model, API, permissions |

`docker compose up` brings up seven containers: Postgres, Redis, the Go backend, the Rust
image service, OpenFGA, OpenFGA's own Postgres, plus two run-once containers that migrate
and seed the permission model.

Ports: gRPC `50051`, REST `8081` (`8080` when the backend runs on the host), image service
`8080`, OpenFGA `8083` (gRPC) / `8082` (HTTP), Postgres `5432`, OpenFGA's Postgres `5433`,
Redis `6379`.

**Branch note.** Everything current is on `auth-client`, which carries the client-side
session work on top of `permissions`/`dev`. `main` is far behind — roughly 500 files and
47,000 lines. Treat the topic branch as the real trunk until it is merged.

**Build state.** The branch compiles, vets and passes its unit tests. Two things are worth
knowing before you try to run it:

- `backend/gen/` and `backend/db/sqlc/` are gitignored generated code, and the backend's
  Dockerfile expects them to be present in the build context. A fresh clone must run
  `make generate` (or at least `buf generate` + `sqlc generate`) before `make all`, or the
  image build fails with `no required module provides package .../gen/go/music_room/v1`.
- No Go toolchain is assumed on the host — the `docker-backend-*` make targets run the
  compiler in a container.

---

## 2. Architecture recap

### The shape of it

One Go process serves everything. It listens on two ports and the second one is a
translation of the first: the REST gateway dials the gRPC port over loopback, so both
protocols run the *same* handlers. Nothing is implemented twice.

```
   Flutter client                          Python test suite
   (gRPC on native, REST on web)           (REST)
            │                                     │
            ▼                                     ▼
 ┌──────────────────────────────────────────────────────────┐
 │  backend — one process                                   │
 │                                                          │
 │   :50051  gRPC  ──────────────┐                          │
 │                               ├──▶  handlers             │
 │   :8081   HTTP  ──▶ gateway ──┘      │                   │
 │                  ├─▶ /media/  (static image files)       │
 │                  └─▶ /ws      (echo placeholder)         │
 └───────────────────────────────┼──────────────────────────┘
                                 │
        ┌────────────┬───────────┼────────────┬─────────────┐
        ▼            ▼           ▼            ▼             ▼
    Postgres      Redis      OpenFGA     image-service   Deezer API
   (source of    (running,  (+ its own      (Rust)        (public)
    truth)        unused)    Postgres)
```

Postgres is the source of truth for everything. Every other store is either derived from
it (OpenFGA), a cache of something external (Deezer songs), or not yet used (Redis).

### Four layers, top to bottom

**1. The contract.** The `.proto` files are the only place the client/server boundary is
described. One generation step fans them out to the Go server stubs, the REST gateway, the
Dart client and a Swagger file. Hand-written code never crosses that boundary, which is why
adding a field is one edit rather than four.

**2. Handlers.** One Go package per gRPC service, each embedding the generated "unimplemented"
base so a new RPC in the proto compiles before it is written. Two layering styles coexist here:

- `AuthService` is split three ways — a thin handler in `internal/services/`, the actual logic
  in `internal/auth/{register,login,logout,emailverif,oauth}`, and data access in
  `internal/{user,session,token}` repositories. The logic packages depend on interfaces, not on
  Postgres, and are unit-tested without a database.
- The other five services (`playlist`, `event`, `user`, `delegation`, `music_provider`) keep the
  handler, the business rules and the SQL calls in one package, with permission rules pulled out
  into an `access.go` file.

Which of the two is the target has not been decided. The split pays off where logic is
intricate and worth testing in isolation; the flat form is less ceremony for
validate-then-query work.

**3. Data access.** SQL is hand-written; the Go functions that call it are generated. The
transaction boundary sits in the handler — each service has a small `beginTx` helper — because
several operations need multiple statements to be atomic, and one of them needs more than that:
a playlist write takes a row lock, bumps a revision, makes the change, and appends to an
operation log, in that order. The queries themselves carry the invariants, and the comments in
them explain why rather than what.

**4. Permissions.** The design is a dedicated authorization service (OpenFGA) holding the
permission graph, with Postgres projecting rows into it:

```
   domain change ──┐
                   ├── one Postgres transaction
   tuple intent ───┘         │
                             ▼
                      immediate push ──▶ OpenFGA
                             │  (on failure)
                             └──▶ retry worker, every 15s
```

On the read side the intended path is a single gRPC interceptor: look the RPC up in a route
registry, which says either "no check needed" or which object and relation to ask about; build
the question, ask OpenFGA; then run any residual Go check the model cannot express — distance to
a venue, resource state — before the handler runs.

The interceptor does not exist yet, and the hand-written checks in `access.go` are standing in
for it (see §4). The model, the outbox and the retry worker are built and working.

### Supporting pieces

Small packages shared across services, each with one job: `media` (talk to the Rust resizer,
write the file, hand back a storage key), `music_provider` (Deezer, with its JSON shapes mapped
to ours at the boundary so they never leak), `mailer` (log or SMTP), `security` (password
hashing, token generation), `config` (typed environment variables), `authn` (session token →
identity), `authz` (row → tuple).

Images are worth a note because they cross three systems: the client sends bytes, the Go service
forwards them to the Rust service for resizing, writes the result to disk, and stores only
metadata in Postgres. The file is then served straight off disk under `/media/`.

### The client

The Flutter app is layered too, and the layering is generic on purpose — most of it is written
once and parameterised per feature:

```
Command ──▶ Source ──▶ DomainSource ──▶ Repository ──▶ Store ──▶ Widget
```

A **Command** is one RPC call, wrapped so unary, server-stream and bidirectional calls have the
same shape. A **Source** is a transport — it holds the channel or HTTP client and knows nothing
about features. A **DomainSource** pairs one feature's fetch/watch/sync sources with their
commands. A **Repository** turns "a snapshot plus a stream of changes" into one coherent stream of
domain objects, and owns no Flutter types. A **Store** holds the observable state a widget binds
to, plus keyed stream subscriptions it can individually replace or cancel.

Two rules hold the client together. Transport types never escape a source: a gRPC or HTTP error is
mapped into the app's own error type at the boundary. And the transport itself is chosen at compile
time by conditional import — gRPC on native, REST plus WebSocket on web — so both halves must
export the same class names.

The session is the one slice wired end to end, and it sits slightly outside the pipeline
because it has nothing to watch: a `SessionRepository` keeps the token in step across the
server, secure storage and memory, a gRPC client interceptor attaches it to every call, and
the router redirects off the resulting state so no page navigates itself.
[`auth-client.md`](auth-client.md) is the guide.

### Realtime — unresolved

The backend has a stream abstraction meant to let one handler serve either a gRPC stream or a
WebSocket, and the client has a WebSocket layer that imitates gRPC call semantics. Neither is
connected: the backend half is commented out and still refers to a proto package that has since
been deleted, and `/ws` is an echo server. Whether this is the plan or should be removed has not
been decided — everything built since August went into request/response instead.

### Runtime

`docker compose` is the deployment unit: seven containers, of which two run once and exit (they
migrate OpenFGA's schema and push the permission model). The backend applies its own database
migrations on boot, then refuses to start if Postgres, Redis or the permission store is
unreachable — or if the permission store is reachable but empty, because a permission written into
the void fails much later with no visible cause. Configuration is environment variables with a
`.env` file; the Flutter app reads its own configuration at compile time.

## 3. What works today

Six gRPC services, all also reachable as REST/JSON, all documented in `docs/api/` and covered
by the Python test suite.

**Accounts** (`AuthService`) — register with email/password (Argon2 hashing), log in, log out,
verify email by code, and log in through Google, Facebook or 42 intra. Registering emails the
first verification code; `RequestEmailVerification` sends another, and both it and `VerifyEmail`
now require a session, so a code only ever verifies the account it was sent to. Login returns an
opaque session token stored server-side, plus `email_verified` so the client knows whether to ask
for a code. A session dies on its absolute expiry, on revocation, or after
`APP_SESSION_IDLE_DAYS` (7) without a request.

**Profiles and social** (`UserService`) — read and edit a profile, with per-field visibility
(public / friends / private) applied on read; music preferences; avatar upload and delete
(resized by the Rust service, stored on disk, served at `/media/…`); friend requests with
accept and decline; blocking, which hides both users from each other.

**Catalogue** (`MusicProviderService`) — song search and lookup against Deezer's public API.

**Playlist Editor** (`PlaylistService`) — create a playlist, add, remove and reorder songs,
read it back, invite members, set or clear a cover image, switch it between public and private,
and switch its edit licence between "anyone" and "invited only". Concurrent edits are handled
with a revision counter and an operation log, so a client that falls behind can ask for what
changed instead of refetching.

**Track Vote** (`EventService`) — create an event, find and read events subject to visibility,
invite people, list members, suggest songs, vote, read the queue ordered by votes, and control
playback. Three vote licences work: anyone, invited only, or "inside a time window". A
background timer advances the queue when a song ends, so the event keeps playing with no client
connected.

**Control Delegation** (`DelegationService`) — register a device, list your devices, grant a
friend one or more playback controls (play/pause, skip, seek, change song, volume) either for a
single event or as a standing grant, revoke a grant, and list who holds what.

### Testing

- **128 black-box API tests** (`tests/`, Python) hitting the REST surface of a running stack:
  auth 28, user 44, track vote 25, playlist editor 21, control delegation 10. They
  cover the interesting cases — visibility, licences, concurrency, not-found. `make api-test`
  runs them. **100 of them are currently red** (401): they predate authentication being
  enforced — see §4. The auth folder is the exception: it speaks gRPC through `grpcurl` and
  carries real tokens, including a file that drives the session idle window straight through
  Postgres (`tests/auth/test_session_idle.py`).
- **Go unit tests**: the auth services, password and token handling, the permission tuple
  constructors (25 tests, including two that parse `model.fga` so a constant that is not a real
  relation fails the build), and the interceptor's policy table (26, including one that walks
  the proto registry and fails if an RPC has no policy entry). `make docker-backend-test` runs
  them without a Go toolchain on the host.
- **13 Go unit test files** over the auth services, password and token handling, permission
  tuple construction, and the OpenFGA sync machinery.
- **Flutter tests**: 31 cases, none needing a backend — the auth interceptor and source against
  a real gRPC server on a loopback port, the session store against a fake API and a fake secure
  storage, the router's redirect table as a plain function, and two widget tests that boot the
  app. The secure token store is still tested twice (mocked, and on a real device for the
  keychain). Everything outside auth and storage remains untested.

---

## 4. What is half-built

**Permissions.** Both halves now exist, and this is where most of the recent work went.

- The permission *model* (`authz/model.fga`) runs in a container and is documented rule by rule
  in `docs/permissions.md`. It covers users, playlists, events, queue entries, devices and
  images, including per-field profile visibility and the time-window vote licence.
- **Writing** — every mutation that grants or removes a permission pushes its tuples through a
  transactional outbox, so a committed row always has a durable intent to sync
  (`docs/authz-sync-summary.md`).
- **Reading** — `internal/interceptor` authenticates and authorizes every RPC before its
  handler, from a per-method policy table that denies anything it does not list
  (`docs/authz-enforcement.md`). The Go checks that duplicated the model
  (`canViewPlaylist`, `canEditPlaylist`, `canViewEvent`, `canVoteInEvent`) are deleted.

What is still decided in Go, on purpose or for now: the venue radius (CEL has no geospatial
functions), per-field profile redaction (needs a `BatchCheck`), delegated playback (a Check on
the event OR one on the device, with the relation depending on the button pressed), and
`events.status`, which nothing checks at all. Each one has its code sketched in `docs/todo.md`
§2.1, and `grep -rn PLACEHOLDER backend/internal` finds the spots.

One gap worth knowing before trusting any of it: **`/ws` sees no interceptor** — it is a
bespoke handler on the HTTP mux. (The session idle timeout, listed here until recently, is
now applied: `authn` rejects a session quiet for longer than `APP_SESSION_IDLE_DAYS` and
slides `last_used_at` only when it is over a minute stale, so an auth check stays a read.)

**Authentication on requests.** Done, and it changed the shape of the API. Every RPC requires
`authorization: Bearer <session_token>` except the four ways in — `Register`, `Login`,
`OAuthLogin` and `Logout`, which reads its own token; requests name objects by
public UUID (`playlist_public_id`), and the `int64` fields the handlers use are filled in by
the interceptor after the check, so the object that was authorized and the row that gets
touched are provably the same one. A `*_public_id` naming the caller is verified against the
session rather than trusted.

The cost, accepted deliberately: **the Python suite is red — 100 of 128 tests fail with 401.**
They insert users straight into the database and call REST with no token, and they cannot log
in either, because `AuthService` is not registered on the gateway. `docs/todo.md` §2.2 has the
fix.

**Realtime.** The `/ws` endpoint is still an echo server. A transport abstraction exists on the
backend so a handler could serve either gRPC or WebSocket, and the Flutter side has a WebSocket
client that imitates gRPC semantics — but no feature pushes anything. Playlist and queue updates
are pull-only.

**The Flutter app.** The architecture is finished and the app is not. The layered pipeline
(command → source → repository → store → widget), error mapping, loading/error state containers,
and the conditional-import trick that swaps gRPC for REST on web are all in place and coherent.
What is connected to the backend: the session, and song search.

The session slice is done on native ([`auth-client.md`](auth-client.md)): sign up, sign in,
sign out, email verification and resend all call the real RPCs; the token is persisted in the
keychain and restored before the first frame; every call carries it; an `UNAUTHENTICATED`
answer signs the user out with an explanation rather than failing silently. What is left:

- **No web half for auth.** `AuthService` is not on the REST gateway, so a web build cannot
  sign in at all — nothing to fix on the client until the server registers it.
- **OAuth is not wired.** The buttons exist, the backend RPC works, the browser flow does not.
- Playlists come from a repository that returns hardcoded mock data.
- The permissions page (1,000 lines of toggles for visibility, vote licences, geofence radius,
  time windows) is a design mockup holding local state.
- `frontend/packages/chihuahua/` duplicates the app's WebSocket code; the extraction is unfinished,
  so check which copy is actually imported before editing either.
- `frontend/flutter_app/` is a dead stub from the first prototype. Ignore it.

---

## 5. What does not exist

- **Password reset.** Explicitly required by the subject. No RPC, no plan in code.
- **Activity logging.** The subject wants every mobile action logged with platform, device and
  app version. The table exists, partitioned by month; the device columns exist; nothing writes
  a row.
- **Load testing.** The subject asks for measured concurrent-user limits on all three services,
  with documented server specs. Nothing has been measured.
- **Brute-force protection.** A `login_attempts` table exists; whether login consults it has not
  been verified.
- **Periodic reconciliation** between Postgres and the permission graph. The retry worker catches
  failed writes; a full sweep to catch silent drift was designed and deliberately skipped.
- **Bonuses** — web build, IoT beacons, paid tier, offline mode. None started, and by the subject's
  own rule they do not count until the mandatory part is perfect.

---

## 6. The technical decisions

### Contract and transport

1. **Protobuf is the single source of truth.** One proto tree generates the Go server, the Dart
   client, and an OpenAPI/Swagger spec. A contract change is one edit, then `make buf-rebuild`.
2. **gRPC natively, REST/JSON through a gateway.** Both surfaces run the same handlers, so
   supporting REST costs nothing extra — and the subject's "REST preferred, Swagger-generated
   docs" requirement is met without giving up gRPC's streaming and codegen. `AuthService` is
   gRPC-only on purpose.
3. **Client metadata travels in headers, never in the message body** — the session token belongs
   in gRPC metadata. Enforced on both sides now: the server reads it from metadata only, and on
   the client a single interceptor attaches it, so no call site can forget or fake it.

### Identity

4. **Opaque server-side session tokens, not JWTs.** The `user_sessions` table *is* the session
   store, so revoking a session is one `UPDATE` that takes effect on the next request. This is
   the whole reason there is no access/refresh split and no rotation chain — those exist only to
   work around the fact that a signed token cannot be revoked. Two expiry clocks: absolute and
   idle, both enforced in Go.
5. **The client treats `UNAUTHENTICATED` as the session's end, and does not predict it.** It
   knows the absolute expiry and checks it when restoring, but the idle window slides
   server-side and is unknowable from outside, so a rejected call is the signal — which also
   covers revocation from another device, and would keep working if the lifetimes changed.
6. **Mail validation is enforced by the client, not the server.** The subject demands it; the
   server lets an unverified account call every RPC and only reports the flag. The app holds
   such a user on the verification screen. The rule is one redirect function, so moving it
   server-side later is a policy-table change, not a rewrite.
7. **OAuth providers are optional at boot.** Only the ones with credentials configured get
   registered; the app starts fine with none.
8. **Email sending is pluggable** — writes to the log by default so the project runs with zero
   configuration, SMTP when asked. If SMTP is requested but misconfigured, the app refuses to
   start rather than silently falling back.

### Permissions

9. **Postgres is the source of truth; OpenFGA holds a derived copy.** Tuples are a mechanical
   projection of rows, never authored by hand. The one deliberate exception: a one-way block row
   becomes two tuples, because a block should cut both ways.
10. **The two systems are kept in step with an outbox.** A tuple change is written to a table
   *inside the same Postgres transaction as the domain change*, which makes "a committed change
   always has a durable intent" a property of the database rather than of the code path.
   Delivery is then best-effort: try immediately, retry in the background every 15s. The
   consequence, accepted: a permission check can lag a change by one retry cycle.
11. **Permission objects are identified by public UUIDs, not database keys** — so a check can be
   answered from the request alone, with no database round trip on the hot path of the service
   whose job is to avoid one.
12. **The model answers relationship questions only.** Anything it cannot express — distance to a
    venue, resource state — stays a Go check *after* the model says yes. `docs/permissions.md`
    records which checks those are. Reading the model alone makes authorization look finished
    when it is not.
13. **OpenFGA gets its own database.** Sharing one with the app would invite a join that hides
    the fact that the graph is derived.

### Data

14. **Migrations are flat files applied on every boot.** Flat is load-bearing: both the file
    embedding and the migration runner are non-recursive, so a file in a subdirectory is
    silently ignored and the app boots with no tables. *(Two files are currently both numbered
    `00015` — worth fixing.)*
15. **SQL is hand-written, Go accessors are generated** (sqlc), with deliberate type overrides
    where the defaults are wrong. One migration hides its 25 partition statements inside a
    `DO` block specifically so the generator does not emit 25 phantom models.
16. **Playlist writes are a fixed three-step transaction** — take the row lock and bump the
    revision, make the change, append to the operation log, in that order. The lock is what
    makes revision numbers gapless, which is what lets a reconnecting client ask "what changed
    since N?" instead of refetching everything.
17. **Redis is connected but holds nothing yet.** What would move there, and why the decision can
    wait, is recorded in the data model doc.

### Services and tooling

18. **Image resizing is its own Rust service.** Two callers (avatars, playlist covers) share one
    client; files land on disk and are served statically, metadata goes in Postgres.
19. **Deezer is the catalogue, and its shapes never escape their package** — raw Deezer structs are
    mapped to our own types at the boundary. Deezer answers `200 OK` on business errors, so that
    is checked by hand.
20. **The boot sequence fails fast** on an unreachable database, Redis, or permission store — and
    on a permission store that exists but is empty, because a tuple written into the void produces
    a denied permission much later with no visible cause.
21. **API tests are black-box, in Python, against a running stack.** They test what a client
    actually sees, including the gateway's JSON quirks, rather than what the Go code believes.
22. **The Flutter app swaps transports at compile time** — gRPC on native, REST + WebSocket on web,
    via conditional imports. Both halves must export the same class names.
23. **Everything goes through the root `Makefile`.** Code generation, teardown levels, test stack
    lifecycle. Config is environment variables with a `.env`; the Flutter app reads its config at
    compile time, so `.env` must be passed explicitly on `flutter run`.

### How the project writes things down

24. **Comments and docs record why, at length, including decisions already argued out.** The
    database queries, the permission model and the router all carry prose explaining tradeoffs.
    The convention is: when you make a non-obvious choice, write down why — and check whether the
    existing prose already answers your question before re-deciding it. Some of it is in French,
    some in English.

---

## 7. If you are picking this back up

In rough order of importance:

1. **Put the Python suite back in the green.** It is the only end-to-end coverage this project
   has, and 100 of its 128 tests are failing on 401 because authentication is now enforced and
   they were written before it was. Register `AuthService` on the gateway, then give
   `tests/conftest.py` a fixture that logs in and attaches the token. Everything below is
   harder to trust until this is done. (`todo.md` §2.2.)
2. **Close the two holes the interceptor does not cover.** `/ws` sees no interceptor at all,
   and gRPC streams are denied wholesale — so the first streaming RPC will not work until its
   check is written, and it needs to drop subscribers who *lose* the permission mid-stream, not
   just check them at the handshake. (`todo.md` §2.1a and §2.1b.)
3. **Finish the residual checks.** Four of them, all with the code sketched in `todo.md` §2.1:
   the per-field profile `BatchCheck`, the delegated-playback Check pair, `events.status`, and
   `ListObjects` for anything that returns a list.
4. **Password reset and activity logging** — both explicitly required, both small.
5. **Connect the rest of the Flutter app to the API.** Login is done and is the template for
   the others: a source implementing a hand-written interface, a repository, a store, and no
   navigation inside the widgets. Playlists are the natural next slice; OAuth in the app and
   a web half for auth both wait on the gateway registration in item 1.
6. **Load testing**, which needs the rest to be stable first.
