# The auth client — how the Flutter app holds a session

The client half of authentication. Companion to
[`api/auth-service.md`](api/auth-service.md) (the RPCs themselves) and
[`authz-enforcement.md`](authz-enforcement.md) (what the server does with the
token once it arrives).

Code: `frontend/app/lib/core/network/auth/`, `frontend/app/lib/features/auth/`,
`frontend/app/lib/globals/app_router.dart`.

---

## Three copies of one token

The session exists in three places, and keeping them in step is most of what
this slice does:

| Copy | Where | Lives until |
| --- | --- | --- |
| The authority | `user_sessions` in Postgres | revoked, absolute expiry, or a week idle |
| The persistent copy | secure storage, keys `session_token` and `session_user` | logout, or the server rejects it |
| The hot copy | `SessionCredentials`, in memory | the process ends |

`SessionRepository` is the only writer, and it writes them in that order —
server, then storage, then memory — so the token the interceptor attaches is
never ahead of what survived a restart.

The in-memory copy exists because the alternative is a keychain round trip on
every RPC. It lives in the network layer rather than in the auth feature
because `AppNetwork.connect()` runs before any store exists and the
interceptor needs something to read from the first call onward.

`session_user` holds the signed-in `AuthUser` as JSON — not a secret, but it
is worthless without the token and must disappear with it, so it is kept in
the same store and cleared by the same call.

## The pipeline

The feature follows the app's standard layering, with one deliberate
departure:

```
AuthGrpcSource ──▶ SessionRepository ──▶ SessionStore ──▶ LoginPage / VerifyEmailPage
   (AuthApi)         token + storage      SessionState        router redirect
```

- **Commands** (`features/auth/data/commands/auth_grpc_commands.dart`) — one
  `RpcCallCommand` per RPC, so a `GrpcError` becomes an `AppError` before it
  leaves the source.
- **`AuthGrpcSource`** implements `AuthApi`, a hand-written interface, instead
  of composing a `DomainSource`. `DomainSource` pairs a fetch, a watch and a
  synchronize source for one feature; auth is five unrelated one-shot calls
  and has nothing to watch. The interface is what lets the repository, the
  store and the widget tests run with no channel (`test/auth/fake_auth_api.dart`).
- **`SessionRepository`** owns the three copies above.
- **`SessionStore`** holds `ValueNotifier<SessionState>`, a sealed
  `SignedOut` / `SignedIn` pair. It is a *global* store, built in `main.dart`
  above the router, per the placement rule in `app_router.dart`: every page
  depends on it, so it must outlive any route.

`SessionStore.start()` is awaited before `runApp`, so the router's first
redirect already knows who is signed in — otherwise the app shows the login
page for a frame and then jumps away from it.

## The interceptor, and how a dead session is noticed

`AuthInterceptor` (a grpc-dart `ClientInterceptor`) attaches
`authorization: Bearer <token>` to every unary call except `Register`,
`Login` and `OAuthLogin`. Those three get no header, and their
`UNAUTHENTICATED` means "wrong password", not "dead session", so it is not
reported. They are three of the four RPCs the server's policy table marks
`Public`; the fourth, `Logout`, does carry the header — it is public only so
that logging out with an already-dead session still succeeds, and the handler
reads the token out of the metadata.

In grpc-dart an interceptor belongs to the **client**, not to the channel.
A source that builds its generated client without passing them sends no token
at all, silently. That is why `GrpcService` exposes an `interceptors` list and
`GrpcSource.create` hands it to every source's factory: getting it right is
now the default rather than something each feature remembers.

Nothing polls for expiry. The client knows the absolute `expires_at` and
checks it when restoring, but the idle window slides server-side and is not
knowable here, so **an `UNAUTHENTICATED` answer is the signal**: the
interceptor reports it to `SessionCredentials`, which calls back into
`SessionStore`, which forgets the session and moves to
`SignedOut(expired: true)` — the flag the login page uses to explain why the
user is back there.

The report is guarded by comparing the rejected token to the current one. A
call sent with an old token can land after the user has already signed in
again; signing out the *new* session because of it would be a bug that only
shows up under bad network conditions.

## The router is the only thing that navigates

`authRedirect(SessionState, String location)` is a plain function, so it is
tested without a widget tree (`test/auth/auth_redirect_test.dart`):

