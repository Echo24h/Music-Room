# Music Room — What is left to do

The gap list against the subject (`en.subject.pdf`), checked against the code rather than
against the other docs. Where [`project-state.md`](project-state.md) or [`api/`](api/README.md)
disagree with this file, this file was checked more recently — both still claim edit-licence
switching exists, and it has no RPC.

Ordering matters more than usual here. The subject is explicit: *"the bonus part will only be
assessed if the mandatory part is PERFECT."* Nothing in §11 is worth an hour until §0–§10 are
closed.

Suggested order: §0 → §8 (green tests, so everything after is verifiable) → §2, §3, §1
(missing RPCs) → §5 (realtime) → §6 → §10 (the app, split across the team) → §9 → §7 →
bonuses.

---

## 0. Hygiene — small, but each one can fail the defence on its own

- [x] **`frontend/app/.env` is tracked by git** (since `c5c8cd1`). It only holds host/port
  today, but the subject says a committed env file is an outright failure, and an evaluator will
  not read its contents before judging. `git rm --cached frontend/app/.env`; the root
  `.gitignore` already covers it once untracked. Fait : plus suivi, `frontend/app/.env.example`
  sert de modèle. Sans `.env`, l'app prend les valeurs par défaut de `app_constants.dart` et
  `make frontend` / `make frontend-linux` s'en passent.
- [x] **A fresh clone does not build.** `backend/gen/` and `backend/db/sqlc/` are gitignored and
  the backend Dockerfile expects them in the build context, so `make all` fails with
  `no required module provides package .../gen/go/music_room/v1`. Either `make all` depends on
  `make generate`, or the Dockerfile runs `buf generate` + `sqlc generate` itself. The second is
  better: the subject requires the project to build from a clone, not from a clone plus a
  remembered step. Fait : `backend/Dockerfile` génère `gen/`, `db/sqlc` et la spec OpenAPI
  lui-même (`buf.gen.backend.yaml`, contexte de build = racine du dépôt, filtré par
  `backend/Dockerfile.dockerignore`). `make` génère toujours aussi sur l'hôte.
- [x] **Two migrations are numbered `00015`.** Fixed since: `backend/db/schema/` now runs
  `00001`→`00019` with no gaps or duplicates.

## 1. V.1 User

- [x] **Password reset** — fait, mergé (PR #19 `feat/oauth-linking`). `RequestPasswordReset(email)`
  sends a single-use code through `user_tokens` (same machinery as email verification) and
  answers the same thing whether the address exists or not, so it cannot be used to enumerate
  accounts; `ResetPassword(email, code, new_password)` consumes it and **revokes every session**
  of the account — a reset is usually the reaction to a stolen credential, and leaving the
  thief's session alive defeats it. Pas de test pytest E2E dessus (seulement des tests Go
  unitaires) -- voir §8.
