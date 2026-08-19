# Tuple sync — summary

*One-minute read. The how-to is in [`authz-sync-guide.md`](./authz-sync-guide.md).*

## What this is

Postgres is the source of truth; OpenFGA holds a derived copy of it as relationship
tuples. There is no transaction spanning the two, so keeping them in step is a
delivery problem. This is the machinery that solves it.

## How it works

One **logical change** = one row in `openfga_tuple_outbox`, inserted **inside the same
Postgres transaction as the domain change**. That is the whole trick: it makes
*"a committed change always has a durable tuple intent"* an invariant of the database
rather than a property of the code path. Everything after the commit is best-effort on
top of an intent that cannot be lost.

Delivery is: an inline attempt right after commit (so the graph is current when the
response goes out), then a background worker every 15s for whatever failed. Rows are
deleted on success, so an empty table means the graph is in sync.

## Decisions worth knowing

- **Public UUIDs as object ids**, never the `BIGSERIAL` keys — a check must be answerable
  from the request alone. `devices`, `images` and `event_queue_entries` have no
  `public_id` yet and need one before their tuples can be written.
- **Writes and deletes travel together.** Profile visibility is two wildcard flags where
  neither present means private and *both* present reads as public. Applying a delete and
  its write separately passes through a wrong state, and one order is wrong in the
  permissive direction.
- **Per-object ordering.** The claim query will not hand out a row while an older row for
  the same object is unfinished. Otherwise a failed change can retry *after* a newer one
  and win, leaving the graph stale — and for visibility flags, stale means public.
- **Idempotent by necessity.** OpenFGA rejects a whole batch if one tuple already exists
  (`on_duplicate_writes` is ignored by server v1.18.3). So `Apply` falls back to
  tuple-by-tuple, deletes first, treating "already exists" and "does not exist" as success.

## Status

Live for `Register`: a new account gets 7 tuples (`account_owner`, `anyone`, and the five
visibility flags its `user_profiles` defaults imply). Verified end to end, including
registering with OpenFGA stopped — registration succeeds, and the worker recovers the
tuples when it comes back.

**Not built:** tuple sync for any other mutation (playlists, events, friendships, blocks,
delegation), and the periodic full reconciliation sweep. Delivery is *eventual* — a
`Check` can lag a mutation by the retry backoff.

## Where the code is

| Path | Role |
| --- | --- |
| `authz/model.fga` | the authorization model — the contract |
| `backend/db/schema/00015_openfga_outbox.sql` | the outbox table |
| `backend/internal/authz/` | tuple constructors + the OpenFGA write client |
| `backend/internal/authz/outbox/` | enqueue, inline delivery, worker |
| `backend/internal/user/repository.go` | the one wired call site, as a worked example |
