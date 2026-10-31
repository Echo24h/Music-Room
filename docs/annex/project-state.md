# Music Room — Project state

A snapshot of where the project stands, written to be read after time away. Last checked
against the code on 2026-10-25.
Detail lives in the linked documents; this file is the map, not the territory.

- Swagger, served by the backend at `http://localhost:8081/docs/` — the API, RPC by RPC, generated from the `.proto` comments
- [`docs/annex/data-model.md`](data-model.md) — the database schema and why it looks like that
- [`docs/annex/permissions.md`](permissions.md) — the permission rules in plain language
- [`docs/annex/authz-sync-summary.md`](authz-sync-summary.md) — how Postgres and OpenFGA stay in step
- [`docs/annex/auth-client.md`](auth-client.md) — how the Flutter app holds a session
- [`docs/annex/load-testing.md`](load-testing.md) — the load tests and their results
- [`docs/`](../design-walkthrough.md) — the design walkthrough, diagrams and tech choices
- [`docs/annex/todo.md`](todo.md) — the gap list against the subject

---

## 1. Shape of the repo

| Path | Stack | Role |
| --- | --- | --- |
| `proto/` | Protobuf + buf | The client/server contract. Source of truth for both sides. |
| `backend/` | Go 1.25 | The API: gRPC + a REST/JSON gateway generated from the same protos |
| `frontend/app/` | Flutter | The client: Android, Linux (the eval "phone"), macOS/iOS in development; no web build |
| `image-service/` | Rust (axum) | Image resizing, one endpoint (`POST /resize`) |
| `authz/` | OpenFGA DSL | The permission model |
| `tests/` | Python + pytest | Black-box API test suite (218 tests) |
| `loadtest/` | k6 | Load tests, in their own compose project |
| `docs/` | — | The written record: data model, API, permissions |

`docker compose up` brings up seven containers: Postgres, Redis, the Go backend, the Rust
image service, OpenFGA, OpenFGA's own Postgres, plus two run-once containers that migrate
and seed the permission model. Redis still runs, but the backend no longer connects to it.
Optional profiles add the browser "phone" (`phone`, `phone2`) and an Android emulator (`android`,
needs `/dev/kvm`).

Ports: gRPC `50051`, REST `8081` (`8080` when the backend runs on the host), image service
`8080`, OpenFGA `8083` (gRPC) / `8082` (HTTP), Postgres `5432`, OpenFGA's Postgres `5433`,
Redis `6379`.

**Branch note.** `main` is the trunk. Feature work lands on it through GitHub pull requests from
topic branches (`feat/*`, `fix/*`, `chore/*`).

**Build state.** Two things are worth knowing before you try to run it:

- `backend/gen/`, `backend/db/sqlc/` and `frontend/app/lib/gen/` are gitignored generated code.
  The Docker images generate it themselves, so `make all` / `make eval` work on a fresh clone; a
  host build (`make backend`, `make frontend`) needs `make generate` first.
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
   (gRPC)                                  (REST)
            │                                     │
            ▼                                     ▼
 ┌──────────────────────────────────────────────────────────┐
 │  backend — one process                                   │
 │                                                          │
 │   :50051  gRPC  ──────────────┐                          │
 │                               ├──▶  handlers             │
 │   :8081   HTTP  ──▶ gateway ──┘      │                   │
 │                  ├─▶ /media/  (static image files)       │
 │                  └─▶ /docs/   (Swagger UI)               │
 └───────────────────────────────┼──────────────────────────┘
                                 │
        ┌────────────┬───────────┼────────────┬─────────────┐
        ▼            ▼           ▼            ▼             ▼
    Postgres      Redis      OpenFGA     image-service   Deezer API
   (source of    (running,  (+ its own      (Rust)        (public)
    truth)        not used)  Postgres)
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
  handler, the business rules and the SQL calls in one package, with the checks OpenFGA cannot
  express (venue radius, vote window, event status) in an `access.go` file.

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

On the read side, one gRPC interceptor (`internal/interceptor`) looks the RPC up in a policy
table, which says either "public" or which object and relation to ask about; builds the
question and asks OpenFGA; then the handler runs any residual Go check the model cannot
express — distance to a venue, resource state. An RPC missing from the table is denied.
The model, the outbox, the retry worker and the interceptor are all built and working.