- [x] **Link a social account while signed in** — fait, mergé (même PR #19). Authenticated
  `LinkOAuthAccount(provider, code)` and `UnlinkOAuthAccount` (refuses to remove the last way in
  when there is no password) exist alongside the `OAuthLogin`-side linking. Même remarque sur
  les tests E2E.
- [x] **`OAuthLoginResponse` has no `email_verified`.** (Field 6, filled by `OAuthLogin`.) `LoginResponse` has one and the client
  uses it to force the verification screen; a provider that does not certify the address leaves
  `email_verified_at` null, so an OAuth client cannot tell whether to ask for a code. One proto
  field, filled in `internal/auth/oauth`.

## 2. V.2.3 Playlist Editor

- [x] **`MoveSongInPlaylist`**, in the three-step transaction (`BumpPlaylistRevision` →
  `MovePlaylistSong` → `AppendPlaylistOp(move_song)`). **Decided: relative, no `base_revision`.**
  The request says "after row Y" (0 = top), which still means the same thing after other
  people's edits elsewhere, so it is applied on a newer list rather than rejected; a revision
  check would refuse every move made while anyone else edits, which on a shared playlist is all
  the time. The only refusal is `NOT_FOUND`, when the row or its anchor has been removed; the app
  then reloads and says so. Positions are `(a + b) * 0.5` (exact in `NUMERIC`; `/ 2` rounds and
  collides after ~65 moves into one gap, `internal/playlist/move_integration_test.go`), so there
  is no rebalancing job. `PlaylistSongDTO.position` is now the row's index (1..n).
- [x] **Duplicates** — the schema allows a song twice, but `AddSongToPlaylist` refused it, and
  checked *before* taking the playlist lock, so two people adding the same song at once both got
  through. The check now runs after `BumpPlaylistRevision`, and `allow_duplicate` skips it: the
  app asks "Song already present in the playlist. Add it still?" on `ALREADY_EXISTS` and resends.
  `AddSongToPlaylist` now answers with the whole list, like Remove and Move.
- [x] **`viewer_can_edit_songs` on `GetPlaylistResponse`**, answered by the same OpenFGA check
  as the interceptor's (`playlist#can_edit_songs`), so the app shows the edit controls only to
  editors.
- [x] **`SetPlaylistEditLicense`** — fait (branche `feat/playlist`) : miroir de
  `SetPlaylistVisibility` sur le wildcard `open_edit` (`can_change_license` = owner ou admin,
  pas owner-only). Testé : `tests/playlist_editor/test_edit_license.py`.
- [x] **`ListLibraryPlaylists(viewer_public_id)`** — fait 2026-10-16, feeds the app's Playlists
  tab (`GET /v1/users/{viewer_public_id}/playlists`). The playlists the caller owns, those they
  are a member of, and the **public** playlists owned by their friends; owners blocked in either
  direction left out; `updated_at` desc. Same authorization as `ListPlaylists`
  (`ListObjects(can_view)`), narrowed to the library by `ListLibraryPlaylists`
  (`db/query/playlists.sql`) and `libraryRelation` (`internal/playlist/service.go`). Returns
  `PlaylistListItemDTO` (below). Tested: `tests/playlist_editor/test_library.py`,
  `TestLibraryRelation`.
- [x] **`SearchPublicPlaylists(query, page_size, page_token)`** — fait 2026-10-16, the tab's
  Public pill (`GET /v1/users/{viewer_public_id}/playlists/public`). Public, not deleted, name
  containing `query` in any case (`strpos` on `lower()`, so `%`/`_` are plain characters), newest
  first; `page_size` 1..100 (30 by default); `page_token` is the next offset, `next_page_token`
  empty on the last page. Same blocked-owner rule. No `ListObjects`: the SQL filter on
  `playlists.visibility` is the authorization (the OpenFGA wildcard is written from it).
  `relation` is `mine` / `shared` / `friend`, else `public`. Tested:
  `tests/playlist_editor/test_search_public.py`.
- [x] **`PlaylistListItemDTO`** — fait (flat `owner_public_id` / `owner_display_name`, no
  nested owner), returned by both: the playlist's `public_id`, `name`,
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
  duplicates. The ordering is the server's, so the app shows the list as it comes. `ListObjects`
  caveat resolved as above.
- [x] **`ListPlaylists`** — fait (branche `feat/playlist`) : toute playlist `can_view` (siennes +
  publiques de tout le monde) -- pas ce que les quatre items ci-dessus demandent (une
  bibliothèque/recherche/accueil paginées et filtrées pour l'app), mais la nouvelle
  `authz.Client.ListObjects` qu'ils réutiliseront tous. Testé :
  `tests/playlist_editor/test_list_playlists.py`.
- [x] **`ListPlaylistOpsSince`** as an RPC — fait (branche `feat/playlist`) : la requête existait
  déjà, il manquait juste la RPC. Testé : `tests/playlist_editor/test_ops.py`. Journalise aussi
  `visibility_change`/`license_change`/`member_change`/`ownership_transfer` désormais (trou
  découvert après coup : l'enum `playlist_op_type` les prévoyait depuis le début, jamais
  branchés). Testé : `tests/playlist_editor/test_ops.py::test_journals_visibility_and_license_changes`,
  `::test_journals_member_role_change`, `::test_journals_ownership_transfer`.
- [x] `DeletePlaylist`, change a member's role, transfer ownership — fait (branche
  `feat/playlist`) :
  - `DeletePlaylist` : soft-delete, owner-only (`can_delete` n'inclut pas admin). Corrigé au
    passage : `playlistDTO` ne posait jamais `deleted_at`/`created_at`/`updated_at`. Testé :
    `tests/playlist_editor/test_delete.py`.
  - `SetPlaylistMemberRole` : `can_manage_members` (owner ou admin), jamais vers/depuis `owner`.
    Testé : `tests/playlist_editor/test_member_roles.py`.
  - `TransferPlaylistOwnership` : owner-only, l'ancien propriétaire devient `admin` (décision
    produit, le modèle n'imposant rien sur ce point). Testé :
    `tests/playlist_editor/test_transfer_ownership.py`.
- [x] **`RenamePlaylist`** — fait (branche `feat/playlist`). Même trou que ci-dessus :
  `playlist_op_type` avait `rename` depuis le début, mais aucune RPC ne permettait de changer le
  nom d'une playlist après sa création. `can_rename` (owner ou admin, déjà documenté dans
  `docs/permissions.md`). Testé : `tests/playlist_editor/test_rename.py`.

## 3. V.2.1 Music Track Vote

- [x] **Nobody can find anyone else's event.** Fixed (branch `feat/event`): `authz.Client.ListObjects`
  (already added for `PlaylistService.ListPlaylists`, reused as-is) replaces `ListEventsByHost`
  (deleted, no caller left). Tested: `tests/track_vote/test_get_music_events.py`.
- [ ] **No RPC changes an event's `starts_at` / `ends_at`.** `CreateEvent` sets them (validated
  in `eventWindow`, `internal/event/dto.go`) and the app sorts its Events tab by them, but a
  host cannot move an event once created. Events created before that have neither, and the app
  shows them as "No date set".
