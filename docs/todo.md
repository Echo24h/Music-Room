# Music Room — What is left to do

Gap list against the subject (`en.subject.pdf`), checked against the code. Done items are
removed (see git history).

## 4. Control Delegation — the event player

Optional, not needed by the subject:

- [ ] **Move `canControlPlayback` to OpenFGA** (still SQL): `Check` `event#can_control_playback`,
  else the speaker device's `can_control` (one licence, the whole player), with `current_time` +
  `request_event_id` context.
- [ ] **`action` enum on `SetEventPlaybackRequest`** (D4); `position_ms` read only for `SEEK`.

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

