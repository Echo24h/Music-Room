# Music Room — What is left to do

The gap list against the subject (`en.subject.pdf`), checked against the code rather than
against the other docs. Where [`project-state.md`](project-state.md) or [`api/`](api/README.md)
disagree with this file, this file was checked more recently — both still claim song reordering
and edit-licence switching exist, and neither has an RPC.

Ordering matters more than usual here. The subject is explicit: *"the bonus part will only be
assessed if the mandatory part is PERFECT."* Nothing in §11 is worth an hour until §0–§10 are
closed.

Suggested order: §0 → §8 (green tests, so everything after is verifiable) → §2, §3, §1
(missing RPCs) → §5 (realtime) → §6 → §10 (the app, split across the team) → §9 → §7 →
bonuses.

---

## 0. Hygiene — small, but each one can fail the defence on its own

- [ ] **`frontend/app/.env` is tracked by git** (since `c5c8cd1`). It only holds host/port
  today, but the subject says a committed env file is an outright failure, and an evaluator will
  not read its contents before judging. `git rm --cached frontend/app/.env`; the root
  `.gitignore` already covers it once untracked.
- [ ] **A fresh clone does not build.** `backend/gen/` and `backend/db/sqlc/` are gitignored and
  the backend Dockerfile expects them in the build context, so `make all` fails with
  `no required module provides package .../gen/go/music_room/v1`. Either `make all` depends on
  `make generate`, or the Dockerfile runs `buf generate` + `sqlc generate` itself. The second is
  better: the subject requires the project to build from a clone, not from a clone plus a
  remembered step.
- [ ] **Two migrations are numbered `00015`.** goose orders by version, so which one runs first
  is an accident. Renumber one.

## 1. V.1 User

- [ ] **Password reset** — explicitly required, no RPC. `RequestPasswordReset(email)` sends a
  single-use code through `user_tokens` (same machinery as email verification) and answers the
  same thing whether the address exists or not, so it cannot be used to enumerate accounts;
  `ResetPassword(email, code, new_password)` consumes it and **revokes every session** of the
  account — a reset is usually the reaction to a stolen credential, and leaving the thief's
  session alive defeats it.
- [ ] **Link a social account while signed in.** Today `internal/auth/oauth` links an identity
  only as a side effect of `OAuthLogin` when the emails match. The subject asks that a user
  with an account can link Google/Facebook to it, which is an authenticated
  `LinkOAuthAccount(provider, code)` (and `UnlinkOAuthAccount`, refusing to remove the last way
  in when there is no password).
- [x] **`OAuthLoginResponse` has no `email_verified`.** (Field 6, filled by `OAuthLogin`.) `LoginResponse` has one and the client
  uses it to force the verification screen; a provider that does not certify the address leaves
  `email_verified_at` null, so an OAuth client cannot tell whether to ask for a code. One proto
  field, filled in `internal/auth/oauth`.

## 2. V.2.3 Playlist Editor

- [ ] **`MoveSongInPlaylist` does not exist.** Moving tracks is the subject's own example of the
  concurrency problem, so this is the RPC the evaluator will test first. It follows the fixed
  three-step transaction (`BumpPlaylistRevision` → the move → `AppendPlaylistOp`); the op log's
  payload already anticipates a move op (comment in `db/query/playlists.sql`). The request
  carries the client's `base_revision`: a move computed against a stale list is rejected with
  `ABORTED` (or rebased server-side — decide and write down which), never applied blind.
- [ ] **`SetPlaylistEditLicense`** — the licence can only be chosen at creation. Owner-only;
  it rewrites the `editor` tuples like `SetPlaylistVisibility` rewrites `viewer`.
