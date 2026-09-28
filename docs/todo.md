# 📝 Music Room — Project TODO List

> ⚠️ **Evaluation Rule:** §11 (Bonuses) will **only** be assessed if the mandatory parts (§0–§10) are 100% complete. Follow the recommended execution order:  
> **`§0` → `§8` → `§2` → `§3` → `§1` → `§5` → `§6` → `§10` → `§9` → `§7` → `§11`**

---

## 0. Hygiene & Build Fixes
*Small items that will instantly fail the evaluation defense if ignored.*

- [ ] **Remove tracked `.env` file**
  - Run: `git rm --cached frontend/app/.env`
  - Ensure root `.gitignore` covers it.
- [ ] **Fix fresh clone build pipeline**
  - Update `Dockerfile` to run `buf generate` + `sqlc generate` during image build (or make `make all` depend on `make generate`).
  - Verify `docker compose up` works directly from a fresh clone without manual generation steps.

---

## 8. Tests & CI Setup
*Must be green first so all subsequent backend/frontend work is verifiable.*

- [ ] **Set up GitHub Actions CI (`.github/workflows/ci.yml`)**
  - Add jobs for: `go test -race`, `golangci-lint`, `buf lint`, `flutter analyze`, `flutter test`.
  - Add step to run API test suite against `docker compose`.
- [ ] **Add Go tests for concurrent playlist operations**
  - Write tests targeting the playlist move/concurrency execution path.

---

## 2. Playlist Editor (V.2.3)

- [x] **Implement `MoveSongInPlaylist` RPC** — fait (branche `feat/playlist`) : renumérote en
  entiers propres plutôt que d'insérer une position fractionnaire (`position` est un `int32`
  exposé au client). Concurrence vérifiée sous charge réelle :
  `tests/playlist_editor/test_concurrency.py::test_concurrent_moves_from_the_same_base_revision_only_one_lands`.
- [x] **Implement `SetPlaylistEditLicense` RPC** — fait (branche `feat/playlist`) : miroir de
  `SetPlaylistVisibility` sur le wildcard `open_edit` (`can_change_license` = owner ou admin,
  pas owner-only comme décrit ici avant implémentation — voir le modèle). Testé :
  `tests/playlist_editor/test_edit_license.py`.
- [x] **Implement `ListPlaylists` RPC** — fait (branche `feat/playlist`) : `authz.Client.ListObjects`
  (nouveau) rend les ids `can_view` (siennes + publiques de tout le monde), Postgres hydrate
  seulement -- pas de `WHERE` reconstruisant la règle. Testé : `tests/playlist_editor/test_list_playlists.py`.
- [x] **Implement `ListPlaylistOpsSince` RPC** — fait (branche `feat/playlist`) : la requête
  SQL existait déjà, il manquait juste la RPC. Testé : `tests/playlist_editor/test_ops.py`.
- [x] **Journaliser `visibility_change`/`license_change`/`member_change`/`ownership_transfer` dans
  `playlist_ops`** — fait (branche `feat/playlist`). Trou découvert après coup : l'enum Postgres
  `playlist_op_type` (00011_playlists) prévoyait déjà `visibility_change`/`license_change`/`member_change`
  depuis le début, jamais branchés côté Go -- `SetPlaylistVisibility`/`SetPlaylistEditLicense`/
  `SetPlaylistMemberRole` ne bumpaient même pas `revision`. Migration `00019_playlist_op_types.sql`
  ajoute `ownership_transfer` (manquant, la RPC n'existait pas quand l'enum a été écrit). Pas de valeur
  `delete` : `playlist_ops` est un flux de fan-out temps réel pour une playlist encore vivante
  (`docs/data-model.md` 9.2), pas un journal d'audit, et un client qui se reconnecte après suppression
  ne peut de toute façon plus résoudre `playlist_public_id` pour lire quoi que ce soit -- voir le
  commentaire de `DeletePlaylist` (`internal/playlist/service.go`). Testé :
  `tests/playlist_editor/test_ops.py::test_journals_visibility_and_license_changes`,
  `::test_journals_member_role_change`, `::test_journals_ownership_transfer`.
