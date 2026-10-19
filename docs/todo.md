# Music Room — What is left to do

Gap list against the subject (`en.subject.pdf`), checked against the code. Done items are
removed (see git history).

## Housekeeping

Quick, no design needed.

- [ ] **Unused packages**: `frontend/packages/chihuahua` (not in the app's `pubspec.yaml`, never
  imported) and `frontend/packages/protoc-gen-commands` (called by no Makefile target or
  `buf.gen*.yaml`). §5 shipped without them: delete them, or keep them — team decision.

## Evaluation machine: Docker only, 5–10 GB of disk

Everything is built there from the repo (no prebuilt images of our code). Measured on a fresh
Docker 29 (docker-in-docker, containerd image store, no `.env`), `make` then `make seed`:
**18.9 GB peak**, 18.5 GB after `make` (2.6 GB of final images + 17.5 GB of build cache),
8 min 35 s. Biggest cache items: `cirruslabs/flutter` ~7.4 GB (Android SDK included), Rust +
`cargo build` ~1.6 GB, the Linux build's apt (clang, cmake, GTK dev) ~1 GB, the phone's apt
(WebKit, Mesa) ~1 GB, buf/protoc-gen built from source ~1 GB. Re-measure after each step, same
protocol.

- [ ] **`make seed` fails with Docker only** (blocking, `make eval` too): it runs `go run` on the
  host's source, which needs `backend/gen` and `db/sqlc`, generated only when buf and sqlc are
  installed (`no required module provides package example.com/music-app/db/sqlc`). Build the
  seeder into the backend image (`backend/Dockerfile`, like the server) and run that binary.
  Also drops the `golang` image and the Go caches from the machine (~1.3 GB).
- [ ] **Phone image without `cirruslabs/flutter`** (`frontend/Dockerfile`, `dart-gen` and
  `linux-build` stages): Ubuntu + the Flutter SDK precached for Linux only. ~5 GB less.
- [ ] **`make` ends with only the final images** (~2.5 GB): build the images one after another,
  not all at once, so the peak is the biggest single build; then `docker builder prune` at the end.

## 4. Control Delegation — the event player

Scope: the shared player exists only inside an event. Local playlist playback (`SongPlayer`,
mini player bar) is client-only and out of the delegation model. The server holds the playback
state, one app (the speaker) plays the sound, every other app is a remote.

Decisions: **D1** one speaker device per event, set when the host first presses play ·
**D2** Previous = `SEEK` to 0 · **D3** the radio starts only when the host presses play ·
**D4** `SetEventPlayback` gets an `action` (`PAUSE` / `RESUME` / `SEEK`) · **D5** a licence is
all or nothing · **D6** delegates see the player move through `WatchEvent` (§5, done) ·
**D7** no volume RPC.

The subject requirement is met (V.2.2: a licence per device, given to friends): the host
delegates from the event player ("Delegate controls", one switch per friend, this event only), a
delegate's licence is checked against the event's speaker device, and only that device plays the
sound. `tests/control_delegation` and the event player tests cover it.

- [x] **Speaker device**: `event_playback_states.speaker_device_id` (00020), claimed by the host's
  first play from the session's device (`claimSpeaker`, `internal/event/access.go`), returned in
  `EventPlaybackDTO.speaker_device_id`. `canControlPlayback` checks delegates against it;
  `device_public_id` in the playback requests is ignored.
- [x] **`viewer_can_control` for delegates**, in GetEventPlayback and every WatchEvent push. An
  event-scoped grant or revoke wakes that event's streams (`delegation.Service.publishEvent`).
- [x] **Audio keyed on the speaker device** (`LiveEventStore._isSpeaker`, `DeviceStore.deviceId`):
  a delegate's phone is a remote, and its banner says where the music plays.
- [x] **Grant / revoke screen** in the event player, for the host (`EventDelegatesStore`,
  `showDelegateControlsSheet`). The top-bar Delegation button and its empty page are gone.

Optional, not needed by the subject:

- [ ] **Move `canControlPlayback` to OpenFGA** (still SQL): `Check` `event#control_playback`, else
  the speaker device's `can_skip` (Next) / `can_play_pause` / `can_seek`, with `current_time` +
  `request_event_id` context. Fix the `PlayNextInEventQueue` residual (`can_change_song` →
  `can_skip`).
- [ ] **`action` enum on `SetEventPlaybackRequest`** (D4); `position_ms` read only for `SEEK`.
- [ ] **Grants write every capability** (D5): `GrantDeviceControl` sets `can_play_pause`,
  `can_skip`, `can_seek` explicitly. Today the SQL lookup ignores the capability columns, so a
  licence is all or nothing already.
- [ ] **Standing grants in the app** ("in every event"): the API has them; the sheet only shows
  one made elsewhere, and revoking one wakes no stream.

## 6. Securing

- [ ] **Brute force**: per-IP backoff and a coarse rate limit on the HTTP gateway (per-account
  login backoff and code rate limits are done).
- [ ] **Social rate limiting**: per-user limit on `SendFriendRequest`, `RemoveFriend`,
  `BlockUser`, `UnblockUser`, `SearchUsers` (`RESOURCE_EXHAUSTED`), plus a minimum delay per pair
  after decline / unfriend / block. Unfriend and unblock delete their row: store the time in
  Redis (TTL) or `activity_logs`.
- [ ] **Profile redaction through the graph**: one `BatchCheck` over `can_view_*` in `GetUser`
  instead of Go redaction from `*_visibility` columns.
- [ ] **Threat write-up** (graded): session theft, brute force, enumeration, IDOR, injection,
  upload abuse, secrets.
- [ ] Minor: one SQL round-trip per object in `internal/interceptor/resolver.go` (relevant to §9).

## 9. Ramp-up

- [ ] **Write-up** in [`load-testing.md`](load-testing.md): rerun on x86_64 Linux like the
  evaluation's, find the knee, justify the simultaneous-user number.

## 10. Mobile app

- [ ] **Backend address configurable in the app** (settings field in `shared_preferences`, read
  before `AppNetwork.connect()`), not only `--dart-define`.
- [ ] **Social sign-in**: register the three provider apps, fill client IDs / secrets.
- [x] **Link a network account** (subject: "once the user has an account […] link their network
  account (Facebook or Google)"). Profile → Linked accounts: `ListOAuthAccounts` (new, with
  `has_password`) + `LinkOAuthAccount` / `UnlinkOAuthAccount`, `LinkedAccountsStore`.
  `docs/auth-client.md` "Linking a provider". Facebook lights up with its client ID like the rest.
- [ ] **Show it on Android** (subject: "either for Android or iOS"). The `:6080` phone is the
  Linux build on a virtual screen, not an emulator: an evaluator who only sees it can say "a
  Linux app, not Android". Same Flutter code and gRPC layer, and `make apk`, `make emulator` and
  the manifest (`musicroom://oauth`) exist — demo once on a real Android phone, or on the
  emulator where KVM is available. `make apk` now builds arm64 + x86_64: install it on a real
  phone before the evaluation.
