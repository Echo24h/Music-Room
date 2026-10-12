# Load testing: how-to

Only Docker is needed. Full method: [`docs/load-testing.md`](../docs/load-testing.md).

## Run

```bash
make loadtest                                   # mixed scenario, small budget, ~15 min
make loadtest LT_PROFILE=medium                 # bigger budget (4 vCPU)
make loadtest SCENARIO=playlist_editor          # also: track_vote, delegation, login
make loadtest STEPS=100,200 HOLD=1m             # shorter ramp
make loadtest LT_FGA_CPUS=0.25 LT_BACKEND_CPUS=1 LT_LABEL=first     # move CPU within a budget
make loadtest FGA_CHECK_CACHE=false LT_LABEL=nocache                 # OpenFGA check cache off
make loadtest-down                              # stop the stack, drop its volumes
```

A run re-seeds its own stack (`music-room-lt`, separate from the dev stack). It ramps up
virtual users while the live dashboard is on http://localhost:5665, then checks the
database stayed consistent.

Output goes to `results/<date>-<scenario>-<profile>/`. Read `steps.md` first: it says
which load steps held and gives the max number of users. `verify.txt` holds the
consistency checks, and `docker-stats.csv` shows which container saturated.

**Eval demo:** `make loadtest-demo` runs on the main stack. 100 bots vote in
"Friday Warm-up — Live" while the phone (:6080) shows that event.

## Tests

```bash
make docker-api-test                                      # full Python API suite, in a container
make docker-api-test PYTEST_ARGS="tests/track_vote -x"    # one folder
```

## Findings (2026-10-11, dev Mac, indicative only)

These runs seeded 20 accounts, not 1,000. A Makefile `N` collision, fixed on
2026-10-12, caused it. Details are in the doc.

| Budget | Max simultaneous users |
|---|---|
| small, 2 vCPU, first split (backend 1, OpenFGA 0.25) | 200 |
| small, 2 vCPU, CPU moved from backend to OpenFGA (now the default) | ≥ 600 (highest step tested) |
| medium, 4 vCPU | ≥ 800 (highest step tested) |

- **OpenFGA is the bottleneck.** It runs a permission check on every request, and it
  hits its CPU cap while the backend stays under 30 %. Giving it more CPU tripled the
  number within the same budget.
- **A sudden burst on a freshly started OpenFGA collapses** (medium hit with 200 users at
  once). Checks time out after 2 s and the backlog never drains.
- **Data stays consistent under overload**, even at 79 % errors: every invariant held.
- **Bug found and fixed:** a vote on a song that was already playing was stored but not
  counted (`CastQueueVote`, `db/query/events.sql`). A regression test is in
  `tests/track_vote/test_vote_on_unqueued_entry.py`.
- **Fixed since (not re-measured):** OpenFGA images pinned, model id pinned at boot,
  SDK retries off and a real connection pool, and OpenFGA's check cache on, with
  revocations taking effect after about 1–2 s. Details and trade-offs:
  [`docs/load-testing.md`](../docs/load-testing.md#why-each-check-cost-more-than-it-should).
- **Next steps:** load shedding for the cold burst, then fewer checks per request. The list
  is in the same doc, under "Next steps".
- **Still to do:** rerun on an x86_64 Linux machine like the eval's, and find the limit of
  the budgets that held their highest step (raise `N` and `STEPS` past 1000).
