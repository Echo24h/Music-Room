# `EventService` — V.2.1 Music Track Vote

Implémenté dans `internal/event/*.go` (`queue.go` file de vote, `playback.go`
+ `scheduler.go` "radio", `access.go` visibilité/licence/délégation,
`dto.go` conversions et validation).

> **Authentification et identifiants (changé).** Chaque RPC de ce service exige
> `authorization: Bearer <session_token>` ; sans token c'est `Unauthenticated`
> (401 en REST), et l'autorisation est décidée avant le handler par
> `internal/interceptor` ([`docs/authz-enforcement.md`](../authz-enforcement.md)).
>
> Les objets se nomment désormais par **UUID public** (`*_public_id`) et non par
> id interne : les chemins REST ci-dessous le reflètent. Les champs `int64` des
> requêtes sont **remplis par le serveur** — l'appelant, lui, vient de la
> session, et un `*_public_id` qui désigne quelqu'un d'autre est refusé. Les
> tableaux de champs par RPC, plus bas, n'ont pas encore été réécrits dans ce
> sens ([`docs/todo.md`](../todo.md) §7) ; le `.proto` est la référence exacte.

| RPC | REST | Sujet |
| --- | --- | --- |
| [`CreateEvent`](#createevent) | `POST /v1/events` | Démarre une playlist en direct |
| [`GetMusicEvent`](#getmusicevent) | `GET /v1/events/{public_id}` | Lecture d'un événement |
| [`GetMusicEvents`](#getmusicevents) | `GET /v1/users/{user_public_id}/events` | Événements hébergés par un utilisateur |
| [`InviteToEvent`](#invitetoevent) | `POST /v1/events/{event_public_id}/members` | Invite à un événement privé |
| [`ListEventMembers`](#listeventmembers) | `GET /v1/events/{event_public_id}/members` | Qui est invité |
| [`SetEventVoteLicense`](#seteventvotelicense) | `PATCH /v1/events/{event_public_id}/vote-license` | Change la licence de vote |
| [`SuggestSong`](#suggestsong) | `POST /v1/events/{event_public_id}/queue` | Ajoute un morceau à la file |
| [`CastVote`](#castvote) | `POST /v1/events/{event_public_id}/queue/{queue_entry_public_id}/vote` | Vote pour un morceau |
| [`ListEventQueue`](#listeventqueue) | `GET /v1/events/{event_public_id}/queue` | File de vote triée |
| [`GetEventPlayback`](#geteventplayback) | `GET /v1/events/{event_public_id}/playback` | Radio : ce qui joue |
| [`PlayNextInEventQueue`](#playnextineventqueue) | `POST /v1/events/{event_public_id}/playback/next` | Avance à la file |
| [`SetEventPlayback`](#seteventplayback) | `PATCH /v1/events/{event_public_id}/playback` | Pause/reprise/seek |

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
| `created_at` | `string` *(int64)* | |
| `updated_at` | `string` *(int64)* | |
| `starts_at` | `string` *(int64)* | Début prévu, en secondes unix ; `"0"` = non renseigné (événement créé sans horaires). Fixé par `CreateEvent`. |
| `ends_at` | `string` *(int64)* | Fin prévue, en secondes unix ; `"0"` = non renseigné. |

### `EventMemberDTO`

| Champ | Type | Description |
| --- | --- | --- |
| `user_id` | `string` *(int64)* | |
| `display_name` | `string` | |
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
| `is_paused` | `bool` | |
| `position_ms` | `int32` | Position de lecture **au moment de `updated_at`**, pas en temps réel — voir [§Radio](#radio-qui-joue-en-ce-moment). |
| `controller_user_id` | `string` *(int64)* | `"0"` = personne n'a encore pris le contrôle. |
| `started_at` | `string` *(int64)* | |
| `updated_at` | `string` *(int64)* | |
| `current_song` | [`SongDTO`](music-provider-service.md#songdto) | Présent seulement si `current_queue_entry_id != "0"`. |

---

## `CreateEvent`

Démarre une playlist en direct ; si `source_playlist_id` est fourni, la
file de vote est initialisée avec les morceaux de cette playlist (et la
radio démarre immédiatement si au moins un morceau a été chargé).

**Request** (`CreateEventRequest`)

| Champ | Type | Requis | Description |
| --- | --- | --- | --- |
| `host_id` | `int64` | oui | Doit être un utilisateur actif. Devient `owner` dans `event_members`. |
| `name` | `string` | oui | |
| `description` | `string` | non | |
| `visibility` | `string` (`public`\|`private`) | non | Vide → `public`. |
| `vote_license` | `string` (`everyone`\|`invited_only`\|`location_time`) | non | Vide → `everyone`. |
| `source_playlist_id` | `int64` | non | `0` = démarre vide. Sinon, la playlist doit exister ; ses morceaux sont copiés dans la file. |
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
| `queue` | `EventQueueEntryDTO[]` | Vide si `source_playlist_id` omis. |
| `playback` | `EventPlaybackDTO` | Présent seulement si le chargement de la playlist source a démarré la radio ; absent (`null`) pour un événement qui démarre silencieux. |

**Erreurs**

| Code | Quand |
| --- | --- |
| `InvalidArgument` | `host_id <= 0` ou `name` vide ; `visibility`/`vote_license` hors valeurs listées ; `vote_window_start`/`end` mal formés (pas `HH:MM`) ; `vote_license = location_time` sans **tous** les champs `venue_*`/`vote_window_*` renseignés ensemble (tout ou rien) ; un seul de `starts_at`/`ends_at` fourni, `ends_at <= starts_at`, ou `ends_at` déjà passé. |
| `NotFound` | `host_id` inexistant ; `source_playlist_id` fourni mais inexistant. |

---

## `GetMusicEvent`

**Request** (`GetMusicEventRequest`)

| Champ | Type | Requis | Description |
| --- | --- | --- | --- |
| `id` | `int64` (partie de l'URL) | oui | |
| `viewer_id` | `int64` (`?viewer_id=`) | non | Doit être l'hôte ou un membre invité si l'événement est privé. |

**Response** (`GetMusicEventResponse`)

| Champ | Type | Description |
| --- | --- | --- |
| `event` | `MusicEventDTO` | |

**Erreurs**

| Code | Quand |
| --- | --- |
| `InvalidArgument` | `id <= 0`. |
| `NotFound` | Événement inexistant, ou privé et non visible pour `viewer_id` — une seule erreur pour les deux cas. |

---

## `GetMusicEvents`

Événements dont l'utilisateur est l'**hôte** — pas ceux où il est
simplement invité.

**Request** (`GetMusicEventsRequest`)

| Champ | Type | Description |
| --- | --- | --- |
| `user_id` | `int64` (partie de l'URL) | |

**Response** (`GetMusicEventsResponse`)

| Champ | Type | Description |
| --- | --- | --- |
| `events` | `MusicEventDTO[]` | |

**Erreurs** — aucune validation spécifique ; `user_id` inexistant renvoie
simplement une liste vide.

---

## `InviteToEvent`

Invite un utilisateur à un événement privé pour qu'il puisse le
trouver/suggérer/voter. Hôte seulement ; pas de flux d'acceptation séparé
(comme `PlaylistService.InviteToPlaylist`).

**Request** (`InviteToEventRequest`)

| Champ | Type | Description |
| --- | --- | --- |
| `event_id` | `int64` (partie de l'URL) | |
| `inviter_user_id` | `int64` | Doit être l'hôte. |
| `invitee_user_id` | `int64` | Doit exister. |

**Response** (`InviteToEventResponse`) — vide.

**Erreurs**

| Code | Quand |
| --- | --- |
| `InvalidArgument` | Un des trois ids `<= 0`. |
| `PermissionDenied` | `inviter_user_id` n'est pas l'hôte. |
| `NotFound` | `invitee_user_id` inexistant. |

---

## `ListEventMembers`

**Request** (`ListEventMembersRequest`)

| Champ | Type | Requis | Description |
| --- | --- | --- | --- |
| `event_id` | `int64` (partie de l'URL) | oui | |
| `viewer_id` | `int64` (`?viewer_id=`) | non | Doit pouvoir voir l'événement. |

**Response** (`ListEventMembersResponse`)

| Champ | Type | Description |
| --- | --- | --- |
| `members` | `EventMemberDTO[]` | Inclut l'hôte (rôle `owner`). |

**Erreurs**

| Code | Quand |
| --- | --- |
| `InvalidArgument` | `event_id <= 0`. |
| `NotFound` | Événement inexistant ou non visible pour `viewer_id`. |

---

## `SetEventVoteLicense`

Change la licence de vote (et le lieu/créneau si elle passe à
`location_time`) après création. Hôte seulement.

**Request** (`SetEventVoteLicenseRequest`)

| Champ | Type | Requis | Description |
| --- | --- | --- | --- |
| `event_id` | `int64` (partie de l'URL) | oui | |
| `user_id` | `int64` | oui | Doit être l'hôte. |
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
| `NotFound` | Événement inexistant. |
| `PermissionDenied` | `user_id` n'est pas l'hôte. |

---

## `SuggestSong`

Ajoute un morceau à la file de vote. Résout `deezer_song_id` via
`MusicProviderService`, comme `PlaylistService.AddSongToPlaylist`.

**Request** (`SuggestSongRequest`)

| Champ | Type | Description |
| --- | --- | --- |
| `event_id` | `int64` (partie de l'URL) | |
| `deezer_song_id` | `int64` | Id **Deezer** du morceau. |
| `user_id` | `int64` | Rempli par le serveur (session). Suggérer suit la même licence que voter (`event#can_suggest_song`, `docs/permissions.md` §11) : visibilité, puis `invited_only` / `location_time`. |

**Response** (`SuggestSongResponse`)

| Champ | Type | Description |
| --- | --- | --- |
| `event` | `MusicEventDTO` | |
| `queue` | `EventQueueEntryDTO[]` | File complète à jour. |
| `playback` | `EventPlaybackDTO` | Présent seulement si cette suggestion a démarré la radio parce qu'elle était silencieuse (`autoStartIfIdle`) ; absent sinon. |

**Erreurs**

| Code | Quand |
| --- | --- |
| `InvalidArgument` | `event_id`/`deezer_song_id <= 0`. |
| `NotFound` | Événement inexistant ou non visible pour `user_id`. |
| `AlreadyExists` | Ce morceau est déjà dans la file. |
| `Internal` | Échec de récupération du morceau depuis Deezer. |

---

## `CastVote`

Vote pour un morceau en attente. Upvote-only et idempotent : voter deux
fois pour la même entrée est un no-op, pas une erreur.

**Request** (`CastVoteRequest`)

| Champ | Type | Description |
| --- | --- | --- |
| `event_id` | `int64` (partie de l'URL) | |
| `queue_entry_id` | `int64` (partie de l'URL) | |
| `user_id` | `int64` | Doit pouvoir voter (visibilité **et** licence de vote). |
| `voter_latitude` | `double` | Optionnel — trace d'audit pour les événements `location_time` (pas revérifié après coup, capturé au moment du vote). |
| `voter_longitude` | `double` | Idem. |

**Response** (`CastVoteResponse`)

| Champ | Type | Description |
| --- | --- | --- |
| `accepted` | `bool` | `false` si l'utilisateur avait déjà voté, ou si le morceau n'est plus en file (contrainte `UNIQUE(queue_entry_id, user_id)` + `ON CONFLICT DO NOTHING` — zéro ligne affectée n'est pas une erreur, la file est simplement relue telle quelle). |
| `queue` | `EventQueueEntryDTO[]` | File à jour, que le vote ait été accepté ou non. |

**Erreurs**

| Code | Quand |
| --- | --- |
| `InvalidArgument` | `event_id`/`queue_entry_id`/`user_id <= 0`. |
| `NotFound` | Événement inexistant ou non visible pour `user_id`. |
| `PermissionDenied` | `user_id` ne satisfait pas la licence de vote (voir [§Licence de vote](#licence-de-vote-v21)). |

---

## `ListEventQueue`

File triée par nombre de votes décroissant, puis par le moment où ce score
a été atteint (`score_reached_at`, départage des égalités dans l'ordre
d'arrivée au score — pas l'ordre de suggestion).

**Request** (`ListEventQueueRequest`)

| Champ | Type | Requis | Description |
| --- | --- | --- | --- |
| `event_id` | `int64` (partie de l'URL) | oui | |
| `viewer_id` | `int64` (`?viewer_id=`) | non | Sert uniquement à remplir `viewer_has_voted` sur chaque entrée. |

**Response** (`ListEventQueueResponse`)

| Champ | Type | Description |
| --- | --- | --- |
| `queue` | `EventQueueEntryDTO[]` | |

**Erreurs**

| Code | Quand |
| --- | --- |
| `InvalidArgument` | `event_id <= 0`. |

---

## `GetEventPlayback`

La station de radio : ce qui joue actuellement pour cet événement.

**Request** (`GetEventPlaybackRequest`)

| Champ | Type | Requis | Description |
| --- | --- | --- | --- |
| `event_id` | `int64` (partie de l'URL) | oui | |
| `viewer_id` | `int64` (`?viewer_id=`) | non | Doit pouvoir voir l'événement. |

**Response** (`GetEventPlaybackResponse`)

| Champ | Type | Description |
| --- | --- | --- |
| `playback` | `EventPlaybackDTO` | `current_queue_entry_id = "0"` et `current_song` absent si rien ne joue. |

**Erreurs**

| Code | Quand |
| --- | --- |
| `InvalidArgument` | `event_id <= 0`. |
| `NotFound` | Événement inexistant ou non visible pour `viewer_id`. |

---

## `PlayNextInEventQueue`

Termine le morceau en cours (s'il y en a un) et lance le morceau le mieux
voté de la file — c'est cette RPC qui fait réellement jouer la playlist en
direct.

**Request** (`PlayNextInEventQueueRequest`)

| Champ | Type | Description |
| --- | --- | --- |
| `event_id` | `int64` (partie de l'URL) | |
| `user_id` | `int64` | Devient le nouveau `controller_user_id`. |
| `device_id` | `int64` | Requis **si `user_id` n'est pas l'hôte** : doit porter une délégation active pour cet événement ou permanente (V.2.2, voir [`delegation-service.md`](delegation-service.md)). |

**Response** (`PlayNextInEventQueueResponse`)

| Champ | Type | Description |
| --- | --- | --- |
| `playback` | `EventPlaybackDTO` | |
| `queue` | `EventQueueEntryDTO[]` | Le morceau qui vient de démarrer n'y figure plus (il quitte la file dès qu'il joue). |

**Erreurs**

| Code | Quand |
| --- | --- |
| `InvalidArgument` | `event_id <= 0`. |
| `PermissionDenied` | `user_id` n'est ni l'hôte ni porteur d'une délégation valide sur `device_id`. |
| `FailedPrecondition` | La file de vote est vide — rien à jouer. |
| `NotFound` | Événement inexistant. |

La file avance aussi **automatiquement** : un minuteur serveur
(`scheduler.go`) déclenche cette même logique à la fin de chaque morceau.

---

## `SetEventPlayback`

Pause, reprend ou déplace la lecture du morceau courant.

**Request** (`SetEventPlaybackRequest`)

| Champ | Type | Description |
| --- | --- | --- |
| `event_id` | `int64` (partie de l'URL) | |
| `user_id` | `int64` | Même garde que `PlayNextInEventQueue`. |
| `is_paused` | `bool` | |
| `position_ms` | `int32` | Nouvelle position de lecture (seek). |
| `device_id` | `int64` | Requis si `user_id` n'est pas l'hôte. |

**Response** (`SetEventPlaybackResponse`)

| Champ | Type | Description |
| --- | --- | --- |
| `playback` | `EventPlaybackDTO` | |

**Erreurs**

| Code | Quand |
| --- | --- |
| `InvalidArgument` | `event_id <= 0`. |
| `PermissionDenied` | Même garde que `PlayNextInEventQueue`. |
| `NotFound` | Événement inexistant. |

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
de chaque morceau, et une nouvelle suggestion démarre la radio si elle
était silencieuse (`autoStartIfIdle`). `position_ms` est un *checkpoint* :
un client calcule la position réelle comme `position_ms + (now -
updated_at)` quand `!is_paused` (pas de tick poussé par le serveur — pas de
websocket ni de polling serveur→client pour cette valeur).