- [ ] **`MusicEventDTO.source_playlist_id` is the internal int64.** A client can only open a
  playlist by its public UUID: add `source_playlist_public_id`.
- [x] **Event lifecycle.** Fixed (branch `feat/event`): 4 RPCs (`StartEvent`/`PauseEvent`/
  `ResumeEvent`/`EndEvent`, `can_change_status` already in `authz/model.fga`, never wired up),
  each its own compare-and-swap query on the legal source status(es) (`db/query/events.sql`). No
  `scheduled → ended` transition: cancelling an event that never started goes through
  `DeleteEvent` (below), not a status change. `EndEvent` legal from `live` OR `paused`.
  `PlayNextInEventQueue` (`playNext`, `internal/event/playback.go`) also promotes
  `scheduled`/`paused` → `live` on its own when it starts a song (manually or via auto-start on
  suggestion) -- the automatic side of the same state machine, not a separate RPC. Entirely
  blocked on `ended` (terminal). The commented-out placeholder in `requireVoteResiduals` is now
  live: `SetEventPlayback` gets its own `live`/`paused` guard (unlike `PlayNextInEventQueue`, it
  never starts anything on its own). Tested: `tests/track_vote/test_lifecycle.py`,
  `tests/track_vote/test_status_residuals.py`.
  - Fix found after the fact: `GetEventPlayback.is_paused` did not reflect `PauseEvent`/`EndEvent`
    (stayed `false` while the session was paused/ended, letting a client extrapolate the position
    forever). Fixed by DERIVING `is_paused` at read time (`playbackStateDTO`,
    `internal/event/playback.go`: `p.IsPaused OR events.status != 'live'`) rather than
    synchronizing `event_playback_states` at write time from the 4 RPCs above -- simpler, and
    structurally impossible to desync since there is nothing left to keep in sync. Documented in
    detail: `docs/api/event-service.md` §`is_paused`. Tested:
    `tests/track_vote/test_playback_status_sync.py`.
  - Second fix, found while auditing the branch's consistency: `SetEventPlayback` stays legal
    during `events.status = 'paused'` (guards live OR paused), and `is_paused=false` in that state
    still rescheduled the auto-advance timer -- which, on firing, promoted the event from `paused`
    to `live` on its own (`playNext` -> `MarkEventLive`), undoing `PauseEvent` without a
    `ResumeEvent`. Fixed by applying the same `event.Status != Live` derivation to the scheduling
    decision as to the response. Tested (bug reproduced before the fix):
    `tests/track_vote/test_playback_pause_race.py`.
- [x] **`RemoveQueueEntry`** — fixed (branch `feat/event`). `queue_entry#can_remove` (the
  suggester OR host/admin, `authz/model.fga`) already defined, never wired up. A real `DELETE`
  (no `removed` value in `queue_entry_status`), scoped to `status = 'queued'` in the query itself
  (compare-and-swap: a song already playing cannot be removed). Tested:
  `tests/track_vote/test_remove_queue_entry.py`.
- [x] `DeleteEvent` / end-of-event cleanup — fixed (branch `feat/event`). Soft-delete, host-only
  (`can_delete` does not extend to admin, unlike `can_change_status`), legal from any status. No
  cascade (`deleted_at IS NULL` already filters everything, same reasoning as
  `PlaylistService.DeletePlaylist`) -- the "end-of-event cleanup" is the explicit cancellation of
  the in-memory auto-advance timer (`scheduler.go`), which does not go through Postgres and so
  would not be covered by `deleted_at` anyway. `MusicEventDTO.deleted_at` did not exist at all
  before this (unlike `PlaylistDTO`, where the field existed but was never set) -- added to the
  proto along the way. Tested: `tests/track_vote/test_delete_event.py`.
- [ ] Optional: **suggest from the event's source playlist.** The app's suggest sheet searches
  all of Deezer. A "from this event's playlist" tab would need `source_playlist_public_id` (above),
  a read of that playlist's songs checked on `event#can_view` rather than `playlist#can_view` (a
  public event seeded from a private playlist must not open the playlist to every guest), and
  seeding in the app's create form. Until the form seeds, app-made events have no playlist; and
  a seeded playlist's songs are already in the queue, so the tab would only bring back the ones
  already played.

## 4. V.2.2 Music Control Delegation — the event player

**Scope (decided 2026-10-03): the player exists only inside an event.** There is no standalone
playback: playing a playlist on your own outside an event would need its own state table, RPCs
and permission path next to the event ones, and the time is not there. A licence is still
granted on a **device**, as the subject requires, and still standing or scoped to one event —
both now only ever take effect when an event plays through that device.
**Since 2026-10-16, a playlist also plays on its own, locally:** tapping a song plays the playlist
from it on this device (`SongPlayer`, `features/music/player/`), shown in a mini player bar above
the tabs and on the playlist page, which opens the full player (seek bar, previous / next). It is
local listening, not a shared state: the server knows nothing about it, so none of the delegation
model below applies to it. Opening a live event pauses it, so only one sound plays at a time.