- [ ] **`ListLibraryPlaylists(user_public_id)`** — feeds the app's Playlists tab
  (`PlaylistApi.library` in `features/music/playlist/data/playlist_source.dart` returns an empty
  list until it exists). The caller's library in one response, so the app's pills (All, Mine,
  Shared with me, Friends') filter it locally: the playlists they own, those they are a member
  of, and the **public** playlists owned by their friends; owners blocked in either direction
  left out; `updated_at` desc. Needs `ListObjects` (§6) for anything not owned by the caller, not
  a `SELECT` filtered in Go: that is exactly how a private playlist leaks into a listing
  (`docs/permissions.md` §10).
- [ ] **`SearchPublicPlaylists(query, page_size, page_token)`** — the tab's Public pill
  (`PlaylistApi.publicPlaylists`, empty until then). Public, not deleted, name matched
  case-insensitively; newest first when `query` is empty; `next_page_token` empty on the last
  page. Same blocked-owner rule.
- [ ] **`PlaylistListItemDTO`**, returned by both: the playlist's `public_id`, `name`,
  `song_count`; `owner { public_id, display_name }`; `editor_count` (owner + admins + editors in
  `playlist_members`); `first_song_cover_url` (the album art of the song at the lowest
  `position`, empty for an empty playlist); `relation` — `mine` / `shared` (member, not owner) /
  `friend` (a friend owns it, caller not a member) / `public`, first match wins — and
  `owner_is_friend`, separate so a friend's playlist the caller edits shows under both Shared and
  Friends'. The app's model is `core/models/playlist/library_playlist.dart`.
- [ ] **`ListRecentPlaylists(user_public_id, limit)`** — feeds the app's Home "recent playlists"
  row (`features/music/playlist/data/playlist_source.dart` returns an empty list until it exists).
  First the source playlists of events the caller hosted or joined, most recent event first; then
  topped up with playlists they own or are a member of, by `updated_at`; at most `limit`, no
  duplicates. The ordering is the server's, so the app shows the list as it comes. Same
  `ListObjects` caveat as above for anything not owned by the caller.
- [ ] **`ListPlaylistOpsSince`** as an RPC — the query exists and is the whole reason revisions
  are gapless; without an RPC a reconnecting client has to refetch.
- [ ] `DeletePlaylist`, change a member's role, transfer ownership — `can_delete`,
  `can_manage_members` and `can_transfer_ownership` are in the model with no caller.

## 3. V.2.1 Music Track Vote

- [ ] **Nobody can find anyone else's event.** `GetMusicEvents` returns only events the caller
  hosts (the interceptor overwrites `user_id` with the session's, which closed a leak and removed
  discovery with it). The subject requires that everyone can find a public event and invited
  users can find a private one. Needs `ListObjects(user, can_view, event)` (§6).
  The app's Home carousel (past / live / upcoming) calls `GetMusicEvents`, so it also only shows
  hosted events until this lists the events the caller joined (`event_members`) or was invited to.
- [ ] **No RPC changes an event's `starts_at` / `ends_at`.** `CreateEvent` sets them (validated
  in `eventWindow`, `internal/event/dto.go`) and the app sorts its Events tab by them, but a
  host cannot move an event once created. Events created before that have neither, and the app
  shows them as "No date set".
- [ ] **`MusicEventDTO.source_playlist_id` is the internal int64.** A client can only open a
  playlist by its public UUID: add `source_playlist_public_id`.
- [ ] **Event lifecycle.** `events.status` is neither transitioned nor checked. Needs RPCs (or
  scheduler transitions) for `scheduled → live → paused → ended`, `scheduler.go` wired to them,
  and the check at the PLACEHOLDER in `requireVoteResiduals` (`internal/event/access.go`):
  suggest and vote only in `scheduled`/`live`, control playback only in `live`/`paused`. Decide
  first what `paused` allows. This stays a Go check and not a tuple — status changes on every
  pause, which would be a tuple write per playback action.
- [ ] **`RemoveQueueEntry`** — `queue_entry#can_remove` (the suggester, or the host) has been in
  the model from the start with no RPC.
- [ ] `DeleteEvent` / end-of-event cleanup — `can_delete` has no caller.

## 4. V.2.2 Music Control Delegation

The backend is the most complete of the three services. What remains:

- [ ] **`canControlPlayback` still decides in SQL** (`internal/event/access.go`), the last access
  decision not made by the graph. The rule is an OR across two object types, and the device
  relation depends on the button pressed — which is why the policy table cannot express it:

  ```go
  // PlayNextInEventQueue / SetEventPlayback
  allowed, _ := checker.Check(ctx, authz.CheckRequest{
      Subject: authz.UserRef(caller), Permission: authz.PermEventControlPlayback,
      Object:  authz.Object(authz.TypeEvent, eventPublicID),
  })
  if !allowed && devicePublicID != "" {
      // can_play_pause, can_seek, can_change_song... depending on the action
      allowed, _ = checker.Check(ctx, authz.CheckRequest{
          Subject: authz.UserRef(caller), Permission: permissionFor(action),
          Object:  authz.Object(authz.TypeDevice, devicePublicID),
          Context: map[string]any{
              "current_time":     authz.RequestTime(time.Now()),
              "request_event_id": eventPublicID, // license_active, for an event-scoped grant
          },
      })
  }
  ```

  `PermEventControlPlayback` and the five `PermDevice*` constants do not exist yet; they are
  created with their first caller.

## 5. Realtime

"Real time multi-user playlist" and a live vote queue are the point of two of the three services,
and today everything is pull-only. No RPC streams, `/ws` is an echo server, and the backend
transport abstraction (`internal/transport/`) is commented out and refers to a deleted proto
package.

