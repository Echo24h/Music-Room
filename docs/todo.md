# Music Room — What is left to do

Gap list against the subject (`en.subject.pdf`), checked against the code. Done items are
removed (see git history). Bonuses (§11) are only assessed if §0–§10 are perfect.

Order: §2, §3 (missing RPCs) → §5 (realtime) → §4 → §6 → §10 (app) → §8 → §9 → §7 → bonuses.

§0 Hygiene and §1 User: done.

## Housekeeping

Quick, no design needed.

- [ ] **Unused packages**: `frontend/packages/chihuahua` (not in the app's `pubspec.yaml`, never
  imported) and `frontend/packages/protoc-gen-commands` (called by no Makefile target or
  `buf.gen*.yaml`). Keep them for §5 or delete them — team decision.
- [ ] **Unused helpers** `_applyEvent` / `_applyDetailEvent` in
  `lib/features/music/song/data/song_repository.dart`: wire them in §5 or delete them.

## 4. Control Delegation — the event player

Scope: the shared player exists only inside an event. Local playlist playback (`SongPlayer`,
mini player bar) is client-only and out of the delegation model. The server holds the playback
state, one app (the speaker) plays the sound, every other app is a remote.

Decisions: **D1** one speaker device per event, set when the host first presses play ·
**D2** Previous = `SEEK` to 0 · **D3** the radio starts only when the host presses play ·
**D4** `SetEventPlayback` gets an `action` (`PAUSE` / `RESUME` / `SEEK`) · **D5** a licence is
all or nothing · **D6** transport waits on §5 — until then delegated control cannot be
demonstrated · **D7** no volume RPC.

Backend:

- [ ] **Speaker device**: add `speaker_device_id` (migration; not `controller_device_id`), set it
  on the host's first play (request carries `device_public_id`), return it in `EventPlaybackDTO`.
  Check delegates against that device, not one named in the request.
- [ ] **Move `canControlPlayback` to OpenFGA** (`internal/event/access.go`, still SQL): `Check`
  `event#control_playback`, else the speaker device's `can_skip` (Next) / `can_play_pause` /
  `can_seek`, with `current_time` + `request_event_id` context. Fix the `PlayNextInEventQueue`
  residual (`can_change_song` → `can_skip`).
- [ ] **`action` enum on `SetEventPlaybackRequest`** (D4); `position_ms` read only for `SEEK`.
- [ ] **Grants write every capability** (D5): `GrantDeviceControl` sets `can_play_pause`,
  `can_skip`, `can_seek` explicitly.
- [ ] **`viewer_can_control` for delegates** (host-only today), once the speaker exists.
- [ ] **Stop autostarting** (D3): remove `autoStartIfIdle` from `CreateEvent` (keep auto-advance).

Frontend:

- [ ] **Device registration on first launch**: stable id in secure storage, `RegisterDevice`,
  keep `device_public_id`, sent when the host presses play.
- [ ] **Audio keyed on the speaker device** (`LiveEventStore._showPlayback`: today whoever is in
  control plays the sound).
- [ ] **Grant / revoke screen** from the live event: friend + scope (this event / always), list
  and revoke licences (`ListDeviceControlLicenses`, `RevokeDeviceControl`).

## 5. Realtime

Everything is pull-only: no streaming RPC, `/ws` is an echo server, `internal/transport/` is
dead code.

- [ ] **Pick one path** (gRPC server-streams or `/ws`) and delete the other.
- [ ] **Streams**: `WatchPlaylist` (resume from a revision), `WatchEventQueue`,
  `WatchEventPlayback` (unblocks D6).
- [ ] **Stream authorization**: check at handshake and drop subscribers who lose the permission
  (`docs/permissions.md` §7). If `/ws` is kept, authenticate it (token in query / subprotocol)
  and re-check per message; otherwise delete the echo handler.
- [ ] Then remove the 5 s polls (`LiveEventStore.pollEvery`, `PlaylistEditorStore`) and the
  end-of-song timer.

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
- [ ] **Link a network account** (subject: "once the user has an account […] link their network
  account (Facebook or Google)"). Backend done (`LinkOAuthAccount` / `UnlinkOAuthAccount`,
  `user_oauth_accounts`), app not: nothing calls them outside `lib/gen/`. Missing: an RPC or a
  DTO field listing the linked providers (the screen cannot show linked / not linked without
  it), then a profile / settings screen that runs the browser flow and calls `LinkOAuthAccount`,
  with unlink and its errors (`AlreadyExists`, `FailedPrecondition` on the last sign-in method).
- [ ] **Client metadata** (`x-platform`, `x-device-model`, `x-app-version`) via a second client
  interceptor.
- [ ] **Profile**: field visibility, avatar.
- [ ] **Friends**: cancel a sent request; event members need a public id to link to profiles.
- [ ] **Playlist page**: invite, visibility / licence switches, rename, cover.
- [ ] **Track Vote**: `geolocator` for `location_time` events (votes and suggestions refused
  until then); host actions on event pages (edit, invite, licence); `EventMemberDTO` public id +
  avatar; create form with `location_time` and playlist seeding.
- [ ] **Delegation**: see §4 frontend.
- [ ] **Permissions page** (local-state toggles) wired to the real RPCs.
- [ ] **Show it on Android** (subject: "either for Android or iOS"). The `:6080` phone is the
  Linux build on a virtual screen, not an emulator: an evaluator who only sees it can say "a
  Linux app, not Android". Same Flutter code and gRPC layer, and `make apk`, `make emulator` and
  the manifest (`musicroom://oauth`) exist — demo once on a real Android phone, or on the
  emulator where KVM is available. `make apk` now builds arm64 + x86_64: install it on a real
  phone before the evaluation.