The model all of this assumes: **the server holds the playback state, one app plays the sound,
every other app is a remote.** A remote never talks to the speaker; it sends a command to the
server, and the speaker picks up the new state on its next read. That is what V.5 asks for
("applications must only be remote control to the back-end") and what `EventPlaybackDTO`
already describes (`position_ms` as of `updated_at`, so a client computes the playhead).

### 4.1 What already works

- `event_playback_states` + `GetEventPlayback` / `PlayNextInEventQueue` / `SetEventPlayback`
  (`internal/event/playback.go`); auto-advance on an in-memory timer (`scheduler.go`); the
  silent radio starts itself when a song becomes available (`autoStartIfIdle`).
- `DelegationService` end to end: register / list devices, grant (friends-only, standing or
  event-scoped), revoke, list a device's licences. Registered on gRPC and the gateway.
- The graph side of delegation: `device#can_play_pause` / `can_skip` / `can_seek` /
  `can_change_song` / `can_set_volume` in `authz/model.fga`, and `Repository.Grant` already
  writes one tuple per capability boolean with the `license_active` condition.
- Songs carry `preview_url` (Deezer 30 s preview) and `duration_seconds` (fixed to 30).

### 4.2 Decisions (2026-10-03)

- **D1 — One speaker per event.** Only the speaker device plays the sound; every other app,
  delegates and the host's other devices included, is a remote. It is the device the host
  first presses play from (D3), recorded on the playback row. A licence therefore means
  "you may drive the event playing through *this* device", which is what makes it per-device
  (V.2.2). Moving the speaker to another device mid-event is out of scope.
- **D2 — Previous restarts the current song.** `SetEventPlayback` with `SEEK` to 0, no new
  RPC. Played entries leave the vote queue, so a real "previous song" would need new state and
  an answer to what it does to vote counts.
- **D3 — The radio starts when the host presses play.** Not on `CreateEvent`, not on
  `SuggestSong`. Nothing plays to an empty room.
- **D4 — `SetEventPlayback` gets an `action` field** (`PAUSE` / `RESUME` / `SEEK`). Under D5
  it no longer picks the permission, but it makes the call say what it means: a resume and a
  seek both carry a position, and the handler should not guess which one it got.
- **D5 — A licence is all or nothing.** Granting control grants every playback button
  (play / pause, next, seek, so Previous too); there is no per-capability choice in the API or
  the UI. The capability booleans and per-capability tuples stay, all written as granted —
  cheaper than a migration that removes them, and it keeps the door open.
- **D6 — Transport: on hold.** The WebSocket work (§5) is being done by someone else; the
  speaker learns of a remote's command through whatever that delivers. The app's repository
  exposes a `Stream` of playback states either way, so the player is built now and plugged in
  later. **Until then, delegated control cannot be demonstrated**: a remote's command reaches
  the server, but the speaker does not hear about it.
- **D7 — Volume: out of scope.** `can_set_volume` keeps its tuple and gets no RPC; the
  speaker's own volume buttons do the job.

### 4.3 Backend work

- [ ] **The speaker device.** No query writes `event_playback_states.controller_device_id`.
  Add `speaker_device_id` (migration) rather than reusing it: `controller_*` pairs with
  `controller_user_id`, which means *who pressed last*, not *where it plays*. Set it when the
  host presses play while nothing is playing (D3; the host's request must then carry its
  `device_public_id`); return its public id in `EventPlaybackDTO`. A delegate's command is then
  checked against **that** device, read from the row — not against a device the request names,
  which today lets a licence on any of the host's devices drive every event.
- [ ] **`canControlPlayback` still decides in SQL** (`internal/event/access.go`), the last access
  decision not made by the graph — and it ignores the capability booleans. Under D5 every
  licence holds all of them, so that is harmless now, but the move to the graph is still owed.
  The rule is an OR across two object types, which is why the policy table cannot express it:

  ```go
  // PlayNextInEventQueue / SetEventPlayback
  allowed, _ := checker.Check(ctx, authz.CheckRequest{
      Subject: authz.UserRef(caller), Permission: authz.PermEventControlPlayback,
      Object:  authz.Object(authz.TypeEvent, eventPublicID),
  })
  if !allowed && speakerDevicePublicID != "" {
      allowed, _ = checker.Check(ctx, authz.CheckRequest{
          Subject: authz.UserRef(caller), Permission: permissionFor(action),
          Object:  authz.Object(authz.TypeDevice, speakerDevicePublicID),
          Context: map[string]any{
              "current_time":     authz.RequestTime(time.Now()),
              "request_event_id": eventPublicID, // license_active, for an event-scoped grant
          },
      })
  }
  ```

  `PermEventControlPlayback` and the `PermDevice*` constants do not exist yet; they are created
  with their first caller. Action → relation: Next → `can_skip` (the policy `Residual` on
  `PlayNextInEventQueue` says `can_change_song`, which is wrong: nobody picks the song in a vote
  queue), `PAUSE` / `RESUME` → `can_play_pause`, `SEEK` → `can_seek`. Under D5 they all answer
  alike; checking the matching one costs the same single `Check` and stays right if D5 changes.
