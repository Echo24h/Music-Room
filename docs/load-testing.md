# Load testing (V.7 Ramp-up)

The subject asks us to measure how much load the API and the backend can carry. The
measure is the number of simultaneous users on the three services. It must state the
characteristics of the server it ran on, and the number must be coherent with that
server. This document covers how we measure, what we measured, and where it broke.

**Contents.** [What a "user" is](#what-a-user-is) · [The server](#the-server-a-declared-budget) ·
[Method](#method-a-stepped-ramp-and-an-slo) · [Correctness under load](#correctness-under-load) ·
[Running it](#running-it) · [Results](#results) · [Where it breaks](#where-it-breaks) ·
[Limits of the method](#limits-of-the-method)

---

## What a "user" is

One k6 virtual user (VU) is one person with the app open, and it behaves like the app:

| Service | Each VU, every 5 s (the app's poll period) | And sometimes |
|---|---|---|
| Track Vote | `GetEventPlayback` + `ListEventQueue`, like the live event page | votes (40 % of polls), suggests (5 %); the host also advances the queue every ~30 s, one song |
| Playlist Editor | `GetPlaylist`, like the playlist page | adds (6 %), moves (12 %), removes (4 %), all on rows the other members edit too |
| Control Delegation | delegates: `GetEventPlayback`; owner: `ListDeviceControlLicenses` | delegates pause or resume with the owner's device (30 %); the owner grants and then revokes a spare friend, alternating |

The rates live in `loadtest/lib/behaviours.js`. They are guesses at an *engaged* user,
not at an average one: someone at a party voting every few seconds is the case the
server has to survive.

The groups are fixed, so contention is real. Fifty people share an event, ten share a
playlist, and six share a device. Every vote, move and grant competes with the others
in its group for the same rows.

**The headline number comes from `mixed`**, where each step's VUs are split 60 / 30 / 10
between the three services. Each service also has its own scenario, so a single
service's limit can be measured alone.

Two things are deliberately left out of the measured traffic:

- **Logging in.** Each `Login` verifies an Argon2id hash that takes 64 MiB of memory
  (`backend/internal/security/password.go`). A thousand VUs logging in at once would
  measure the hash and need ~64 GB of RAM. So the VUs start with sessions written by
  the seeder, and login throughput is measured on its own (`SCENARIO=login`).
- **Deezer.** Songs come only from the seeded catalogue, which is already in `songs`,
  so no request under load leaves the machine. A Deezer quota is not our server's
  capacity.

## The server: a declared budget

The load test runs on its own compose project, `music-room-lt` (`loadtest/compose.yaml`),
never on the dev stack. Every server-side container gets a CPU and memory cap, and the
**sum of the caps is the server** the number belongs to:

| Container | `small` | `medium` |
|---|---|---|
| backend (Go: gRPC + REST gateway) | 1 vCPU, 512 MB | 2 vCPU, 1 GB |
| postgres (app data) | 0.5 vCPU, 512 MB | 1 vCPU, 1 GB |
| openfga (permission checks) | 0.25 vCPU, 256 MB | 0.5 vCPU, 512 MB |
| openfga-postgres | 0.25 vCPU, 256 MB | 0.5 vCPU, 512 MB |
| redis + image-service (idle under this load) | 0.5 vCPU, 256 MB | 0.5 vCPU, 256 MB |
| **Total** | **≈ 2.5 vCPU, 1.75 GB**: a small VPS | **≈ 4.5 vCPU, 3.25 GB**: an entry-level server |

The server containers are pinned to one half of the machine's cores and k6 to the other
half (`cpuset`), so on a single machine the load generator does not steal the server's
CPU. Each run writes the host CPU model, its core count and RAM, and the caps into
`env.txt`.

We run two budgets to show the number moves with the infrastructure, as the subject
asks: "tens for a Raspberry Pi, thousands for a low-end server".

## Method: a stepped ramp and an SLO

The VUs climb in steps, 25 → 50 → 100 → 200 → 400 → 800 by default. Each step has a
30 s ramp and then a 2 min hold, and every request is tagged with the step it ran in.
A step **holds** when, during its hold, all three of these are true:

- unexpected errors stay under 1 %;
- reads (the 5 s polls) have a p95 under 300 ms;
- writes (the taps) have a p95 under 500 ms.

**Max simultaneous users = the highest step such that it and every step below it held.**

Some answers are part of the protocol, not errors, and do not count against the error
rate. Examples: a vote on a song that just started playing, a move under a row someone
else just removed, a grant of a scope that is already granted. They are counted
separately as `conflicts`. Any 5xx, any 401/403 where none is expected, and any timeout
is an error.

Requests go over REST, through the gateway, rather than over gRPC as the app does. The
gateway path is gateway → gRPC → handler, which is strictly more work than the app's
direct call, so the number is a conservative bound.

## Correctness under load

Speed means little if concurrent writes corrupt data, and V.2 asks for exactly this
guarantee (concurrent edits, concurrent votes). After every run, `loadtest/verify/verify.py`
checks the database:

| Invariant | What it proves |
|---|---|
| playlist `revision` == number of ops, and ops are numbered 1..revision with no gap or repeat | the row lock in `BumpPlaylistRevision` serializes concurrent edits (`docs/data-model.md` §13) |
| playlist `song_count` == rows; no two rows of a playlist at the same position | counters and positions move in the same transaction as the edit |
| queue entry `vote_count` == vote rows; one vote per user per entry | the vote counter and its unique index hold under concurrent votes |
| at most one live control licence per device, grantee and scope | `device_control_licenses_one_live_per_scope` under grant churn |
| revisions gained == playlist edits k6 got a 200 for; votes gained == votes k6 saw accepted | no acknowledged write is lost, and none is applied twice |

## Running it

Docker only. Nothing else is needed on the host.

```bash
make loadtest                                   # mixed, small budget, the full ramp (~15 min)
make loadtest LT_PROFILE=medium
make loadtest SCENARIO=playlist_editor          # one service alone
make loadtest SCENARIO=login STEPS=1,2,4,8,16   # logins per second
make loadtest STEPS=100,200 HOLD=1m             # a quicker look
make loadtest LT_DB_PARAMS='&pool_max_conns=20' # a tuning knob
make loadtest-down                              # stop it, drop its volumes
```

Each run re-seeds the load-test database: the demo world plus `N` (default 1000)
load-test users, with groups, grants and sessions (`backend/cmd/seed/loadtest.go`). It
then snapshots the counters, runs k6 with a live dashboard on http://localhost:5665
while `loadtest/stats.sh` samples `docker stats`, and finally runs the checks above.
Everything lands in `loadtest/results/<date>-<scenario>-<profile>/`:

| File | What |
|---|---|
| `steps.md` | the per-step table and the answer |
| `report.html` | k6's full report: latency over time, per request |
| `verify.txt` | the invariants after the run |
| `docker-stats.csv` | CPU and memory of every container, every 5 s |
| `env.txt` | host, budget, settings, git revision |
| `summary.json` | everything k6 measured |

At the evaluation, `make loadtest-demo` runs on the main stack instead: 100 bots vote in
"Friday Warm-up — Live" while Alex has that event open on the phone, so the queue
reorders on screen with the dashboard next to it.

## Results

> The numbers that count are the ones measured on the evaluation machine, or on an
> x86_64 Linux machine like it, with `env.txt` attached. A first run on a development
> Mac is below; Docker Desktop runs containers in a VM, so it is an indication only.

### First measurements (2026-10-11, development Mac)

Host: Apple M1 Pro, Docker Desktop (Linux VM, 8 CPUs, 9.7 GB). Server containers on cores
0–3, k6 on 4–7. Scenario `mixed` (60 % Track Vote, 30 % Playlist Editor, 10 % Control
Delegation), 1,000 seeded users. Every run passed the correctness checks.

| Run | Budget | Steps | Max users with the SLO held | First step that broke |
|---|---|---|---|---|
| `mixed-small` | small, as declared (OpenFGA 0.25 vCPU) | 25 → 800 | **200** (78 req/s, read p95 60 ms) | 400: 33 % errors, p95 3.3 s |
| `mixed-small-fga075` | small, rebalanced: backend 0.5, OpenFGA 0.75 (same 2 vCPU) | 100 → 600 | **≥ 600**, top step tested (222 req/s, read p95 9 ms) | none reached |
| `mixed-medium` | medium (OpenFGA 0.5 vCPU) | 25 → 800 | **≥ 800**, top step tested (293 req/s, read p95 107 ms) | none reached |
| `mixed-medium`, cold jump | medium, started straight at 200 VUs | 200 → 1000 | **none** | 200: 8 % errors, p95 2 s |

The small budget as first declared (`mixed-small`):

| VUs | req/s | errors | read p95 (ms) | write p95 (ms) | SLO |
|----:|------:|-------:|--------------:|---------------:|:---:|
| 25 | 9.8 | 0.00% | 15 | 79 | held |
| 50 | 19.4 | 0.00% | 15 | 51 | held |
| 100 | 39.2 | 0.00% | 14 | 65 | held |
| 200 | 78.2 | 0.00% | 60 | 95 | held |
| 400 | 90.4 | 32.92% | 3340 | 3695 | BROKE |
| 800 | 165.8 | 79.00% | 2523 | 3373 | BROKE |

Peak CPU per container during each hold, as a share of one core. Under `small` OpenFGA
was capped at 25 % and the backend at 100 %:

| VUs | backend | postgres | openfga | openfga-postgres |
|----:|--------:|---------:|--------:|-----------------:|
| 100 | 11 % | 6 % | 16 % | 7 % |
| 200 | 16 % | 11 % | **25 %** | 9 % |
| 400 | 21 % | 12 % | **27 %** | 10 % |
| 800 | 29 % | 15 % | **27 %** | 14 % |

**Even when overloaded, the data stayed correct.** At 800 VUs with 79 % of requests
failing, every invariant held, and the database's totals matched exactly what k6 saw
succeed (1,215 playlist edits, 3,285 votes). Overload made requests slow or refused, but
none was half-applied.

**Before that, the check found a real bug.** On the first run the invariant
`vote_count == vote rows` failed for one entry: 6 counted, 7 rows. `CastQueueVote` wrote
the vote row unconditionally in a CTE but counted it only if the entry was still
`queued`. So a vote for a song that had just started playing was answered
`accepted=false` *and* stored. It happens without any concurrency (any vote on a
playing song), and the load test exposed it because hosts start songs while hundreds of
people vote. It is fixed in `db/query/events.sql`, with a regression test in
`tests/track_vote/test_vote_on_unqueued_entry.py` that fails on the old query.

## Where it breaks

What to look at when a step breaks, with the suspects we expected before measuring.
Each is confirmed or ruled out with `docker-stats.csv`; the measurements below settle
the first round:

1. **The backend's pgx pool.** `pgxpool.New` keeps its default size, max(4,
   `runtime.NumCPU()`), and `NumCPU` follows the cpuset, not the CPU cap. Every
   authenticated request takes a connection for the session lookup, another for the
   public-id resolution, and one more, asynchronously, for its activity-log row. If the
   backend's CPU is not saturated but latency climbs, the pool is the queue. To test
   it: `LT_DB_PARAMS='&pool_max_conns=20'`.
2. **OpenFGA** (confirmed, see below). Every request runs a `Check` over HTTP, with a
   2 s timeout. Under its 0.25 vCPU cap in `small`, it is the first CPU to saturate.
3. **Postgres writes.** Playlist edits serialize on the playlist's row (by design), so
   ten editors on one playlist queue behind each other. That shows as write p95 rising
   while reads stay flat.
4. **The backend's CPU.** JSON ⇄ protobuf in the gateway, plus TLS-free HTTP.

### What the measurements say

**OpenFGA is the bottleneck, by a wide margin.** Every authenticated request runs at least
one `Check`, so OpenFGA's CPU grows with the request rate. Under the
`small` budget it hit its 0.25 vCPU cap at 200 VUs and stayed pinned, while the backend
never passed 30 % of its core. Past the cap, Checks queue up beyond the backend's 2 s
timeout, and the interceptor denies what it cannot check. That is the 3 s p95 and the
error rate at 400 VUs.

**One rebalancing, inside the same budget, triples the number.** Moving 0.5 vCPU from
the backend (idle) to OpenFGA (saturated) took `small` from 200 to at least 600
simultaneous users, with p95 down from 60 ms to under 10 ms. The total is still 2 vCPU,
so the honest figure for "a 2 vCPU server" is the rebalanced one. The lesson for
deployment: give the permission service a CPU share proportional to traffic, not the
leftover.

**A cold burst is worse than a ramp.** `medium` has twice `small`'s OpenFGA CPU and
held 800 users when ramped up, yet failed every step when hit with 200 users at once
on a freshly started OpenFGA. Once Checks pass the 2 s timeout, the backend gives up on
them but OpenFGA still does the work, so the backlog never drains. People opening the
app together when an event starts is exactly this case. The fixes, in order of cost:

1. more CPU for OpenFGA (above);
2. its check cache (`OPENFGA_CHECK_QUERY_CACHE_ENABLED`). This is a trade-off: a cached
   "allowed" survives a revocation for the cache's TTL, so it needs a deliberate TTL;
3. a shorter Check timeout than the client's patience, plus load shedding, so that
   overload produces fast refusals rather than a growing backlog.

Not yet measured: the knee of the rebalanced `small` and of `medium` (both held the top
step; `N` and `STEPS` need raising past 1,000), and the same runs on the evaluation's
x86_64 machine.

## Limits of the method

- **Polling, not streaming.** No RPC streams yet and `/ws` is an echo, so the app polls
  every 5 s and so do the VUs. Once streaming exists, it needs its own scenario: open
  connections held, and the delay from a write to the other clients.
- **One machine.** On the evaluation machine, k6 and the server share the host, on
  separate cores. A second machine for k6 removes that doubt.
- **REST, not gRPC.** As a bound this is conservative (see Method). k6 can speak gRPC
  through the server's reflection if the exact app path is ever needed.
- **Login is measured apart.** Its limit is memory (64 MiB per concurrent login), so
  under the `small` budget it is a handful of concurrent logins. That is a deliberate
  security trade-off, not a defect to tune away.
