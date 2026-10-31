# Music Room — What is left to do

Gap list against the subject (`en.subject.pdf`), checked against the code. Done items are
removed (see git history).

## 6. Securing

- [ ] **Threat write-up** (graded): session theft, brute force, enumeration, IDOR, injection,
  upload abuse, secrets.

## 10. Mobile app

- [ ] **Social sign-in**: the Google and 42 client IDs are in `.env.example`; their secrets go in
  the root `.env` only. Facebook is dropped: no Meta developer app could be registered, so the app
  hides its buttons (the server provider is kept).

## Code and docs clean-up (not in the subject)

- [ ] Unused code: `ListPlaylistOpsSince` is never called by the app (it re-reads the whole
  playlist on reconnect), `event_ops` is never written, and the web/REST half (`HttpService`,
  `dio`, `web_socket_channel`) is dead. `HttpService` also builds its URL with the gRPC port.
- [ ] Update the `README.md` with links to new doc and final polish we'd all be happy to show on our GitHub page