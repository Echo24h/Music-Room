# Music Room — What is left to do

Gap list against the subject (`en.subject.pdf`), checked against the code. Done items are
removed (see git history).

## 6. Securing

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