### Supporting pieces

Small packages shared across services, each with one job: `media` (talk to the Rust resizer,
write the file, hand back a storage key), `music_provider` (Deezer, with its JSON shapes mapped
to ours at the boundary so they never leak), `mailer` (log or SMTP), `security` (password
hashing, token generation), `config` (typed environment variables), `authn` (session token →
identity), `authz` (row → tuple), `realtime` (the in-memory hub behind the Watch streams),
`ratelimit` (per-IP and per-user token buckets), `songs` (the Deezer song cache).

Images are worth a note because they cross three systems: the client sends bytes, the Go service
forwards them to the Rust service for resizing, writes the result to disk, and stores only
metadata in Postgres. The file is then served straight off disk under `/media/`.

### The client

The Flutter app is layered too. The path every live feature uses is short:

```
Command ──▶ GrpcSource (implements a feature *Api interface) ──▶ Store ──▶ Widget
```

A **Command** is one RPC call (`RpcCallCommand` for unary, `RpcWatchCommand` for a Watch
stream). A **GrpcSource** holds the generated client and implements a hand-written `*Api`
interface, so a store can be tested against a fake without a channel. A **Store** holds the
observable state (`ValueNotifier`s) a widget binds to. `LiveStream` keeps a Watch stream open
and reconnects it with backoff. The more generic `DomainSource` / `Repository` layers from the
first design are still in `core/` but no live feature goes through them.

Transport types never escape a source: a gRPC error is mapped into the app's own error type at
the boundary. The app is native gRPC only; the web half (REST + WebSocket, swapped in by
conditional import) was never finished and is not built.

The session sits slightly outside the pipeline: a `SessionRepository` keeps the token in step
across the server, secure storage and memory, a gRPC client interceptor attaches it to every
call, and the router redirects off the resulting state so no page navigates itself.
[`auth-client.md`](auth-client.md) is the guide.

### Realtime

Live screens hold a gRPC server stream open (`WatchPlaylist`, `WatchEvent`). After a write
commits, the service sends an empty signal to an in-memory hub (`internal/realtime`); every
stream on that topic re-reads the state for its own viewer and sends it. Streams re-check
`can_view` every 5 s, so a viewer who loses access is dropped. The hub lives in one process,
so several backends would need a cross-process signal (Redis pub/sub, for example). The old
WebSocket path (`/ws`, the transport abstraction, the client WebSocket layer and the chihuahua
package) was never used and was removed in October.

### Runtime