- [ ] **`action` on `SetEventPlaybackRequest`** (D4): proto enum, handler switches on it,
  `position_ms` only read for `SEEK`.
- [ ] **Grants write every playback capability** (D5). `GrantDeviceControl` inserts the column
  defaults today (play / pause + skip, no seek), so a delegate could not seek or restart. Set
  `can_play_pause`, `can_skip`, `can_seek` explicitly in the `INSERT`; `Repository.Grant`
  already turns each into a tuple.
- [x] **`viewer_can_control` on `GetEventPlaybackResponse`** (one bool, D5), so the app shows
  the player only to whoever may press its buttons. **Host-only for now**: filled by
  `canControlPlayback` with device 0. Still to do: answer it for delegates too, once the speaker
  device exists, with the same check as above.
- [ ] **Stop autostarting** (D3). Remove the `autoStartIfIdle` calls from `CreateEvent` and
  `SuggestSong` (`internal/event/queue.go`): today they start the radio and the timer marks a
  seeded queue `played`, 30 s a song, before anyone joins. Keep auto-advance from one song to
  the next once the host has started. Pressing play is also the natural `scheduled → live`
  transition from §3, if that lands.
- [x] **Timers are not re-armed at boot.** Fixed 2026-10-16: `scheduler.go` keeps them in
  memory, so after a backend restart a playing event stayed on its song past the end (30/30)
  until someone pressed Next. `RearmAutoAdvance` (`internal/event/scheduler.go`, called from
  `cmd/main.go`) schedules every live, unpaused event for what is left of its song
  (`ListPlayingEvents`), or advances it at once if the song is already over.
- [x] Optional, §3: `events.status` checked before a playback command (`live` / `paused`). Fait
  avec la state machine (branche `feat/event`): `SetEventPlayback` refuse hors `live`/`paused`
  (`internal/event/playback.go`), `PlayNextInEventQueue`/l'auto-advance refusent sur `ended`
  (manuel, auto-start et minuteur passent tous par le même point).

### 4.4 Frontend work

The live event screen exists (`pages/live_event_page.dart`, at `/events/:id/live`, which a
running event opens). Members see the vote page (`VoteView`): a "Now playing" banner with a
read-only progress bar, then the queue with a ballot button per song (`CastVote`), a search
over the queue that slides in when scrolling up, and counts read again every 5 s (§5). The
person in control
(`viewer_can_control`) can switch between it and the player. **Interim speaker:** the app of
whoever is in control plays the sound. That is the host today, and it is right only while
`viewer_can_control` is host-only. The comment in `LiveEventStore._showPlayback` marks the line
that must become "this device is the event's speaker" when delegates get control. Leaving the
screen stops the music; a player that survives navigation is not planned.
The Player tab is gone: the mini player bar (`MiniPlayerBar`, `song_player_sheet.dart`) replaces
it for playlists.

- [ ] **Device registration on first launch.** Generate a stable id once, keep it in secure
  storage, call `RegisterDevice`, remember the returned `device_public_id`. The host's app
  sends it when pressing play, which is how its device becomes the speaker.
- [x] **Event playback slice**: `LiveEventApi` (`features/event/data/event_source.dart`),
  `LiveEventStore`. State is read on open, taken from each button's answer, and read again
  when the song should have ended (the server advances on its own). D6 replaces that
  end-of-song timer with a subscription.
- [x] **Audio output** — `just_audio`, `JustAudioOutput`
  (`features/event/data/event_audio_output.dart`): loads `preview_url`, seeks to the computed
  playhead, follows pause / resume / song changes. Not yet keyed on the speaker device (above).
- [x] **The player UI**: cover, title / artist, seek bar, restart (D2) / play-pause / next,
  read-only "Up next" with vote counts. The vote page is done too (above). The Player tab is
  replaced by the mini player bar (above).
- [x] **Sound on the demo phone** (`make phone`, the Linux build in noVNC). `just_audio` plays
  through `just_audio_media_kit` (libmpv) on Linux, into a PulseAudio null sink in the container;
  its raw PCM goes to the browser over a WebSocket (`websockify` on :6090) and plays with the Web
  Audio API about 100 ms behind the app (`frontend/phone/sound.js`, injected into `vnc.html`). On
  by default; the Mute button is top right.
- [ ] **Grant / revoke screen**, host-side, from the live event: pick a friend (`GetFriends`)
  and a scope (this event / always) — no capability toggles (D5); list the speaker's licences
  with a revoke action (`ListDeviceControlLicenses`, `RevokeDeviceControl`).
- [x] Remove or repurpose the playlist page's Play / Shuffle buttons (standalone is out): the
  mock page that had them is deleted, and `PlaylistDetailPage` has none.

### 4.5 Still open

