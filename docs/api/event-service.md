# `EventService` — V.2.1 Music Track Vote

Implémenté dans `internal/event/*.go` (`queue.go` file de vote, `playback.go`
+ `scheduler.go` "radio", `access.go` visibilité/licence/délégation,
`dto.go` conversions et validation).

> **Authentification et identifiants.** Chaque RPC de ce service exige
> `authorization: Bearer <session_token>` ; sans token c'est `Unauthenticated`
> (401 en REST), et l'autorisation est décidée avant le handler par
> `internal/interceptor` ([`docs/authz-enforcement.md`](../authz-enforcement.md)).
>
> Les objets se nomment par **UUID public** (`*_public_id`), jamais par id
> interne : c'est ce que les chemins REST ci-dessous portent, et ce que le
> client envoie. Le champ `int64` correspondant (`event_id`, `user_id`...)
> existe toujours dans le message proto mais n'est **plus envoyé par le
> client** — il est rempli par le serveur après résolution et vérification du
> `*_public_id`. Un champ qui désigne l'appelant peut être omis : rempli
> depuis la session ; y mettre l'UUID de quelqu'un d'autre est refusé en
> `PermissionDenied`. `PlayNextInEventQueue`/`SetEventPlayback` sont un cas à
> part : l'intercepteur vérifie seulement que l'événement (et le device,
> s'il y en a un) existent, jamais "hôte ou délégation valide" — ce choix
> reste dans le handler (voir ces deux RPC plus bas), parce que c'est un OU
> entre deux types d'objets qu'une seule `Requirement` ne sait pas exprimer.

| RPC | REST | Sujet |
| --- | --- | --- |
| [`CreateEvent`](#createevent) | `POST /v1/events` | Démarre une playlist en direct |
| [`GetMusicEvent`](#getmusicevent) | `GET /v1/events/{public_id}` | Lecture d'un événement |
| [`GetMusicEvents`](#getmusicevents) | `GET /v1/users/{user_public_id}/events` | Tous les événements visibles par l'appelant |
| [`InviteToEvent`](#invitetoevent) | `POST /v1/events/{event_public_id}/members` | Invite à un événement privé |
| [`ListEventMembers`](#listeventmembers) | `GET /v1/events/{event_public_id}/members` | Qui est invité |
| [`SetEventVoteLicense`](#seteventvotelicense) | `PATCH /v1/events/{event_public_id}/vote-license` | Change la licence de vote |
| [`SuggestSong`](#suggestsong) | `POST /v1/events/{event_public_id}/queue` | Ajoute un morceau à la file |
| [`CastVote`](#castvote) | `POST /v1/events/{event_public_id}/queue/{queue_entry_public_id}/vote` | Vote pour un morceau |
| [`ListEventQueue`](#listeventqueue) | `GET /v1/events/{event_public_id}/queue` | File de vote triée |
| [`RemoveQueueEntry`](#removequeueentry) | `DELETE /v1/events/{event_public_id}/queue/{queue_entry_public_id}` | Un-suggère un morceau en attente |
| [`GetEventPlayback`](#geteventplayback) | `GET /v1/events/{event_public_id}/playback` | Radio : ce qui joue |
| [`PlayNextInEventQueue`](#playnextineventqueue) | `POST /v1/events/{event_public_id}/playback/next` | Avance à la file |
| [`SetEventPlayback`](#seteventplayback) | `PATCH /v1/events/{event_public_id}/playback` | Pause/reprise/seek |
| [`StartEvent`](#starteventpauseeventresumeeventendevent) | `POST /v1/events/{event_public_id}/start` | scheduled → live |
| [`PauseEvent`](#starteventpauseeventresumeeventendevent) | `POST /v1/events/{event_public_id}/pause` | live → paused |
| [`ResumeEvent`](#starteventpauseeventresumeeventendevent) | `POST /v1/events/{event_public_id}/resume` | paused → live |
| [`EndEvent`](#starteventpauseeventresumeeventendevent) | `POST /v1/events/{event_public_id}/end` | live/paused → ended |
| [`DeleteEvent`](#deleteevent) | `DELETE /v1/events/{event_public_id}` | Supprime (soft-delete) |

## Types

### `MusicEventDTO`

| Champ | Type | Description |
| --- | --- | --- |
| `id` | `string` *(int64)* | |
| `public_id` | `string` (UUID hex) | |
| `host_id` | `string` *(int64)* | |
| `source_playlist_id` | `string` *(int64)* | `"0"` = pas dérivé d'une playlist. |
| `name` | `string` | |
| `description` | `string` | |
| `visibility` | `string` (`public`\|`private`) | |
| `vote_license` | `string` (`everyone`\|`invited_only`\|`location_time`) | |
| `status` | `string` (`scheduled`\|`live`\|`paused`\|`ended`) | |
| `revision` | `string` *(int64)* | |
| `deleted_at` | `string` *(int64)* | `"0"` = pas supprimé. Posé par [`DeleteEvent`](#deleteevent) ; une fois non-`"0"`, l'événement est inatteignable par toute autre RPC (voir cette section). |
| `created_at` | `string` *(int64)* | |
| `updated_at` | `string` *(int64)* | |
| `starts_at` | `string` *(int64)* | Début prévu, en secondes unix ; `"0"` = non renseigné (événement créé sans horaires). Fixé par `CreateEvent`. |
| `ends_at` | `string` *(int64)* | Fin prévue, en secondes unix ; `"0"` = non renseigné. |

### `EventMemberDTO`

| Champ | Type | Description |
| --- | --- | --- |
| `user_id` | `string` *(int64)* | Id interne ; les clients utilisent `user_public_id`. |
| `user_public_id` | `string` (UUID) | Ouvre son profil (`UserService.GetUser`). |
| `display_name` | `string` | |
| `avatar_storage_key` | `string` | Vide sans photo ; servi sous `/media/`. |
| `role` | `string` (`owner`\|`admin`\|`editor`\|`viewer`) | L'hôte est `owner` ; un invité via `InviteToEvent` est ajouté avec un autre rôle. |
| `joined_at` | `string` *(int64)* | |

### `EventQueueEntryDTO`

| Champ | Type | Description |
| --- | --- | --- |
| `id` | `string` *(int64)* | Id de la ligne de file (pas l'id du morceau). |
| `event_id` | `string` *(int64)* | |
| `vote_count` | `string` *(int64)* | |
| `score_reached_at` | `string` *(int64)* | Timestamp auquel `vote_count` a atteint sa valeur actuelle — sert à départager deux entrées à égalité de votes (la première arrivée à ce score passe devant). |
| `suggested_by_id` | `string` *(int64)* | |
| `viewer_has_voted` | `bool` | Rempli selon le `viewer_id`/`user_id` passé par la requête qui a produit cette liste (pas une propriété intrinsèque de la ligne). |
| `song` | [`SongDTO`](music-provider-service.md#songdto) | |

### `EventPlaybackDTO`

La "station de radio" : ce qui joue actuellement.

| Champ | Type | Description |
| --- | --- | --- |
| `event_id` | `string` *(int64)* | |
| `current_queue_entry_id` | `string` *(int64)* | `"0"` = rien ne joue actuellement. |
| `is_paused` | `bool` | **Dérivé**, pas un miroir brut de `event_playback_states.is_paused` : vrai aussi dès que l'événement n'est pas `live` (`scheduled`/`paused`/`ended`) — voir [§`is_paused`](#is_paused--deux-notions-une-seule-valeur-affichée). |
| `position_ms` | `int32` | Position de lecture **au moment de `updated_at`**, pas en temps réel — voir [§Radio](#radio-qui-joue-en-ce-moment). |
| `controller_user_id` | `string` *(int64)* | `"0"` = personne n'a encore pris le contrôle. |
| `started_at` | `string` *(int64)* | |
| `updated_at` | `string` *(int64)* | |
| `current_song` | [`SongDTO`](music-provider-service.md#songdto) | Présent seulement si `current_queue_entry_id != "0"`. |
| `speaker_device_id` | `string` *(int64)* | L'enceinte : l'appareil du premier play de l'hôte, fixé une fois pour toutes. `"0"` = pas encore. Les délégations sont vérifiées contre lui, et seule l'app de cet appareil joue le son (elle compare avec son `DeviceDTO.id`). |

---

## `CreateEvent`

Démarre une playlist en direct ; si `source_playlist_id` est fourni, la
file de vote est initialisée avec les morceaux de cette playlist. La radio
reste silencieuse jusqu'à ce que l'hôte appuie sur lecture
(`PlayNextInEventQueue`), même avec une file déjà remplie.

**Request** (`CreateEventRequest`)

| Champ | Type | Requis | Description |
| --- | --- | --- | --- |
| `host_public_id` | `string` (UUID) | non | Peut être omis (rempli depuis la session). Devient `owner` dans `event_members`. |
| `name` | `string` | oui | |
| `description` | `string` | non | |
| `visibility` | `string` (`public`\|`private`) | non | Vide → `public`. |
| `vote_license` | `string` (`everyone`\|`invited_only`\|`location_time`) | non | Vide → `everyone`. |
| `source_playlist_public_id` | `string` (UUID) | non | Vide = démarre vide. Sinon, la playlist doit exister **et être visible par l'appelant** (voir Erreurs) ; ses morceaux sont copiés dans la file. |
| `venue_latitude` | `double` | avec `location_time` | Latitude du lieu. |
| `venue_longitude` | `double` | avec `location_time` | Longitude du lieu. |
| `venue_radius_meters` | `int32` | avec `location_time` | Rayon autorisé (distance Haversine). |
| `vote_window_start` | `string` (`HH:MM`) | avec `location_time` | Début du créneau quotidien, heure locale du lieu. |
| `vote_window_end` | `string` (`HH:MM`) | avec `location_time` | Fin du créneau. |
| `vote_window_timezone` | `string` (zone IANA, ex. `Europe/Paris`) | avec `location_time` | |
| `starts_at` | `int64` | non | Début prévu, secondes unix ; `0` = non renseigné. Peut être passé (l'événement commence tout de suite). |
| `ends_at` | `int64` | avec `starts_at` | Fin prévue, secondes unix ; `0` = non renseigné. Après `starts_at` et pas déjà passée. |

**Response** (`CreateEventResponse`)

| Champ | Type | Description |
| --- | --- | --- |
| `event` | `MusicEventDTO` | |
| `queue` | `EventQueueEntryDTO[]` | Vide si `source_playlist_public_id` omis. |
| `playback` | `EventPlaybackDTO` | Toujours absent (`null`) : un événement démarre silencieux. Gardé pour la compatibilité. |

**Erreurs**

| Code | Quand |
| --- | --- |
| `PermissionDenied` | `host_public_id` fourni ne correspond pas à la session. |
| `InvalidArgument` | `name` vide ; `visibility`/`vote_license` hors valeurs listées ; `vote_window_start`/`end` mal formés (pas `HH:MM`) ; `vote_license = location_time` sans **tous** les champs `venue_*`/`vote_window_*` renseignés ensemble (tout ou rien) ; un seul de `starts_at`/`ends_at` fourni, `ends_at <= starts_at`, ou `ends_at` déjà passé. |
| `NotFound` | `source_playlist_public_id` fourni mais inexistant **ou non visible par l'appelant** — c'est délibéré (`policy.go`, `PermPlaylistView`, `NotFound:true`) : sans cette vérification, n'importe qui pourrait copier le contenu d'une playlist privée d'autrui dans un événement public en s'en servant comme source, une fuite qui ne ressemble pas à une lecture. Vérifié : `tests/track_vote/test_creation.py::test_seeding_from_a_playlist_you_cannot_view_is_denied`. |

---

## `GetMusicEvent`

**Request** (`GetMusicEventRequest`)

| Champ | Type | Requis | Description |
| --- | --- | --- | --- |
| `public_id` | `string` (UUID, partie de l'URL) | oui | |
| `viewer_public_id` | `string` (UUID, `?viewer_public_id=`) | non | Doit être l'hôte ou un membre invité si l'événement est privé. Peut être omis (rempli depuis la session). |

**Response** (`GetMusicEventResponse`)

| Champ | Type | Description |
| --- | --- | --- |
| `event` | `MusicEventDTO` | |

**Erreurs**

| Code | Quand |
| --- | --- |
| `PermissionDenied` | `viewer_public_id` fourni ne correspond pas à la session. |
| `NotFound` | Événement inexistant, ou privé et non visible pour le viewer — une seule erreur pour les deux cas. |

---

## `GetMusicEvents`

Tout événement que l'appelant peut voir : les siens (host, admin, editor ou
simple viewer — n'importe quel rôle), plus **tous** les événements publics,
tout hôte confondu. **Self-only** (`policy.go` : `user_public_id` en
`CallerPublicIDField`, aucun `Require` séparé) : on ne peut pas lister ce
qu'un *autre* utilisateur peut voir en changeant l'id dans l'URL, seulement
ce que *soi-même* on peut voir.

Pas de `Requirement` dans `policy.go` : contrairement à `GetMusicEvent` (au
singulier), il n'y a pas un objet unique à vérifier avant le handler.
L'autorisation **est** la requête — `ListObjects(can_view)` côté OpenFGA rend
exactement les ids sur lesquels l'appelant a `can_view`, Postgres hydrate
seulement (même mécanisme que `PlaylistService.ListPlaylists`). Avant ce
fix ([`docs/todo.md`](../todo.md) §3), cette RPC filtrait par `host_id` en
SQL : un événement où l'appelant était seulement invité — jamais hôte —
restait invisible ici alors que `GetMusicEvent` l'aurait laissé passer.

**Request** (`GetMusicEventsRequest`)

| Champ | Type | Description |
| --- | --- | --- |
| `user_public_id` | `string` (UUID, partie de l'URL) | Peut être omis (rempli depuis la session) ; toujours l'appelant, jamais un autre utilisateur. |

**Response** (`GetMusicEventsResponse`)

| Champ | Type | Description |
| --- | --- | --- |
| `events` | `MusicEventDTO[]` | |

**Erreurs**

| Code | Quand |
| --- | --- |
| `PermissionDenied` | `user_public_id` fourni ne correspond pas à la session. |

---

## `InviteToEvent`

Invite un utilisateur à un événement privé pour qu'il puisse le
trouver/suggérer/voter. Hôte seulement ; pas de flux d'acceptation séparé
(comme `PlaylistService.InviteToPlaylist`).

**Request** (`InviteToEventRequest`)

| Champ | Type | Description |
| --- | --- | --- |
| `event_public_id` | `string` (UUID, partie de l'URL) | |
| `inviter_user_public_id` | `string` (UUID) | Doit être l'hôte. Peut être omis (rempli depuis la session). |
| `invitee_user_public_id` | `string` (UUID) | Doit exister. |

**Response** (`InviteToEventResponse`) — vide.

**Erreurs**

| Code | Quand |
| --- | --- |
| `PermissionDenied` | L'appelant n'est pas l'hôte (ou l'événement n'existe pas), **ou** `invitee_user_public_id` n'existe pas — aucune des deux `Requirement` de cette RPC (`policy.go`) ne porte `NotFound:true` : un événement ou un invité inconnu remonte comme un refus, pas comme un 404 (même raisonnement que `PlaylistService.InviteToPlaylist`/`UserService.SendFriendRequest`, vérifié : `tests/track_vote/test_visibility.py::test_invite_a_nonexistent_user_is_denied`). |

---

## `ListEventMembers`

**Request** (`ListEventMembersRequest`)

| Champ | Type | Requis | Description |
| --- | --- | --- | --- |
| `event_public_id` | `string` (UUID, partie de l'URL) | oui | |
| `viewer_public_id` | `string` (UUID, `?viewer_public_id=`) | non | Doit pouvoir voir l'événement. Peut être omis (rempli depuis la session). |

**Response** (`ListEventMembersResponse`)

| Champ | Type | Description |
| --- | --- | --- |
| `members` | `EventMemberDTO[]` | Inclut l'hôte (rôle `owner`). |

**Erreurs**

| Code | Quand |
| --- | --- |
| `PermissionDenied` | `viewer_public_id` fourni ne correspond pas à la session. |
| `NotFound` | Événement inexistant ou non visible pour le viewer. |

---

## `SetEventVoteLicense`

Change la licence de vote (et le lieu/créneau si elle passe à
`location_time`) après création. Hôte seulement.

**Request** (`SetEventVoteLicenseRequest`)

| Champ | Type | Requis | Description |
| --- | --- | --- | --- |
| `event_public_id` | `string` (UUID, partie de l'URL) | oui | |
| `user_public_id` | `string` (UUID) | non | Doit être l'hôte. Peut être omis (rempli depuis la session). |
| `vote_license` | `string` (`everyone`\|`invited_only`\|`location_time`) | oui | |
| `venue_latitude` | `double` | avec `location_time` | |
| `venue_longitude` | `double` | avec `location_time` | |
| `venue_radius_meters` | `int32` | avec `location_time` | |
| `vote_window_start` | `string` (`HH:MM`) | avec `location_time` | |
| `vote_window_end` | `string` (`HH:MM`) | avec `location_time` | |
| `vote_window_timezone` | `string` (zone IANA) | avec `location_time` | |

**Response** (`SetEventVoteLicenseResponse`)

| Champ | Type | Description |
| --- | --- | --- |
| `event` | `MusicEventDTO` | |

**Erreurs**

| Code | Quand |
| --- | --- |
| `InvalidArgument` | Mêmes règles que `CreateEvent` pour `vote_license`/champs `location_time`. |
| `PermissionDenied` | L'appelant n'est pas l'hôte, **ou l'événement n'existe pas** — pas de `NotFound:true` sur cette `Requirement` (`policy.go`), vérifié : `tests/track_vote/test_vote_license.py::test_set_after_creation_is_host_only`. |

---

## `SuggestSong`

Ajoute un morceau à la file de vote. Résout `deezer_song_id` via
`MusicProviderService`, comme `PlaylistService.AddSongToPlaylist`.

**Écart avec le sujet, volontaire et surprenant à première lecture** :
`can_suggest_song` vaut `can_vote` dans le modèle (`authz/model.fga`) — donc
suggérer est gaté par la **licence de vote**, pas seulement par la
visibilité. Sous `location_time`, ça veut dire que même l'hôte doit
suggérer depuis le lieu (voir `suggester_latitude`/`longitude` ci-dessous) :
`tests/track_vote/test_vote_license.py` construit ses events `location_time`
en `everyone` d'abord, suggère, **puis** bascule via
[`SetEventVoteLicense`](#seteventvotelicense) — suggérer directement sous
une fenêtre `location_time` qui exclut l'appelant échouerait aussi.

**Request** (`SuggestSongRequest`)

| Champ | Type | Description |
| --- | --- | --- |
| `event_public_id` | `string` (UUID, partie de l'URL) | |
| `deezer_song_id` | `int64` | Id **Deezer** du morceau. |
| `user_public_id` | `string` (UUID) | Doit pouvoir voter (voir ci-dessus). Peut être omis (rempli depuis la session). |
| `suggester_latitude` | `double` | Lu seulement sous licence `location_time` (le volet créneau horaire, lui, est vérifié par le graphe ; CEL n'a pas de fonctions géospatiales, donc le rayon reste vérifié en Go). |
| `suggester_longitude` | `double` | Idem. |

**Response** (`SuggestSongResponse`)

| Champ | Type | Description |
| --- | --- | --- |
| `event` | `MusicEventDTO` | |
| `queue` | `EventQueueEntryDTO[]` | File complète à jour. |
| `playback` | `EventPlaybackDTO` | Toujours absent (`null`) : une suggestion ne démarre jamais la radio, seul l'hôte le fait (`PlayNextInEventQueue`). Gardé pour la compatibilité. |

**Erreurs**

| Code | Quand |
| --- | --- |
| `InvalidArgument` | `deezer_song_id <= 0`. |
| `PermissionDenied` | L'appelant ne satisfait pas `can_vote` (visibilité, licence de vote, **ou l'événement n'existe pas**) — pas de `NotFound:true` sur cette `Requirement`, contrairement aux lectures (`GetMusicEvent`, `ListEventQueue`...) : vérifié, `tests/track_vote/test_visibility.py::test_private_event_is_hidden_from_non_member`. |
| `FailedPrecondition` | `status` n'est ni `scheduled` ni `live` (`paused` ou `ended`) — pas un tuple, vérifié en Go (`requireVoteResiduals`, `internal/event/access.go`) : le statut change à chaque pause, ce serait une écriture de tuple par action de lecture. Testé : `tests/track_vote/test_status_residuals.py`. |
| `AlreadyExists` | Ce morceau est déjà dans la file. |
| `Internal` | Échec de récupération du morceau depuis Deezer. |

---

## `CastVote`

Vote pour un morceau en attente. Upvote-only et idempotent : voter deux
fois pour la même entrée est un no-op, pas une erreur.

**Request** (`CastVoteRequest`)

| Champ | Type | Description |
| --- | --- | --- |
| `event_public_id` | `string` (UUID, partie de l'URL) | |
| `queue_entry_public_id` | `string` (UUID, partie de l'URL) | |
| `user_public_id` | `string` (UUID) | Doit pouvoir voter (visibilité **et** licence de vote). Peut être omis (rempli depuis la session). |
| `voter_latitude` | `double` | Optionnel — trace d'audit pour les événements `location_time` (pas revérifié après coup, capturé au moment du vote). |
| `voter_longitude` | `double` | Idem. |

**Response** (`CastVoteResponse`)

| Champ | Type | Description |
| --- | --- | --- |
| `accepted` | `bool` | `false` si l'utilisateur avait déjà voté, ou si le morceau n'est plus en file (contrainte `UNIQUE(queue_entry_id, user_id)` + `ON CONFLICT DO NOTHING` — zéro ligne affectée n'est pas une erreur, la file est simplement relue telle quelle). |
| `queue` | `EventQueueEntryDTO[]` | File à jour, que le vote ait été accepté ou non. |

**Erreurs** — deux `Requirement` distinctes (`policy.go`), qui ne se
comportent **pas pareil** sur un id inconnu :

| Code | Quand |
| --- | --- |
| `PermissionDenied` | L'appelant ne satisfait pas `can_vote` (voir [§Licence de vote](#licence-de-vote-v21)), **ou `event_public_id` n'existe pas** — pas de `NotFound:true` sur cette `Requirement`. |
| `NotFound` | `queue_entry_public_id` n'existe pas, ou appartient à un **autre** événement que celui du chemin — cette deuxième `Requirement` (type `queue_entry`) porte bien `NotFound:true` : c'est elle qui empêche une entrée "empruntée" à un autre événement de passer. |
| `FailedPrecondition` | `status` n'est ni `scheduled` ni `live` — même garde que `SuggestSong`. |

---

## `ListEventQueue`

File triée par nombre de votes décroissant, puis par le moment où ce score
a été atteint (`score_reached_at`, départage des égalités dans l'ordre
d'arrivée au score — pas l'ordre de suggestion).

**Request** (`ListEventQueueRequest`)

| Champ | Type | Requis | Description |
| --- | --- | --- | --- |
| `event_public_id` | `string` (UUID, partie de l'URL) | oui | |
| `viewer_public_id` | `string` (UUID, `?viewer_public_id=`) | non | Doit pouvoir voir l'événement ; sert aussi à remplir `viewer_has_voted` sur chaque entrée. Peut être omis (rempli depuis la session). |

**Response** (`ListEventQueueResponse`)

| Champ | Type | Description |
| --- | --- | --- |
| `queue` | `EventQueueEntryDTO[]` | |

**Erreurs**

| Code | Quand |
| --- | --- |
| `PermissionDenied` | `viewer_public_id` fourni ne correspond pas à la session. |
| `NotFound` | Événement inexistant ou non visible pour le viewer. |

---

## `RemoveQueueEntry`

Un-suggère un morceau encore en attente. `queue_entry#can_remove` (le
suggesteur du morceau, **ou** l'hôte/admin de l'événement — `authz/model.fga` :
`suggester or can_manage_queue from parent`) est déjà vérifié par
l'intercepteur, directement sur l'entrée.

Une vraie `DELETE`, pas un statut `removed` (l'enum `queue_entry_status`
n'en a pas) : rien à auditer pour une file de vote en direct, et supprimer
la ligne est ce qui permet à `event_queue_entries_one_active_per_song` de
laisser re-suggérer le même morceau tout de suite.

**Request** (`RemoveQueueEntryRequest`)

| Champ | Type | Requis | Description |
| --- | --- | --- | --- |
| `event_public_id` | `string` (UUID, partie de l'URL) | oui | Résolu pour l'usage du handler (réponse, liste de la file) — aucune permission n'est vérifiée dessus : `can_remove` est asymétrique (suggesteur OU hôte/admin), donc la seule question qui compte porte sur l'entrée elle-même. |
| `queue_entry_public_id` | `string` (UUID, partie de l'URL) | oui | |
| `user_public_id` | `string` (UUID) | non | Peut être omis (rempli depuis la session) ; sert aussi à remplir `viewer_has_voted` sur la file retournée. |

**Response** (`RemoveQueueEntryResponse`)

| Champ | Type | Description |
| --- | --- | --- |
| `event` | `MusicEventDTO` | |
| `queue` | `EventQueueEntryDTO[]` | File à jour, sans l'entrée retirée. |

**Erreurs**

| Code | Quand |
| --- | --- |
| `PermissionDenied` | L'appelant n'est ni le suggesteur ni hôte/admin de cet événement — **pas** de `NotFound:true` sur cette `Requirement` (contrairement à celle de `CastVote`) : `can_remove` est une permission d'écriture, pas de lecture (docs/permissions.md §10), et renvoyer 404 à un membre qui voit déjà cette entrée via `ListEventQueue` serait incohérent. |
| `FailedPrecondition` | L'entrée n'est plus `queued` (déjà `playing` ou `played`) — on ne peut pas retirer un morceau déjà lancé. |

---

## `GetEventPlayback`

La station de radio : ce qui joue actuellement pour cet événement.

**Request** (`GetEventPlaybackRequest`)

| Champ | Type | Requis | Description |
| --- | --- | --- | --- |
| `event_public_id` | `string` (UUID, partie de l'URL) | oui | |
| `viewer_public_id` | `string` (UUID, `?viewer_public_id=`) | non | Doit pouvoir voir l'événement. Peut être omis (rempli depuis la session). |

**Response** (`GetEventPlaybackResponse`)

| Champ | Type | Description |
| --- | --- | --- |
| `playback` | `EventPlaybackDTO` | `current_queue_entry_id = "0"` et `current_song` absent si rien ne joue. |

**Erreurs**

| Code | Quand |
| --- | --- |
| `PermissionDenied` | `viewer_public_id` fourni ne correspond pas à la session. |
| `NotFound` | Événement inexistant ou non visible pour le viewer. |

---

## `PlayNextInEventQueue`

Termine le morceau en cours (s'il y en a un) et lance le morceau le mieux
voté de la file — c'est cette RPC qui fait réellement jouer la playlist en
direct.

**Request** (`PlayNextInEventQueueRequest`)

| Champ | Type | Description |
| --- | --- | --- |
| `event_public_id` | `string` (UUID, partie de l'URL) | |
| `user_public_id` | `string` (UUID) | Devient le nouveau `controller_user_id`. Peut être omis (rempli depuis la session). |
| `device_public_id` | `string` (UUID) | **Ignoré** : un délégué est vérifié contre l'enceinte de l'événement (`speaker_device_id`), pas contre un appareil qu'il nomme. Gardé pour la compatibilité. |

**Response** (`PlayNextInEventQueueResponse`)

| Champ | Type | Description |
| --- | --- | --- |
| `playback` | `EventPlaybackDTO` | |
| `queue` | `EventQueueEntryDTO[]` | Le morceau qui vient de démarrer n'y figure plus (il quitte la file dès qu'il joue). |

**Erreurs** — cette RPC est le seul cas du service où l'intercepteur ne
vérifie **qu'une existence**, pas une permission complète :
`event#can_control_playback` OU `device#can_change_song` est un OU entre
deux types d'objets qu'une seule `Requirement` ne sait pas exprimer, donc ce
choix reste dans le handler (`policy.go`, Residual documenté).

| Code | Quand |
| --- | --- |
| `NotFound` | `event_public_id` n'existe pas (vérifié par l'intercepteur, simple résolution). |
| `PermissionDenied` | L'appelant n'est ni l'hôte ni porteur d'une délégation valide (pour cet événement, ou permanente) sur l'**enceinte** de l'événement — décidé par le **handler**, après la vérification d'existence ci-dessus. Sans enceinte (l'hôte n'a jamais appuyé sur lecture), seul l'hôte passe. |
| `FailedPrecondition` | `status = 'ended'` (terminal, rien ne peut plus avancer), **ou** la file de vote est vide — rien à jouer. |

La file avance aussi **automatiquement** : un minuteur serveur
(`scheduler.go`) déclenche cette même logique à la fin de chaque morceau.

**L'enceinte** (V.2.2, `docs/todo.md` §4 D1) : quand l'**hôte** appelle cette
RPC ou `SetEventPlayback` et que l'événement n'a pas encore d'enceinte,
l'appareil de sa session (lié par `RegisterDevice`) le devient, avant
l'action — la réponse porte donc déjà `speaker_device_id`. Jamais déplacée
ensuite : l'hôte qui appuie depuis un deuxième appareil pilote l'enceinte, il
ne la déplace pas, et une délégation sur la première garde son sens. Un
délégué ne la prend jamais, ni le minuteur.

**Fait aussi partie du [state machine](#lifecycle-scheduled--live--paused--ended)** :
démarrer effectivement un morceau — manuellement ici, ou par le minuteur
d'auto-advance — promeut
`scheduled`/`paused` vers `live` tout seul, sans qu'un appel séparé à
[`StartEvent`](#starteventpauseeventresumeeventendevent) soit nécessaire
(testé : `tests/track_vote/test_status_residuals.py::test_first_play_promotes_scheduled_to_live`).

---

## `SetEventPlayback`

Pause, reprend ou déplace la lecture du morceau courant. Pas de doublon
avec [`PauseEvent`/`ResumeEvent`](#starteventpauseeventresumeeventendevent) :
granularité différente (le morceau, pas la session) — voir
[§`is_paused`](#is_paused--deux-notions-une-seule-valeur-affichée).

**Request** (`SetEventPlaybackRequest`)

| Champ | Type | Description |
| --- | --- | --- |
| `event_public_id` | `string` (UUID, partie de l'URL) | |
| `user_public_id` | `string` (UUID) | Même garde que `PlayNextInEventQueue`. Peut être omis (rempli depuis la session). |
| `is_paused` | `bool` | |
| `position_ms` | `int32` | Nouvelle position de lecture (seek). |
| `device_public_id` | `string` (UUID) | Ignoré, comme pour `PlayNextInEventQueue`. |

**Response** (`SetEventPlaybackResponse`)

| Champ | Type | Description |
| --- | --- | --- |
| `playback` | `EventPlaybackDTO` | |

**Erreurs** — même répartition existence/permission que [`PlayNextInEventQueue`](#playnextineventqueue) :

| Code | Quand |
| --- | --- |
| `NotFound` | `event_public_id` n'existe pas. |
| `PermissionDenied` | Même garde que `PlayNextInEventQueue`, décidée par le handler. |
| `FailedPrecondition` | `status` n'est ni `live` ni `paused` — contrairement à `PlayNextInEventQueue`, cette RPC ne démarre jamais rien elle-même : rien à mettre en pause ou repositionner sur un événement jamais démarré (`scheduled`) ou terminé (`ended`). |

---

## `StartEvent`/`PauseEvent`/`ResumeEvent`/`EndEvent`

Lifecycle : `scheduled -> live -> paused <-> live -> ended`, `ended`
terminal (`docs/permissions.md` §13). `can_change_status` (hôte ou admin)
est déjà vérifié par l'intercepteur ; chaque requête SQL
(`db/query/events.sql`) est son propre compare-and-swap sur le ou les
statuts source légaux — c'est elle qui décide si CETTE transition précise
est permise, pas une `Requirement`.

Pas de transition `scheduled -> ended` : annuler un événement qui n'a
jamais démarré, c'est [`DeleteEvent`](#deleteevent), pas une transition de
statut — `ended` signifie "une session live qui s'est terminée", pas
"annulée avant même d'avoir commencé".

`EndEvent` est légal depuis `live` **ou** `paused` (pas besoin de repasser
par `ResumeEvent` avant de terminer).

Démarrer effectivement un morceau (voir
[`PlayNextInEventQueue`](#playnextineventqueue)) promeut aussi
`scheduled`/`paused` vers `live` de son côté — c'est le versant automatique
du même état, pas une RPC séparée.

Ces quatre RPC ne touchent **jamais** `event_playback_states` — pas de
doublon avec [`SetEventPlayback`](#seteventplayback), voir
[§`is_paused`](#is_paused--deux-notions-une-seule-valeur-affichée) pour
l'explication complète de pourquoi les deux se combinent sans jamais avoir
besoin d'être synchronisés.

**Request** (`StartEventRequest`/`PauseEventRequest`/`ResumeEventRequest`/`EndEventRequest`, identiques)

| Champ | Type | Description |
| --- | --- | --- |
| `event_public_id` | `string` (UUID, partie de l'URL) | |

**Response** (`*EventResponse`, identiques)

| Champ | Type | Description |
| --- | --- | --- |
| `event` | `MusicEventDTO` | |

**Erreurs**

| Code | Quand |
| --- | --- |
| `PermissionDenied` | L'appelant n'est ni l'hôte ni admin de cet événement, **ou** l'événement n'existe pas. |
| `FailedPrecondition` | L'événement n'est pas dans le statut source requis (`scheduled` pour `StartEvent`, `live` pour `PauseEvent`, `paused` pour `ResumeEvent`, `live` ou `paused` pour `EndEvent`). |

---

## `DeleteEvent`

Soft-delete (`deleted_at`). **Hôte seulement** : `can_delete` n'inclut pas
`admin`, contrairement à `can_change_status` — un admin gère la lecture et
les transitions au quotidien mais ne peut pas faire disparaître
l'événement.

**Légal depuis n'importe quel statut** — `scheduled`, `live`, `paused` ou
même `ended` — contrairement à `StartEvent`/`PauseEvent`/`ResumeEvent`/`EndEvent` :
`docs/permissions.md` §13 ne pose aucune restriction sur `can_delete`.

Pas de cascade : aucune ligne `event_queue_entries`/`event_members`/`event_ops`
n'est touchée, et aucune tuple OpenFGA n'est retirée — `deleted_at IS NULL`
filtre déjà toute lecture **et** toute résolution d'UUID public
(`GetEventIDByPublicID`), donc l'événement devient inatteignable par
**toutes** les autres RPC dès ce commit (même raisonnement que
`PlaylistService.DeletePlaylist`). La seule chose qui ne passe PAS par une
requête Postgres — le minuteur d'auto-advance en mémoire (`scheduler.go`,
[§Radio](#radio-qui-joue-en-ce-moment)) — est annulée explicitement par le
handler : sans ça, supprimer un événement en plein morceau laisserait un
minuteur vivant échouer silencieusement plus tard contre une ligne qu'il ne
peut plus lire.

**Request** (`DeleteEventRequest`)

| Champ | Type | Description |
| --- | --- | --- |
| `event_public_id` | `string` (UUID, partie de l'URL) | |

**Response** (`DeleteEventResponse`)

| Champ | Type | Description |
| --- | --- | --- |
| `event` | `MusicEventDTO` | `deleted_at` maintenant posé. |

**Erreurs**

| Code | Quand |
| --- | --- |
| `PermissionDenied` | L'appelant n'est pas l'hôte, **ou** l'événement n'existe pas ou est déjà supprimé (pas de `NotFound:true` sur cette `Requirement`). |

---

## Visibilité (V.2.1)

`public` par défaut ; en `private`, seul l'hôte ou un membre
(`event_members`, via `InviteToEvent`) peut trouver/lire/suggérer/voter.

## Licence de vote (V.2.1)

En plus de la visibilité :

| `vote_license` | Qui peut voter |
| --- | --- |
| `everyone` (défaut) | Tout le monde (déjà filtré par la visibilité). |
| `invited_only` | Hôte ou membre invité. |
| `location_time` | Dans le rayon du lieu (distance Haversine) **et** dans le créneau horaire quotidien (fuseau du lieu, gère le passage de minuit). |

## Concurrence

Exigence explicite du sujet. Un seul `UPDATE` atomique (`CastQueueVote`,
contrainte `UNIQUE(queue_entry_id, user_id)` + `ON CONFLICT DO NOTHING`)
sérialise les votes simultanés ; `score_reached_at` utilise
`clock_timestamp()` + `GREATEST` pour rester monotone sous contention
(détail : `docs/data-model.md` §10.2).

## Radio ("qui joue en ce moment")

Au-delà du texte strict du sujet. La file avance automatiquement : un
minuteur serveur (`scheduler.go`) déclenche `PlayNextInEventQueue` à la fin
de chaque morceau. Elle ne démarre jamais seule : ni la création de
l'événement ni une suggestion ne lancent la radio, seul l'hôte le fait
(`PlayNextInEventQueue`). `position_ms` est un *checkpoint* :
un client calcule la position réelle comme `position_ms + (now -
updated_at)` quand `!is_paused` (pas de tick poussé par le serveur — pas de
websocket ni de polling serveur→client pour cette valeur).

### `is_paused` : deux notions, une seule valeur affichée

`SetEventPlayback` et `StartEvent`/`PauseEvent`/`ResumeEvent`/`EndEvent` ne
font **pas doublon** — ce n'est pas évident à première lecture du tableau
en tête de ce document, d'où cette section :

| | Granularité | Ce qu'elle change |
| --- | --- | --- |
| `SetEventPlayback` | Le **morceau** courant | `event_playback_states.is_paused`/`position_ms` — pause/reprise/seek fins, comme le bouton pause d'un lecteur. |
| `PauseEvent`/`ResumeEvent` | La **session** | `events.status` (`live` ↔ `paused`) — bloque aussi les suggestions/votes pendant la pause (`requireVoteResiduals`, §11), ce que `SetEventPlayback` ne fait jamais. |

Deux colonnes distinctes, dans deux tables distinctes — et volontairement
**non synchronisées à l'écriture**. `PauseEvent`/`ResumeEvent`/`EndEvent`
(`internal/event/lifecycle.go`) ne touchent jamais
`event_playback_states` : la première version le faisait à l'écriture
(`PauseEvent` posait `is_paused = true`, etc.), et c'était plus fragile,
pas plus clair — trois RPC de plus à faire penser à garder deux tables
d'accord entre elles.

Le champ `is_paused` que **la réponse** de `GetEventPlayback`/
`SetEventPlayback`/`PlayNextInEventQueue` affiche est **dérivé à la
lecture**, dans `playbackStateDTO` (`internal/event/playback.go`), jamais
un miroir brut de la colonne :

```
is_paused affiché = event_playback_states.is_paused OR events.status != 'live'
```

Une seule source de vérité par préoccupation (la colonne = "ce morceau
précis a été explicitement mis en pause" ; `events.status` = "la session
est en pause/pas encore commencée/terminée"), combinées seulement au
moment de construire la réponse. Conséquence directe : mettre l'événement
en pause (`PauseEvent`) fait apparaître `isPaused: true` sur
`GetEventPlayback` même si personne n'a appelé `SetEventPlayback` — et
comme il n'y a rien à garder synchronisé, il est structurellement
impossible que les deux se désaccordent. Vérifié :
`tests/track_vote/test_playback_status_sync.py`.

**Cette dérivation ne suffit pas à elle seule** : `SetEventPlayback` reste
légal quand `events.status == 'paused'` (la garde autorise `live`
**ou** `paused`), donc un client peut appeler
`SetEventPlayback(is_paused=false)` — "reprendre le morceau" — pendant que
la SESSION, elle, reste en pause. Ce cas est réel (un client obsolète, ou
un contrôle de lecture délégué à un appareil qui ignore le statut de
l'événement) et sa mauvaise gestion a produit un deuxième bug, trouvé en
auditant la branche : la décision de reprogrammer le minuteur
d'auto-advance (`scheduler.go`) lisait `row.IsPaused` (la colonne brute,
maintenant `false` après cet appel) au lieu de la même dérivation que la
réponse. Le minuteur se reprogrammait donc quand même, et à son
déclenchement, `playNext` trouvait l'événement seulement `paused` (pas
`ended`) et le promouvait tout seul vers `live` via `MarkEventLive` —
défaisant silencieusement `PauseEvent` sans que personne n'appelle
`ResumeEvent`. Corrigé en appliquant la **même** dérivation à la décision
de programmation qu'à la réponse (`event.Status != Live`, pas seulement
`row.IsPaused`) : `internal/event/playback.go`, `SetEventPlayback`. Vérifié
en reproduisant le bug avant correctif (minuteur court, 1s, deuxième
morceau en file pour que `playNext` ait quelque chose vers quoi avancer) :
`tests/track_vote/test_playback_pause_race.py`.