`docker compose` is the deployment unit: seven containers, of which two run once and exit (they
migrate OpenFGA's schema and push the permission model). The backend applies its own database
migrations on boot, then refuses to start if Postgres or the permission store is
unreachable — or if the permission store is reachable but empty, because a permission written into
the void fails much later with no visible cause. Configuration is environment variables with a
`.env` file; the Flutter app reads its own configuration at compile time.

## 3. What works today

Six gRPC services, all also reachable as REST/JSON, all documented in the Swagger (`/docs/`) and covered
by the Python test suite.

**Accounts** (`AuthService`) — register with email/password (Argon2id hashing), log in, log out,
verify email by code, reset a forgotten password by emailed code, and log in through Google or
42 intra, with linking and unlinking of OAuth accounts (a Facebook provider is written too, but
not enabled). Registering emails the
first verification code; `RequestEmailVerification` sends another, and both it and `VerifyEmail`
require a session, so a code only ever verifies the account it was sent to. Login returns an
opaque session token stored server-side, plus `email_verified` so the client knows whether to ask
for a code. A session dies on its absolute expiry, on revocation, or after
`APP_SESSION_IDLE_DAYS` (7) without a request. Logins are throttled: 5 failures per email or 20
per IP in 15 minutes, counted in Postgres.

**Profiles and social** (`UserService`) — read and edit a profile, with per-field visibility
(public / friends / private) applied on read; music preferences; avatar upload and delete
(resized by the Rust service, stored on disk, served at `/media/…`); friend requests with
accept and decline, and unfriending; blocking, which hides both users from each other; user
search.

**Catalogue** (`MusicProviderService`) — song search and lookup against Deezer's public API.
Songs are cached in the `songs` table the first time a playlist or queue uses them.

**Playlist Editor** (`PlaylistService`) — create, rename, delete and transfer a playlist; add,
remove and reorder songs; invite members; set or clear a cover; switch it between public and
private and its edit licence between "anyone" and "invited only"; list your own and your library
playlists; search public ones; watch one live (`WatchPlaylist`). Concurrent edits are handled
with a revision counter and an operation log.

**Track Vote** (`EventService`) — create, end and delete an event, find and read events subject
to visibility, invite people, list members, suggest songs, vote, read the queue ordered by votes,
control playback, choose the phone that plays the sound, and watch it live (`WatchEvent`). Three
vote licences work: anyone, invited only, or "at the venue during a time window". A background
timer advances the queue when a song ends, so the event keeps playing with no client connected.

**Control Delegation** (`DelegationService`) — register a device, list your devices, grant a
friend control of a device for one event, revoke it, and list who holds what.

**Activity log** — the interceptor writes one `activity_logs` row per RPC, with the caller's
platform, device and app version, whatever the outcome.

**Rate limits** — per IP on every call (`APP_RATE_LIMIT_RPS`, default 100/s) and per user on the
social routes, in memory.

### Testing

- **218 black-box API tests** (`tests/`, Python, 54 files) against a running stack: auth 30,
  user 42, track vote 55, playlist editor 62, control delegation 20, plus 9 at the top level
  (interceptor, activity log). Most call REST; the auth folder speaks gRPC through `grpcurl`.
  Fixtures insert users and sessions straight into Postgres, so every test carries a real token.
  `make docker-api-test` runs them in a container on the compose network.
- **Go tests**: 38 test files, 6 of them integration tests (`-tags integration`). They cover the
  auth services, password and token handling, the permission tuple constructors (two parse
  `model.fga`, so a constant that is not a real relation fails the build), the outbox, and the
  interceptor's policy table (`TestEveryRPCHasAPolicy` walks the proto registry and fails if an
  RPC has no policy entry). `make docker-backend-test` runs them without a Go toolchain on the host.
- **Flutter tests**: 86 files under `frontend/app/test/`, with hand-written fakes of the `*Api`
  interfaces and of secure storage; live tests in `test/live` against a running stack; one
  on-device test (`integration_test/`) for the real keychain.
- **Load tests**: k6 scenarios in `loadtest/`, one per service plus a mixed one. Results and
  method are in [`load-testing.md`](load-testing.md).

---

## 4. What is half-built

**Permissions.** Both halves exist.

- The permission *model* (`authz/model.fga`) runs in a container and is documented rule by rule
  in `docs/annex/permissions.md`. It covers users, playlists, events, queue entries, devices and
  images, including the time-window vote licence.
- **Writing** — every mutation that grants or removes a permission pushes its tuples through a
  transactional outbox, so a committed row always has a durable intent to sync
  (`docs/annex/authz-sync-summary.md`).
- **Reading** — `internal/interceptor` authenticates and authorizes every RPC before its
  handler, from a per-method policy table that denies anything it does not list
  (`docs/annex/authz-enforcement.md`). Lists use `ListObjects`.

What is still decided in Go, on purpose: the venue radius (CEL has no geospatial functions),
per-field profile redaction (what a response contains, not whether it is sent), delegated
playback (a licence per device and event, read in SQL), and `events.status`.
`docs/annex/authz-enforcement.md` lists where each one lives.

Not built yet: the periodic full reconciliation between Postgres and the permission graph (the
retry worker catches failed writes, not silent drift), and tuple sync for soft deletes.

**Authentication on requests.** Every RPC requires `authorization: Bearer <session_token>`
except six public ones — `Register`, `Login`, `OAuthLogin`, `RequestPasswordReset`,
`ResetPassword`, and `Logout`, which reads its own token. Requests name objects by public UUID
(`playlist_public_id`), and the `int64` fields the handlers use are filled in by the interceptor
after the check, so the object that was authorized and the row that gets touched are provably
the same one. A `*_public_id` naming the caller is verified against the session rather than
trusted. The session idle timeout is applied: `authn` rejects a session quiet for longer than
`APP_SESSION_IDLE_DAYS` and slides `last_used_at` only when it is over a minute stale, so an
auth check stays a read.