- **D6**, above — waiting on the WebSocket work.
- [x] **Expired preview links.** Measured 2026-10-03: a Deezer preview URL is signed for 15
  minutes (`hdnea=exp=` is the fetch time + 900 s), and the seed stores none at all (160 of 197
  songs had no `preview_url`). Fixed 2026-10-16, refetching the track by `deezer_song_id` when it
  is about to play and its link is missing or has less than a minute left:
  - events: the backend, for the current song of every playback answer, and it stores the new
    link (`withFreshPreview`, `internal/event/preview.go`, `SetSongPreviewURL`);
  - playlists: the app, just before `SongPlayer` loads a song, through `GetSong`
    (`SongSearchApi.getSong`), so a long playlist does not go silent after 15 minutes either.
  Tested: `TestPreviewUsable`, `test/music/song_player_test.dart`.

## 5. Realtime

"Real time multi-user playlist" and a live vote queue are the point of two of the three services,
and today everything is pull-only. No RPC streams, `/ws` is an echo server, and the backend
transport abstraction (`internal/transport/`) is commented out and refers to a deleted proto
package.

- [ ] **Pick one path and delete the other.** gRPC server-streams on native (the gateway does not
  carry streams to web) or `/ws` for everyone. Leaving both half-built is the current state.
- [ ] Streaming RPCs: playlist ops (`WatchPlaylist`, resuming from a revision), event queue and
  vote counts (`WatchEventQueue`), playback state (`WatchEventPlayback`) — the last one is what
  makes delegated remote control feel like a remote. The event player (§4, D6) waits on
  this: until the speaker receives playback changes, a delegate's command does not reach it.
- [ ] Optional: **the vote page polls.** Until there is a subscription, `LiveEventStore` reads
  `GetEventPlayback` and `ListEventQueue` every 5 s (`pollEvery`) while the live screen is open,
  so the other guests' votes and the host's pause show up. Once the websocket work lands,
  subscribe to the queue and the playback instead and delete the poll timer (and the
  end-of-song timer, D6).
- [ ] Optional: **the playlist page polls too.** `PlaylistEditorStore` reads `GetPlaylist` every
  5 s while the page is open and drops any answer whose `revision` is older than what it shows.
  `WatchPlaylist` (above) replaces the timer; the revision check stays.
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

- [x] **Activity logging** — fait (branche `feat/activity-logging`). Le schéma et
  `CreateActivityLog` existaient déjà depuis le début, jamais appelés. Ajouté dans
  `Interceptor.Unary` lui-même (`internal/interceptor/activitylog.go`), pas un deuxième
  interceptor chaîné : un refus de `authorize` n'atteint jamais un interceptor placé après
  lui dans une chaîne, donc rien d'autre que `Unary` ne voit tous les résultats. Écriture
  asynchrone (goroutine, best-effort) pour ne jamais ralentir la requête décrite.
  - ~~Add unary interceptor to log requests into `activity_logs`~~ fait ci-dessus.
  - ~~Extract metadata headers~~ fait -- direction vers `metadata` JSONB (pas
    `platform_snapshot`/`app_version_snapshot`, dérivées de `device_id` que rien ne résout
    ici). `cmd/main.go` ajoute un `WithIncomingHeaderMatcher` explicite : grpc-gateway ne
    relaie aucun header custom par défaut, ces trois auraient été silencieusement perdus
    côté REST sans ça.
  - ~~Ensure access denials (`result_code = 7`) are logged~~ fait, avec un correctif trouvé
    en vérifiant en live : l'identité n'était attachée au contexte qu'au tout dernier succès
    de `authorize`, donc un appelant authentifié mais refusé par une `Requirement` se
    loguait avec `user_id = NULL`, indistinguable d'un appel jamais authentifié.
    `authn.NewContext` est désormais posé dès que l'identité est connue, refus compris.
  - `resource_type`/`resource_id` (schéma déjà en place, jamais remplis) : ajoutés après coup,
    demandés en plus de ce que ce point couvrait à l'origine. `primaryResource`
    (`internal/interceptor/activitylog.go`) relit le premier `StampField` qu'une `Requirement`
    a effectivement résolu -- jamais le body brut de la requête, pour ne jamais risquer un mot
    de passe dans un log de sécurité gardé deux ans. Rien pour un appel refusé avant résolution
    (`enforce` vérifie la permission avant de résoudre).
  - Documenté : `docs/authz-enforcement.md` §Activity logging, `docs/permissions.md`.
    Testé : `tests/test_activity_log.py`. Script manuel pour vérifier à l'œil (13 scénarios,
    Playlist/Event/User/Delegation) : `tests/generate_activity_logs.py`. Le client doit encore
    envoyer `x-platform`/`x-device-model`/`x-app-version` sur chaque appel -- côté app Flutter,
    pas commencé.
