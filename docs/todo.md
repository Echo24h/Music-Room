# Music Room — What is left to do

Gap list against the subject (`en.subject.pdf`), checked against the code. Done items are
removed (see git history).

## 4. Control Delegation — the event player

- [ ] **No standing grants**: a licence is for one event, never "in every event". Today the
  server still accepts one (`GrantDeviceControl` without `event_public_id`), honours the existing
  ones (`ResolveDeviceControlLicense` matches `event_id IS NULL`), and the seed writes some.
  Require the event, ignore and revoke the standing rows, drop them from the seed, and adapt
  `tests/control_delegation/test_standing_grant.py`.

Optional, not needed by the subject:

- [ ] **A delegate who leaves the event keeps their licence**: the app only offers control to the
  host's friends among the invited people (event settings), but the server does not take a
  licence back when its grantee leaves or is removed from the event. Revoke the event's licences
  of a member on the way out.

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

- [ ] **Backend address configurable in the app** (settings field in `shared_preferences`, read
  before `AppNetwork.connect()`), not only `--dart-define`.
- [ ] **Social sign-in**: register the three provider apps, fill client IDs / secrets.