**The Flutter app.** Connected to the backend: the session, OAuth (Google and 42), profiles and
social, playlists (live editing), events (live queue, voting, the player), delegation, and the
settings pages. What is left:

- **No Facebook app** could be registered, so the app hides Facebook (no sign-in button, no
  Linked accounts row). The subject asks for social sign-up "Facebook/Google": Google covers it.
  No PKCE yet.
- `ListPlaylistOpsSince` is never called: on reconnect the app re-reads the whole playlist.
- **No web build.** The generated OpenAPI client is still built but nothing uses it.

---

## 5. What does not exist

- **Threat write-up** for the security part of the subject (`todo.md` §6).
- **Load-test run on x86_64 Linux** like the evaluation machines. The current numbers come from a
  dev Mac (`todo.md` §9).
- **`event_ops`**: the table exists, nothing writes to it.
- **Bonuses** — web build, IoT beacons, paid tier, offline mode. None started, and by the subject's
  own rule they do not count until the mandatory part is perfect.

---

## 6. The technical decisions

### Contract and transport

1. **Protobuf is the single source of truth.** One proto tree generates the Go server, the Dart
   client, and an OpenAPI/Swagger spec. A contract change is one edit, then `make buf-rebuild`.
2. **gRPC natively, REST/JSON through a gateway.** Both surfaces run the same handlers, so
   supporting REST costs nothing extra — and the subject's "REST preferred, Swagger-generated
   docs" requirement is met without giving up gRPC's streaming and codegen. All six services,
   `AuthService` included, are on the gateway.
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
    venue, resource state — stays a Go check *after* the model says yes. `docs/annex/permissions.md`
    records which checks those are. Reading the model alone makes authorization look finished
    when it is not.
13. **OpenFGA gets its own database.** Sharing one with the app would invite a join that hides
    the fact that the graph is derived.

### Data

14. **Migrations are flat files applied on every boot.** Flat is load-bearing: both the file
    embedding and the migration runner are non-recursive, so a file in a subdirectory is
    silently ignored and the app boots with no tables.
15. **SQL is hand-written, Go accessors are generated** (sqlc), with deliberate type overrides
    where the defaults are wrong. One migration hides its 25 partition statements inside a
    `DO` block specifically so the generator does not emit 25 phantom models.
16. **Playlist writes are a fixed three-step transaction** — take the row lock and bump the
    revision, make the change, append to the operation log, in that order. The lock is what
    makes revision numbers gapless, which is what lets a reconnecting client ask "what changed
    since N?" instead of refetching everything.
17. **Redis runs but the backend does not connect to it.** What would move there, and why the
    decision can wait, is recorded in the data model doc (§5).

### Services and tooling

18. **Image resizing is its own Rust service.** Two callers (avatars, playlist covers) share one
    client; files land on disk and are served statically, metadata goes in Postgres.
19. **Deezer is the catalogue, and its shapes never escape their package** — raw Deezer structs are
    mapped to our own types at the boundary. Deezer answers `200 OK` on business errors, so that
    is checked by hand.
20. **The boot sequence fails fast** on an unreachable database or permission store — and
    on a permission store that exists but is empty, because a tuple written into the void produces
    a denied permission much later with no visible cause.
21. **API tests are black-box, in Python, against a running stack.** They test what a client
    actually sees, including the gateway's JSON quirks, rather than what the Go code believes.
22. **The Flutter app is native gRPC only.** The plan was to swap in REST + WebSocket on web by
    conditional import; the WebSocket half was removed and no web build is made.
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

1. **Write the threat write-up** (graded): session theft, brute force, enumeration, IDOR,
   injection, upload abuse, secrets. (`todo.md` §6.)
2. **Rerun the load tests on x86_64 Linux** like the evaluation machines, find the knee, and
   justify the simultaneous-user number in `load-testing.md`. (`todo.md` §9.)
3. **Fill the Google and 42 client secrets** in the root `.env`. (`todo.md` §10.)
4. **Build the reconciliation sweep** between Postgres and OpenFGA, and tuple sync for soft
   deletes (`authz-sync-summary.md`).
5. **Use `ListPlaylistOpsSince` on reconnect** instead of re-reading the whole playlist.