- [ ] **Brute-force protection** — partiellement fait, mergé (PR #26 `feat/auth-rate-limits`,
  commit `b7bd65f`, vérifié le 04/10/2026) :
  - ~~Per-account backoff on `Login`~~ fait -- `login_attempts`, `CountRecentFailures`
    (`internal/auth/login/service.go`, `ErrTooManyAttempts`).
  - ~~Rate limiting on `VerifyEmail`/password reset codes (a 6-digit code is 10⁶ guesses)~~ fait
    -- pas dans ces services eux-mêmes mais dans le composant partagé "purpose-aware" qu'ils
    utilisent tous les deux (`internal/auth/onetimecode/service.go`, `internal/token/repository.go`).
  - Per-IP backoff : **pas fait** -- rien dans le diff mergé.
  - Coarse rate limit sur la passerelle HTTP : **pas fait** -- le seul changement dans
    `cmd/main.go` câble `loginattempt.Repository` dans `login.NewService`, aucun middleware
    gateway.
- [ ] **Social rate limiting.** Nothing limits `SendFriendRequest`, `RemoveFriend`, `BlockUser`
  or `UnblockUser` today, so a client can loop add → remove → add, or block → unblock → block,
  as fast as it likes. Two layers:
  - a **per-user rate limit** on the four RPCs (N calls per minute, then `RESOURCE_EXHAUSTED`);
  - a **minimum delay per pair**: no new request to someone right after they declined one or
    after an unfriend (days, not seconds), and no unblock within a short window of the block
    (and the reverse), so a block cannot be flapped to re-trigger notifications or wipe state.

  Where the timestamps live: `friend_requests.created_at` / `responded_at` cover send and
  decline, `user_blocks.created_at` covers block. **Unfriend and unblock delete their row**, so
  their time has nowhere to go yet: a Redis key with a TTL per pair (`docs/data-model.md` §5
  already lists what would move there), or `activity_logs` once something writes it (above).
  Checked in the handler, after the interceptor; the app shows the refusal as "try again later".

  `SearchUsers` needs the per-user limit too, for another reason: typing "a", "b", "c"… lists
  every account name in a few dozen calls (20 to 50 per call, no paging). The app already waits
  300 ms between keystrokes, but a script does not.
- [x] **`ListObjects`** in `internal/authz` — fait (branche `feat/playlist`), réutilisé tel quel
  par §3 (`feat/event`). `PlaylistService.ListPlaylists` et `EventService.GetMusicEvents` le
  consomment tous les deux : voir §2/§3.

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

- [x] Serve the generated Swagger spec from the backend (and a Swagger UI), so "the API
  documentation" is something an evaluator can open, not a file in `lib/gen/`. Fait (PR #22
  `update/api-docs`) : servi par le backend (`/docs/`, `backend/internal/apidocs`).
- [x] `docs/api/*.md` field tables still describe the int64 ids as client input. They should name
  the `*_public_id` fields and mark the int64s as filled by the server. Fait (même PR) : les 6
  fichiers réécrits contre le vrai contrat, vérifiés contre `policy.go` et testés en direct.
- [ ] Be ready to justify gRPC + REST gateway and protobuf/JSON — the subject asks for it
  explicitly, and `project-state.md` §6 already has most of the argument.

## 8. V.8 Tests and CI

- [x] **The Python suite is red: ~100 of 128 fail with 401.** Fixed since: `make_user`
  (`tests/conftest.py`) now also issues a real session (`user_sessions` row, token returned
  alongside the id), and `auth_headers(user_id)`/`public_id_of(user_id)` feed every fixture's
  request. 210/210 pass today (`tests/.venv/bin/pytest tests -q`).
- [ ] **No CI.** `.github/` does not exist. A workflow running `go test -race`, `golangci-lint`,
  `buf lint`, `flutter analyze`, `flutter test`, and the API suite against `docker compose`.
- [x] Go tests beyond auth/authz: the playlist move/concurrency path at minimum, since it is the
  one the subject singles out. Covered: `internal/playlist/move_integration_test.go` (real
  Postgres, `make docker-backend-test-integration`) and
  `tests/playlist_editor/test_concurrency.py` (real concurrent HTTP calls).
- [x] Demo data: `make seed` fills the stack with 122 accounts, 48 playlists, 40 events and their
  history, with every OpenFGA tuple (`backend/cmd/seed`). `docs/init_script_doc.md` lists every
  login and resource, and a test fails when it falls out of date.

## 9. V.7 Ramp-up

- [x] A load-test script (k6, Gatling, ab…) exercising all three services — including concurrent
  votes and concurrent playlist moves, not just reads. `make loadtest` (k6, `loadtest/`), with a
  declared CPU/RAM budget and a database consistency check after every run.