- [ ] **Pick one path and delete the other.** gRPC server-streams on native (the gateway does not
  carry streams to web) or `/ws` for everyone. Leaving both half-built is the current state.
- [ ] Streaming RPCs: playlist ops (`WatchPlaylist`, resuming from a revision), event queue and
  vote counts (`WatchEventQueue`), playback state (`WatchEventPlayback`) — the last one is what
  makes delegated remote control feel like a remote.
- [ ] **Stream authorization.** `Interceptor.Stream()` denies everything except reflection, on
  purpose. The first streaming RPC needs two things unary calls do not: a check at the
  handshake, and **dropping subscribers who lose the permission mid-stream** — otherwise a
  subscriber who joined while a playlist was public keeps receiving its ops after it goes
  private (`docs/permissions.md` §7, open question 2).
- [ ] **If `/ws` is kept:** it bypasses both interceptors today. Resolve the token at the
  handshake with the same `authn.Authenticator` (query string or subprotocol — a browser cannot
  set headers on a WebSocket), attach the identity to the connection, and re-check on every
  message, because an open connection outlives a permission change. If it is not kept, delete
  the echo handler so it is not a door nobody watches.

## 6. V.6 Securing

- [ ] **Activity logging** — required: every app action logged with platform, device and app
  version. `activity_logs` exists (partitioned, 25 monthly partitions) and nothing writes to it.
  One more unary interceptor chained after the permission one; **denials are the rows worth
  having** (`result_code = 7`). The client must send `x-platform` / `x-device-model` /
  `x-app-version` metadata on every call (§10); `devices.platform/model/app_version` already
  exist for this (`docs/data-model.md` §11).
- [ ] **Brute-force protection** — `login_attempts` exists; nothing under `internal/` reads it.
  Per-account and per-IP backoff on `Login`, the same on `VerifyEmail` and password reset (a
  6-digit code is 10⁶ guesses), plus a coarse rate limit on the HTTP gateway.
- [ ] **`ListObjects`** in `internal/authz` — needed by §2 and §3:

  ```go
  // internal/authz/check.go
  func (c *Client) ListObjects(ctx context.Context, subject string,
      permission Permission, objectType ObjectType) ([]string, error)
  ```

- [ ] **Per-field profile redaction through the graph.** `GetUser` checks `user#can_view_profile`
  and then redacts the seven fields in Go from `user_profiles.*_visibility` (PLACEHOLDER in
  `internal/user/service.go`). Tuples and columns agree today, but they are two sources. One
  `BatchCheck` over `can_view_first_name` … `can_view_preferences`, **not seven `Check`s** — seven
  round-trips on a read path is the kind of cost that gets a check disabled later:

  ```go
  // internal/authz/check.go
  func (c *Client) BatchCheck(ctx context.Context, reqs []CheckRequest) ([]bool, error)
  ```

- [ ] **Threat write-up.** The subject asks to *identify other hazards and explain the practicable
  protections*: session theft (opaque revocable tokens, idle window, TLS), brute force,
  account enumeration, IDOR (public ids + interceptor), injection (sqlc), upload abuse
  (image-service limits), secrets handling. A section in a doc, not code, but it is graded.
- [ ] One SQL round-trip per object named in a request (`internal/interceptor/resolver.go`
  translates public UUID → internal id). Not a correctness issue; the end state is load queries
  keyed on `public_id`, one query at a time. Relevant to §9.

## 7. V.4 API documentation

- [ ] Serve the generated Swagger spec from the backend (and a Swagger UI), so "the API
  documentation" is something an evaluator can open, not a file in `lib/gen/`.
- [ ] `docs/api/*.md` field tables still describe the int64 ids as client input. They should name
  the `*_public_id` fields and mark the int64s as filled by the server.
- [ ] Be ready to justify gRPC + REST gateway and protobuf/JSON — the subject asks for it
  explicitly, and `project-state.md` §6 already has most of the argument.

## 8. V.8 Tests and CI

- [ ] **The Python suite is red: ~100 of 128 fail with 401.** They insert users straight into the
  database and call REST without a token. AuthService is now on the gateway (`7025616`), so the
  remaining fix is an `authed_api` fixture in `tests/conftest.py` that registers, logs in and
  sets `Authorization: Bearer`. This is the only end-to-end coverage the project has; nothing
  else on this list is trustworthy until it is green.
- [ ] **No CI.** `.github/` does not exist. A workflow running `go test -race`, `golangci-lint`,
  `buf lint`, `flutter analyze`, `flutter test`, and the API suite against `docker compose`.
- [ ] Go tests beyond auth/authz: the playlist move/concurrency path at minimum, since it is the
  one the subject singles out.

## 9. V.7 Ramp-up