| State | Allowed | Everything else redirects to |
| --- | --- | --- |
| `SignedOut` | `/login` | `/login` |
| `SignedIn`, email unverified | `/verify-email` | `/verify-email` |
| `SignedIn`, verified | anything but the two above | `/home-page` |

`createAppRouter` wires it with `refreshListenable: sessionStore.state`, so
logging in, logging out and losing the session all move the user without any
page calling `context.go`. Login, sign-up, logout and code entry therefore
contain no navigation at all — they change the session and let the redirect
follow. Build the router once, after `start()`: rebuilding a `GoRouter` resets
the navigation stack.

**Holding an unverified user on `/verify-email` is a client-side rule.** The
subject (V.1) demands mail validation; the server does not enforce it — an
unverified account can call every other RPC. If a second client ever exists,
it gets to make the same choice on its own.

## Errors

`ErrorMapper.fromGrpc` gained three cases the auth screens need to tell apart:
`INVALID_ARGUMENT` → `InvalidInputError`, `ALREADY_EXISTS` → `ConflictError`,
`FAILED_PRECONDITION` → `PreconditionFailedError`. The first used to map to
`NetworkError`, which is how a rejected password ended up reported as a
connectivity problem.

`ErrorMapper.from` now returns an `AppError` unchanged instead of wrapping it.
The error crosses two mapping points — `RpcCallCommand` maps it, then
`CommandExecutor` maps again on the way out — and the second pass used to turn
every typed error into `UnknownError`.

`authErrorMessage(error, action)` turns the pair into user-facing English. The
server's own messages are never shown: some are French developer strings, and
several are deliberately vague (`Login` will not say whether the email exists),
so only the screen knows enough to say something useful.

Two `FAILED_PRECONDITION` answers are swallowed rather than shown, because in
both the user's goal is already met: verifying an email that another device
verified first, and asking for a code when the account turns out to be
verified. Both end at the same place — mark the local session verified and let
the router move on.

## The dev token

`DEV_SESSION_TOKEN` in `.env` (read at compile time like the rest of
`AppConstants`) is used when nothing is stored, so screens behind the login
wall can be worked on without signing in every run: log in once with `grpcurl`
and paste the token. It is ignored in release builds (`kDebugMode`), carries a
fake account marked verified so the verification page does not block it, and
is never written back to secure storage.

## Tests

`flutter test` now runs 31 cases, 25 of them this slice's, and none need a
backend:

- `test/auth/auth_grpc_source_test.dart` — a real `AuthServiceBase` served on a
  loopback port, so the header, the anonymous exemptions, the status-code
  mapping and the rejection callback are exercised over the wire rather than
  against a mock of the thing under test.
- `test/auth/session_store_test.dart` — restore, login, register, logout,
  verification and expiry against `FakeAuthApi` and a fake secure-storage
  platform.
- `test/auth/auth_redirect_test.dart` — the redirect table above.
- `test/widget_test.dart` — the app boots to `/login` signed out, and an
  unverified login lands on `/verify-email`. (Where a *verified* login lands is
  left to the redirect test: the home page fetches network images, which a
  widget test cannot serve.)

The other six are the pre-existing mocked secure-storage tests. The on-device
keychain test (`integration_test/`) still needs a real device.

## What is not done

- **No web half.** `AuthService` has no REST mapping on the gateway, so there
  is no `auth_web_source.dart` to swap in by conditional import and a web build
  cannot sign in at all. Fixing it on the client is pointless until the server
  registers the service on the gateway (`todo.md` §8).
- **OAuth has no browser step.** Everything from the code onwards is wired
  (`SessionStore.oauthLogin` → `OAuthLoginCommand`, `email_verified`
  included), and the sign-in page shows a button per provider
  (`OAuthButtons`), disabled. What is missing is getting the code: open the
  provider's authorize URL, catch the redirect (e.g. `flutter_web_auth_2`
  plus a callback scheme per platform), then pass a callback to
  `OAuthButtons(onPressed: ...)`. That needs each provider's client id on
  the client and the redirect URI registered with the provider.
- **Streams carry no token.** The interceptor deliberately leaves them
  untouched: the server denies every stream today.
- Only the session is connected. Playlists, events and the permissions page
  are still mock data and local state.