- [ ] A write-up: server characteristics (CPU, RAM, where it ran), the measured number of
  simultaneous users, and where it broke (Postgres connections, OpenFGA latency, the resolver
  round-trip). The subject wants the number justified, not only measured.
  Started: [`load-testing.md`](load-testing.md) has the method and first numbers from a dev
  Mac (OpenFGA is the bottleneck). Still to do: the same runs on an x86_64 Linux machine like
  the evaluation's, and the knee of the rebalanced budgets (they held the top step tested).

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
- [ ] **Friends**: search, requests, accept/decline, block. The Home friends row is done, and so is
  **someone's profile** (`/users/:id`, `pages/user_page.dart`). That page is one page for every
  relationship, so any list of people can link to it: Add as friend → "Request sent"
  (disabled) / Accept + Decline / Remove friend (confirmed) / Unblock, and Block (confirmed)
  on every profile but your own; a profile refused with no block of yours reads "isn't
  available" and does not say why. Backend for it: `GetUserRelationship` (answers even once a
  block exists, never discloses a block by the other user) and `RemoveFriend` (also revokes
  device grants, `docs/permissions.md` §11); `Repository.Unblock` no longer lifts a mutual
  block in the graph.
  **The friends page** (`/friends`, `pages/friends_page.dart`, from the Home row's Manage / View
  all) is done too: a search by name (300 ms after typing pauses, as for playlists), then
  received requests (Accept / Decline inline), sent requests, friends, and the people you
  blocked (collapsed, Unblock inline); every row opens the profile. Backend for it:
  `SearchUsers` (display name only, not email; leaves out the caller and blocks in either
  direction; at most 50, no paging), and `FriendRequestDTO.other_user` so a request names who
  it is from. Still open:
  - event members carry no public id, so they cannot link to a profile;
  - **cancelling a sent request**: `docs/permissions.md` §5 lists it, left out on purpose for
    now, so "Request sent" waits for an answer;
  - **music preferences** on the profile: `UserDTO` carries them, `UserProfile` does not map
    them yet;
  - rate limiting and delays between these actions (§6).
- [ ] **Playlist Editor**: list, create, open, add / move / remove, invite, visibility and licence
  — replacing the hardcoded mock repository — with live updates (§5) and a visible conflict
  path when a move is rejected.
  The playlist page is built (`/playlists/:id`, `PlaylistDetailPage`): the songs in order; for
  editors (`viewer_can_edit_songs`) a + that opens the Deezer search sheet shared with the event
  page (`SongSearchSheet`), a drag handle per row and swipe to remove. A song already there is
  marked "In playlist" and asks "Add it still?" before going in twice, including when someone
  else added it since the last read. A move under a row someone removed says so and reloads.
  Polls every 5 s (§5). Still to do: invite, visibility / licence switches, rename, cover. The
  old `/playlist` mock page is deleted, and so is Settings' "My Created Playlists" sample list
  (the Playlists tab's Mine pill is where a user's playlists go).
  The Playlists tab (library with its pills and the Public search) is built and waits on
  `ListLibraryPlaylists` / `SearchPublicPlaylists` (§2); it links to the playlist page. Its "Create playlist" button calls `CreatePlaylist`; until
  `ListLibraryPlaylists` exists the new playlist is only added to the page's in-memory list, so a
  refresh drops it from view (it is still on the server).
- [ ] **Track Vote**: discover/create an event, invite, suggest, vote, live queue; location
  permission (`geolocator`) for `location_time` events.
  The Home carousel is done; the Home playlists row links to the playlist viewer
  (`/playlists/:id`, placeholder). The Events tab is built: Current / Upcoming / Previous pills
  over the user's events (hosted only until §3's discovery item), and "Create event" calls
  `CreateEvent` with the planned times. An event opens one of three screens by phase
  (`eventPathFor` in `app_router.dart`, used by the carousel too), all built:
  - the live screen (`/events/:id/live`): the player for the person in control, the vote page
    for everyone else (and a tab for the person in control). Voting is one upvote per song and
    cannot be taken back (the server has no un-vote). The vote page's + opens a search of all
    of Deezer (`SearchSongs`, `pages/live_event_page.dart` → `suggest_song_sheet.dart`) to
    suggest songs (`SuggestSong`); a suggestion starts with no votes, so only votes move it up,
    and a result already queued or playing is marked instead of offered. A song suggested into
    a silent event starts playing at once (the server's `autoStartIfIdle`, kept on purpose). No
    location is sent, so a `location_time` event refuses every vote and every suggestion until
    `geolocator` is in;
  - the info page of an upcoming event (`/events/:id`, `UpcomingEventPage`): countdown, host,
    guests, songs lined up, all read-only from `GetMusicEvent` / `ListEventMembers` /
    `ListEventQueue`;
  - the recap of a past event (`/events/:id/recap`, `EventRecapPage`): songs played, listening
    time, votes, people who took part, most-voted song and top suggester, and the played list,
    from the `GetEventRecap` RPC.

  Neither info page has host actions (edit, invite, change the licence). `EventMemberDTO`
  carries no public id or avatar, so guests show as initials and do not link to a profile.
  The create form leaves out `location_time` (venue, radius, vote window: needs a map and
  `geolocator`) and seeding from a playlist.
- [ ] **Control Delegation and audio playback** — the event player, broken down in §4.4:
  device registration, the playback slice, `just_audio` on the speaker, the player UI, the
  grant / revoke screen. Event-only; there is no standalone player.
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