- [ ] A load-test script (k6, Gatling, ab…) exercising all three services — including concurrent
  votes and concurrent playlist moves, not just reads.
- [ ] A write-up: server characteristics (CPU, RAM, where it ran), the measured number of
  simultaneous users, and where it broke (Postgres connections, OpenFGA latency, the resolver
  round-trip). The subject wants the number justified, not only measured.

## 10. V.5 The mobile app

The architecture is finished and the app is not: only the session and song search reach the
backend. Login is the template for everything below — a source implementing a hand-written
interface, a repository, a store, no navigation inside widgets ([`auth-client.md`](auth-client.md)).

- [ ] **Backend address configurable in the app.** Today it is `--dart-define` at compile time;
  the subject says "configurable on the application for tests". A settings field persisted in
  `shared_preferences`, read before `AppNetwork.connect()`.
- [ ] **Social sign-in in the app** — required by V.5. Wired end to end
  (`auth-client.md`, "Social sign-in"): what is left is registering the three provider apps and
  filling in the client IDs and secrets. Plus the link-account screen (§1).
- [x] **Forgot-password flow** (§1): `pages/forgot_password_page.dart`, email → code → new
  password, then signed in.
- [ ] **Client metadata** on every call: platform, device model, app version (§6). A second
  client interceptor next to `AuthInterceptor`.
- [ ] **Profile**: public / friends-only / private fields, music preferences, avatar.
- [ ] **Friends**: search, requests, accept/decline, block. The Home friends row is done; it links
  to two placeholder pages still to build: the friends list (`/friends`: search, remove, block)
  and a friend's profile (`/users/:id`).
- [ ] **Playlist Editor**: list, create, open, add / move / remove, invite, visibility and licence
  — replacing the hardcoded mock repository — with live updates (§5) and a visible conflict
  path when a move is rejected.
  The Playlists tab (library with its pills and the Public search) is built and waits on
  `ListLibraryPlaylists` / `SearchPublicPlaylists` (§2); it links to the playlist viewer
  (`/playlists/:id`, placeholder). Its "Create playlist" button calls `CreatePlaylist`; until
  `ListLibraryPlaylists` exists the new playlist is only added to the page's in-memory list, so a
  refresh drops it from view (it is still on the server).
- [ ] **Track Vote**: discover/create an event, invite, suggest, vote, live queue; location
  permission (`geolocator`) for `location_time` events.
  The Home carousel is done; the Home playlists row links to the playlist viewer
  (`/playlists/:id`, placeholder). The Events tab is built: Current / Upcoming / Previous pills
  over the user's events (hosted only until §3's discovery item), and "Create event" calls
  `CreateEvent` with the planned times. An event opens one of three placeholders by phase
  (`eventPathFor` in `app_router.dart`, used by the carousel too): the live collaboration
  screen (`/events/:id/live`), the info page (`/events/:id`) or the recap
  (`/events/:id/recap`). The create form leaves out `location_time` (venue, radius, vote
  window: needs a map and `geolocator`) and seeding from a playlist.
- [ ] **Control Delegation**: register this device on first launch, grant/revoke control to
  friends, a remote-control screen.
- [ ] **Audio playback** — there is no player dependency. Deezer's 30-second previews through
  `just_audio` are enough.
- [ ] **The permissions page** (≈1,000 lines of toggles holding local state) wired to the real
  RPCs.
- [x] Remove `frontend/flutter_app/` (dead stub), along with the stale `backend/buf.*` and
  `frontend/app/buf.*` configs; the root `buf.gen.yaml` is the only one.
- [ ] Settle the `chihuahua` / `core/network/websocket` duplication once §5 picks a transport.

## 11. Bonuses — only assessed if §0–§10 are perfect

- [ ] **Multi-platform / responsive web.** The REST client is generated and the conditional-import
  swap exists; what is missing is a web half for each source (auth has none), the broken import
  at `song_source.dart:12` (`song_web_sources.dart` vs `song_web_source.dart`), and using the
  `core/responsive/` layouts on real pages.
- [ ] **Offline mode.** A local store (drift / hive), a queue of pending playlist ops replayed on
  reconnect, `ListPlaylistOpsSince` to catch up, and the revision number as the conflict
  detector — the backend side was designed for this, the client side does not exist.
  Stale data: show the cached revision and when it was fetched.
- [ ] **Free vs. paid subscription.** A tier on the user, a switch-plan RPC, and the Playlist
  Editor gated on it — as an OpenFGA condition or an interceptor check, so it is enforced
  server-side and not only hidden in the UI.
- [ ] **IoT.** Beacon or geofence detection near a public event that surfaces its info. A
  "nearby public events" query plus a local notification is the lighter honest version.