- [x] **Implement `RenamePlaylist` RPC** — fait (branche `feat/playlist`). Même trou que ci-dessus :
  `playlist_op_type` avait `rename` depuis le début, mais aucune RPC ne permettait de changer le nom
  d'une playlist après sa création. `can_rename` (owner ou admin, `authz/model.fga`) -- déjà documenté
  dans `docs/permissions.md` sans jamais avoir été implémenté. Journalise `rename` dans `playlist_ops`.
  Testé : `tests/playlist_editor/test_rename.py`.
- [x] **Implement missing playlist lifecycle/permission RPCs** — fait (branche `feat/playlist`).
  - ~~Implement ownership transfers~~ fait (`TransferPlaylistOwnership`, `can_transfer_ownership`,
    owner-only) : l'ancien propriétaire devient `admin` (décision produit — garde la gestion au
    quotidien, perd `can_delete`/`can_transfer_ownership`), le modèle n'imposant rien sur ce point.
    Testé : `tests/playlist_editor/test_transfer_ownership.py`.
  - ~~`DeletePlaylist`~~ fait (branche `feat/playlist`) : soft-delete (`deleted_at`), owner-only
    (`can_delete` n'inclut pas admin). Corrigé au passage : `playlistDTO` (internal/playlist/service.go)
    ne posait jamais `deleted_at`/`created_at`/`updated_at` sur AUCUNE réponse de ce service, alors que
    `docs/api/playlist-service.md` les documentait comme de vrais champs — invisible tant que rien ne
    posait jamais `deleted_at`. Testé : `tests/playlist_editor/test_delete.py`.
  - ~~member role changes~~ fait (branche `feat/playlist`, `SetPlaylistMemberRole`) : `can_manage_members`
    (owner ou admin), jamais vers/depuis `owner` (réservé à `can_transfer_ownership`, désormais couvert
    par `TransferPlaylistOwnership` ci-dessus).
    Testé : `tests/playlist_editor/test_member_roles.py`.

---

## 3. Music Track Vote (V.2.1)

- [x] **Fix event discovery in `GetMusicEvents`** — fait (branche `feat/event`) : `authz.Client.ListObjects`
  (déjà ajouté pour `PlaylistService.ListPlaylists`, réutilisé tel quel) remplace `ListEventsByHost`
  (supprimée, plus aucun appelant). Testé : `tests/track_vote/test_get_music_events.py`.
- [x] **Implement Event Lifecycle State Machine** — fait (branche `feat/event`). 4 RPCs
  (`StartEvent`/`PauseEvent`/`ResumeEvent`/`EndEvent`, `can_change_status` déjà dans
  `authz/model.fga`, jamais branché), chacune sa propre requête compare-and-swap sur le(s)
  statut(s) source légal(aux) (`db/query/events.sql`). Pas de transition `scheduled → ended` :
  annuler un event jamais démarré passe par `DeleteEvent` (todo, item suivant), pas par le
  statut. `EndEvent` légal depuis `live` OU `paused`.
  - ~~Add RPCs/scheduler logic for transitions~~ fait ci-dessus. `PlayNextInEventQueue`
    (`playNext`, `internal/event/playback.go`) promeut aussi `scheduled`/`paused` → `live`
    tout seul en démarrant un morceau (manuellement ou via l'auto-start sur suggestion) --
    c'est le versant automatique du même état, pas une RPC séparée. Bloqué entièrement sur
    `ended` (terminal).
  - ~~Add status checks in `requireVoteResiduals`~~ fait : le placeholder commenté est activé.
    `SetEventPlayback` reçoit sa propre garde `live`/`paused` (contrairement à
    `PlayNextInEventQueue`, elle ne démarre jamais rien elle-même).
  - Testé : `tests/track_vote/test_lifecycle.py`, `tests/track_vote/test_status_residuals.py`.
  - Correctif après coup : `GetEventPlayback.is_paused` ne reflétait pas `PauseEvent`/`EndEvent`
    (restait `false` alors que la session était en pause/terminée, laissant un client extrapoler
    la position indéfiniment). Corrigé en DÉRIVANT `is_paused` à la lecture
    (`playbackStateDTO`, `internal/event/playback.go` : `p.IsPaused OR events.status != 'live'`)
    plutôt qu'en synchronisant `event_playback_states` à l'écriture depuis les 4 RPC ci-dessus --
    plus simple, et structurellement impossible à désynchroniser puisqu'il n'y a rien à
    synchroniser. Documenté en détail : `docs/api/event-service.md` §`is_paused`. Testé :
    `tests/track_vote/test_playback_status_sync.py`.
  - Deuxième correctif, trouvé en auditant la cohérence de la branche : `SetEventPlayback`
    reste légal pendant `events.status = 'paused'` (garde live OU paused), et
    `is_paused=false` dans cet état reprogrammait quand même le minuteur d'auto-advance --
    qui, à son déclenchement, promouvait l'événement de `paused` à `live` tout seul
    (`playNext` -> `MarkEventLive`), défaisant `PauseEvent` sans `ResumeEvent`. Corrigé en
    appliquant la même dérivation `event.Status != Live` à la décision de programmation
    qu'à la réponse. Testé (bug reproduit avant correctif) :
    `tests/track_vote/test_playback_pause_race.py`.
- [x] **Implement `RemoveQueueEntry` RPC** — fait (branche `feat/event`). `queue_entry#can_remove`
  (suggesteur OU host/admin, `authz/model.fga`) déjà défini, jamais branché. Vraie `DELETE` (pas de
  valeur `removed` dans `queue_entry_status`), scopée `status = 'queued'` dans la requête même
  (compare-and-swap : impossible de retirer un morceau déjà lancé). Testé :
  `tests/track_vote/test_remove_queue_entry.py`.
- [x] **Implement `DeleteEvent` RPC** — fait (branche `feat/event`). Soft-delete, host-only
  (`can_delete` n'inclut pas admin, contrairement à `can_change_status`), légal depuis n'importe
  quel statut. Pas de cascade (`deleted_at IS NULL` filtre déjà tout, même raisonnement que
  `PlaylistService.DeletePlaylist`) -- le "end-of-event cleanup" est l'annulation explicite du
  minuteur d'auto-advance en mémoire (`scheduler.go`), qui ne passe pas par Postgres et ne serait
  donc pas couvert par `deleted_at`. `MusicEventDTO.deleted_at` n'existait pas du tout avant ce
  point (contrairement à `PlaylistDTO`, où le champ existait mais n'était jamais posé) -- ajouté
  au proto au passage. Testé : `tests/track_vote/test_delete_event.py`.

---

## 1. User & Authentication (V.1)

*Password reset, OAuth account linking et `email_verified` sur `OAuthLoginResponse` sont faits et
mergés (PR #19 `feat/oauth-linking`) — aucun test pytest E2E dessus cela dit (seulement des tests
Go unitaires), voir §8. Rien d'autre à faire ici tant que §6 (rate-limiting, sur une branche pas
encore mergée) n'est pas réglé.*

---

## 5. Realtime Transport & Sync

- [ ] **Finalize real-time transport architecture**
  - Select either **gRPC server-streaming** OR **WebSockets (`/ws`)**.
  - Remove unused boilerplate/stubs for the discarded path (e.g., delete `/ws` echo handler if using gRPC).
- [ ] **Implement Stream Authorization & Revocation**
  - Add authorization check on stream handshake.
  - Add real-time listener to drop active stream connections if permissions are revoked mid-session.

---

## 6. Securing & Authorization (V.6)

- [x] **Implement Activity Logging** — fait (branche `feat/activity-logging`). Le schéma et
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
    Playlist/Event/User/Delegation) : `tests/generate_activity_logs.py`.
- [ ] **Implement Brute-Force & Rate-Limiting Protections** — partiellement fait, mergé dans
  `dev` depuis (PR #26 `feat/auth-rate-limits`, commit `b7bd65f`, vérifié le 28/09/2026) :
  - ~~Per-account backoff sur `Login`~~ fait -- `login_attempts`, `CountRecentFailures`
    (`internal/auth/login/service.go`, `ErrTooManyAttempts`).
  - ~~Rate limiting sur `VerifyEmail`/reset de mot de passe~~ fait -- pas dans ces services
    eux-mêmes mais dans le composant partagé qu'ils utilisent tous les deux, "purpose-aware"
    (`internal/auth/onetimecode/service.go`, `internal/token/repository.go`).
  - Per-IP backoff : **pas fait** -- rien dans le diff mergé (`ip_address`/`peer.` absents),
    seulement per-compte.
  - Rate limiter global sur la passerelle HTTP : **pas fait** -- le seul changement dans
    `cmd/main.go` câble `loginattempt.Repository` dans `login.NewService`, aucun middleware
    gateway.
- [ ] **Write Security Threat Document**
  - Create documentation covering: session theft protections, brute-force strategies, anti-enumeration, IDOR mitigation, SQL injection safety, upload limits, and secret management.

---

## 4. Music Control Delegation (V.2.2)

- [ ] **Migrate Playback Control Authorization to OpenFGA**
  - Replace SQL check in `internal/event/access.go` with graph-based checks.
  - Define `PermEventControlPlayback` and device permission constants (`PermDevice*`).
  - Wire check logic:
    ```go
    allowed, _ := checker.Check(ctx, authz.CheckRequest{
        Subject: authz.UserRef(caller), Permission: authz.PermEventControlPlayback,
        Object:  authz.Object(authz.TypeEvent, eventPublicID),
    })
    if !allowed && devicePublicID != "" {
        allowed, _ = checker.Check(ctx, authz.CheckRequest{
            Subject: authz.UserRef(caller), Permission: permissionFor(action),
            Object:  authz.Object(authz.TypeDevice, devicePublicID),
            Context: map[string]any{
                "current_time":     authz.RequestTime(time.Now()),
                "request_event_id": eventPublicID,
            },
        })
    }
    ```

---

## 10. Mobile Application (V.5)

- [ ] **Dynamic Backend Address Configuration**
  - Add UI input in settings saved via `shared_preferences` to override backend address before `AppNetwork.connect()`.
- [ ] **Social Sign-In Integration**
  - Integrate native SDKs (`google_sign_in`, `flutter_facebook_auth`) and build UI for social login + account linking screens.
- [ ] **Forgot-Password UI Flow**
  - Build screens for requesting reset codes and submitting new passwords.
- [ ] **Attach Client Metadata Interceptor**
  - Add `ClientMetadataInterceptor` passing `x-platform`, `x-device-model`, and `x-app-version`.
- [ ] **Build Profile Screen**
  - Connect field privacy controls, music preferences, and avatar uploads.
- [ ] **Build Friends Management Screen**
  - Implement user search, request handling (accept/decline), and blocking UI.
- [ ] **Build Playlist Editor Screen**
  - Wire list, create, edit, reorder, invite, and license/visibility controls to real backend RPCs.
  - Implement UI conflict path for rejected track moves and live sync updates.
- [ ] **Build Track Vote Screen**
  - Implement event discovery/creation, track suggestions, voting UI, and live queue updates.
  - Integrate `geolocator` for `location_time` event permissions.
- [ ] **Build Control Delegation & Remote Screen**
  - Implement initial device registration on launch, delegation management UI, and remote control interface.
- [ ] **Integrate Audio Player**
  - Add `just_audio` package to play 30-second Deezer track previews.
- [ ] **Wire Permissions Page**
  - Connect the toggle UI (~1,000 lines) to live backend permission RPCs.
- [ ] **Clean Up Legacy Code**
  - Remove dead directory `frontend/flutter_app/`.
  - Resolve WebSocket implementation duplication in core network packages.

---

## 9. Ramp-Up & Load Testing (V.7)

- [ ] **Develop Load-Test Scripts**
  - Create load testing scenarios (k6, Gatling, or ab) covering concurrent reads, live voting, and simultaneous playlist moves across all services.
- [ ] **Write Ramp-Up Performance Report**
  - Document test server hardware specs (CPU, RAM, OS).
  - Record max sustained concurrent users and detail bottleneck limits (Postgres pool limits, OpenFGA response latency, resolver round-trips).

---

## 7. API Documentation (V.4)

*Fait (branche `update/api-docs`) : Swagger UI servi par le backend
(`/docs/`, `backend/internal/apidocs`) et les 6 fichiers `docs/api/*.md`
réécrits contre le vrai contrat (`*_public_id`, pas les `int64`), vérifiés
contre `policy.go` et testés en direct.*

---

## 11. Bonus Features
*📌 ONLY execute these tasks after every item above is verified and complete.*

- [ ] **Multi-Platform / Responsive Web Support**
  - Implement web sources for auth and fix broken import at `song_source.dart:12`.
  - Apply `core/responsive/` layouts to real application pages.
- [ ] **Offline Mode & Conflict Resolution**
  - Implement local storage engine (`drift` or `hive`) and offline operation queue.
  - Replay ops on reconnect, catch up using `ListPlaylistOpsSince`, and handle conflicts via revisions. Display stale cache indicators in UI.