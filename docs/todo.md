# Music Room — What is left to do

Gap list against the subject (`en.subject.pdf`), checked against the code. Done items are
removed (see git history).

## 4. Control Delegation — the event player

Optional, not needed by the subject:

- [ ] **Drop the `paused` event status**: StartEvent/PauseEvent/ResumeEvent are gone (the host's
  first play makes an event live, pausing is the music's: `SetEventPlayback`), so nothing sets
  `paused` any more. Only seeded or older rows have it, and the backend still handles them
  (`MarkEventLive`, `playbackStateDTO`, the vote/suggest/playback guards). Dropping it means
  migrating those rows and the `event_status` enum, then removing its branches.

- [ ] **Move `canControlPlayback` to OpenFGA** (still SQL): `Check` `event#control_playback`, else
  the speaker device's `can_skip` (Next) / `can_play_pause` / `can_seek`, with `current_time` +
  `request_event_id` context. Fix the `PlayNextInEventQueue` residual (`can_change_song` →
  `can_skip`).
- [ ] **`action` enum on `SetEventPlaybackRequest`** (D4); `position_ms` read only for `SEEK`.
- [ ] **Grants write every capability** (D5): `GrantDeviceControl` sets `can_play_pause`,
  `can_skip`, `can_seek` explicitly. Today the SQL lookup ignores the capability columns, so a
  licence is all or nothing already.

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

- [ ] **Social sign-in**: register the three provider apps, fill client IDs / secrets.

