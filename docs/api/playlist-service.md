# `PlaylistService` — V.2.3 Music Playlist Editor

Implémenté dans `internal/playlist/service.go` (+ `access.go` pour la
visibilité/licence/upload de cover).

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
> sens ([`docs/todo.md`](../todo.md) §2.2) ; le `.proto` est la référence exacte.

| RPC | REST | Sujet |
| --- | --- | --- |
| [`CreatePlaylist`](#createplaylist) | `POST /v1/playlists` | Crée une playlist |
| [`SetPlaylistVisibility`](#setplaylistvisibility) | `PATCH /v1/playlists/{playlist_public_id}/visibility` | Change public/privé |
| [`AddSongToPlaylist`](#addsongtoplaylist) | `POST /v1/playlists/{playlist_public_id}/songs` | Ajoute un morceau |
| [`RemoveSongFromPlaylist`](#removesongfromplaylist) | `DELETE /v1/playlists/{playlist_public_id}/songs/{playlist_song_id}` | Retire un morceau |
| [`GetPlaylist`](#getplaylist) | `GET /v1/playlists/{playlist_public_id}` | Playlist + morceaux |
| [`InviteToPlaylist`](#invitetoplaylist) | `POST /v1/playlists/{playlist_public_id}/members` | Invite à une playlist privée/`invited_only` |
| [`SetPlaylistCover`](#setplaylistcover) | `POST /v1/playlists/{playlist_public_id}/cover` | Pose/remplace la cover |
| [`DeletePlaylistCover`](#deleteplaylistcover) | `DELETE /v1/playlists/{playlist_public_id}/cover` | Retire la cover |

## Types

### `PlaylistDTO`

| Champ | Type | Description |
| --- | --- | --- |
| `id` | `string` *(int64)* | |
| `public_id` | `string` (UUID hex) | |
| `owner_id` | `string` *(int64)* | |
| `name` | `string` | |
| `cover_storage_key` | `string` | Vide si pas de cover. Sinon, chemin à concaténer à `GET /media/` (voir [§Cover](#cover)). |
| `visibility` | `string` (`public`\|`private`) | |
| `song_count` | `int32` | Compteur dénormalisé, tenu à jour par `AddSongToPlaylist`/`RemoveSongFromPlaylist`. |
| `total_duration_seconds` | `int32` | Idem. |
| `deleted_at` | `string` *(int64)* | `"0"` = pas supprimée (pas de soft-delete exposé par une RPC aujourd'hui). |
| `created_at` | `string` *(int64)* | |
| `updated_at` | `string` *(int64)* | |
| `edit_license` | `string` (`everyone`\|`invited_only`) | |
| `revision` | `string` *(int64)* | Compteur sans trou, incrémenté à chaque mutation (voir [§Concurrence](#concurrence)). |

### `PlaylistSongDTO`

| Champ | Type | Description |
| --- | --- | --- |
| `id` | `string` *(int64)* | Id de la ligne `playlist_songs` (pas l'id du morceau). |
| `playlist_id` | `string` *(int64)* | |
| `song_id` | `string` *(int64)* | Id interne du morceau (`songs.id`, pas `deezer_song_id`). |
| `position` | `int32` | Ordre dans la playlist. |
| `added_by_id` | `string` *(int64)* | `"0"` si non renseigné. |
| `created_at` | `string` *(int64)* | |
| `song` | [`SongDTO`](music-provider-service.md#songdto) | Détail complet du morceau. |

---

## `CreatePlaylist`

**Request** (`CreatePlaylistRequest`)

| Champ | Type | Requis | Description |
| --- | --- | --- | --- |
| `owner_id` | `int64` | oui | Doit être un utilisateur actif existant. Ajouté comme membre `owner` dans la même transaction. |
| `name` | `string` | oui | |
| `visibility` | `string` (`public`\|`private`) | non | Vide → `public`. |
| `edit_license` | `string` (`everyone`\|`invited_only`) | non | Vide → `everyone`. |

**Response** (`CreatePlaylistResponse`)

| Champ | Type | Description |
| --- | --- | --- |
| `playlist` | `PlaylistDTO` | `song_count`/`total_duration_seconds`/`revision` à `0`. |

**Erreurs**

| Code | Quand |
| --- | --- |
| `InvalidArgument` | `owner_id <= 0`, `name` vide, ou `visibility`/`edit_license` hors des valeurs listées. |
| `NotFound` | `owner_id` inexistant. |

---

## `SetPlaylistVisibility`

**Request** (`SetPlaylistVisibilityRequest`)

| Champ | Type | Description |
| --- | --- | --- |
| `playlist_id` | `int64` (partie de l'URL) | |
| `visibility` | `string` (`public`\|`private`) | |

**Response** (`SetPlaylistVisibilityResponse`)

| Champ | Type | Description |
| --- | --- | --- |
| `playlist` | `PlaylistDTO` | |

**Erreurs**

| Code | Quand |
| --- | --- |
| `InvalidArgument` | `playlist_id <= 0`, ou `visibility` ni `public` ni `private`. |
| `NotFound` | `playlist_id` inexistant ou supprimée. |

**Écart connu :** contrairement à `SetEventVoteLicense` (`EventService`) ou
`SetPlaylistCover`/`DeletePlaylistCover` plus bas, cette RPC **ne prend même
pas de `user_id`** et ne vérifie donc pas que l'appelant est le propriétaire
— n'importe qui connaissant `playlist_id` peut changer la visibilité.
`tests/playlist_editor/test_settings.py` documente volontairement ce
comportement (chemin nominal seulement, sans prétendre qu'un tiers serait
refusé).

---

## `AddSongToPlaylist`

Résout `deezer_song_id` via `MusicProviderService` (cache local `songs` si
déjà connu, sinon récupération depuis Deezer et mise en cache), puis
l'ajoute à la playlist.

**Request** (`AddSongToPlaylistRequest`)

| Champ | Type | Description |
| --- | --- | --- |
| `playlist_id` | `int64` (partie de l'URL) | |
| `deezer_song_id` | `int64` | Id **Deezer** du morceau (pas `songs.id` interne). |
| `user_id` | `int64` | L'appelant — doit pouvoir voir **et** éditer la playlist (voir [§Visibilité et licence](#visibilité-et-licence-v23)). |

**Response** (`AddSongToPlaylistResponse`)

| Champ | Type | Description |
| --- | --- | --- |
| `playlist` | `PlaylistDTO` | `song_count`/`total_duration_seconds`/`revision` mis à jour. |
| `songs` | `PlaylistSongDTO[]` | Un seul élément : la ligne qui vient d'être ajoutée. |

**Erreurs**

| Code | Quand |
| --- | --- |
| `InvalidArgument` | `playlist_id <= 0` ou `deezer_song_id <= 0`. |
| `NotFound` | `playlist_id` inexistante. |
| `PermissionDenied` | `user_id` ne peut pas éditer cette playlist (visibilité ou `edit_license`). |
| `AlreadyExists` | Ce morceau est déjà dans la playlist (pas de doublon silencieux). |
| `Internal` | Échec de récupération du morceau depuis Deezer. |

---

## `RemoveSongFromPlaylist`

Même garde d'édition qu'`AddSongToPlaylist`.

**Request** (`RemoveSongFromPlaylistRequest`)

| Champ | Type | Description |
| --- | --- | --- |
| `playlist_id` | `int64` (partie de l'URL) | |
| `playlist_song_id` | `int64` (partie de l'URL) | Id de la ligne `playlist_songs` (pas `deezer_song_id` ni `song_id`). |
| `user_id` | `int64` (`?user_id=`) | |

**Response** (`RemoveSongFromPlaylistResponse`)

| Champ | Type | Description |
| --- | --- | --- |
| `playlist` | `PlaylistDTO` | Compteurs décrémentés. |
| `songs` | `PlaylistSongDTO[]` | **Tous** les morceaux restants (pas juste le retiré), pour que le client resynchronise sans un second appel. |

**Erreurs**

| Code | Quand |
| --- | --- |
| `InvalidArgument` | `playlist_id`/`playlist_song_id <= 0`. |
| `NotFound` | Playlist inexistante, ou `playlist_song_id` n'appartient pas à cette playlist. |
| `PermissionDenied` | `user_id` ne peut pas éditer cette playlist. |

---

## `GetPlaylist`

**Request** (`GetPlaylistRequest`)

| Champ | Type | Requis | Description |
| --- | --- | --- | --- |
| `playlist_id` | `int64` (partie de l'URL) | oui | |
| `viewer_id` | `int64` (`?viewer_id=`) | non | Doit pouvoir voir la playlist si elle est privée. |

**Response** (`GetPlaylistResponse`)

| Champ | Type | Description |
| --- | --- | --- |
| `playlist` | `PlaylistDTO` | |
| `songs` | `PlaylistSongDTO[]` | Triés par position. |

**Erreurs**

| Code | Quand |
| --- | --- |
| `InvalidArgument` | `playlist_id <= 0`. |
| `NotFound` | Playlist inexistante, **ou** privée et `viewer_id` n'y a pas accès — une seule erreur pour les deux cas (pas de `403` qui confirmerait l'existence à un outsider). |

---

## `InviteToPlaylist`

Ajoute `invitee_user_id` aux membres d'une playlist, pour qu'il puisse la
trouver si elle est privée et l'éditer si sa licence est `invited_only`.
Propriétaire seulement ; pas de flux d'acceptation séparé (comme
`EventService.InviteToEvent`).

**Request** (`InviteToPlaylistRequest`)

| Champ | Type | Description |
| --- | --- | --- |
| `playlist_id` | `int64` (partie de l'URL) | |
| `inviter_user_id` | `int64` | Doit être le propriétaire. |
| `invitee_user_id` | `int64` | Doit exister. |

**Response** (`InviteToPlaylistResponse`) — vide.

**Erreurs**

| Code | Quand |
| --- | --- |
| `InvalidArgument` | Un des trois ids `<= 0`. |
| `NotFound` | Playlist inexistante, ou `invitee_user_id` inexistant. |
| `PermissionDenied` | `inviter_user_id` n'est pas le propriétaire. |

---

## `SetPlaylistCover`

Même mécanique que `UserService.UploadAvatar` — voir
[user-service.md §Avatar](user-service.md#avatar) pour le détail du
pipeline `image-service` et de la transaction. Propriétaire seulement.

**Request** (`SetPlaylistCoverRequest`)

| Champ | Type | Description |
| --- | --- | --- |
| `playlist_id` | `int64` (partie de l'URL) | |
| `user_id` | `int64` | Doit être le propriétaire. |
| `image_data` | `bytes` (base64 en JSON) | |
| `content_type` | `string` | `image/png` \| `image/jpeg` \| `image/webp` uniquement. |

**Response** (`SetPlaylistCoverResponse`)

| Champ | Type | Description |
| --- | --- | --- |
| `playlist` | `PlaylistDTO` | `cover_storage_key` pointe vers le nouveau thumbnail. |

**Erreurs**

| Code | Quand |
| --- | --- |
| `InvalidArgument` | `playlist_id`/`user_id <= 0` ; `content_type` non supporté ; `image_data` vide, > 5 Mio, ou octets qui ne décodent pas comme une image. |
| `NotFound` | `playlist_id` inexistante. |
| `PermissionDenied` | `user_id` n'est pas le propriétaire. |
| `Internal` | `image-service` injoignable, ou échec d'écriture disque/base. |

### Cover

Un thumbnail carré de 512×512 est produit par `image-service` (toujours en
PNG) et stocké à côté de l'original (deux lignes `images`,
`variant='original'`/`'thumb'`, liées par `source_image_id`) ;
`playlists.cover_image_id` pointe sur le thumbnail. `GET
/media/{cover_storage_key}` sert le fichier tel quel. Remplacer une cover
supprime l'ancienne (fichiers **après** le commit — même raisonnement que
l'avatar).

---

## `DeletePlaylistCover`

Idempotente : appeler sans cover existante reste un succès. Propriétaire
seulement.

**Request** (`DeletePlaylistCoverRequest`)

| Champ | Type | Description |
| --- | --- | --- |
| `playlist_id` | `int64` (partie de l'URL) | |
| `user_id` | `int64` (`?user_id=`) | Doit être le propriétaire. |

**Response** (`DeletePlaylistCoverResponse`)

| Champ | Type | Description |
| --- | --- | --- |
| `playlist` | `PlaylistDTO` | `cover_storage_key` vide. |

**Erreurs**

| Code | Quand |
| --- | --- |
| `InvalidArgument` | `playlist_id`/`user_id <= 0`. |
| `NotFound` | `playlist_id` inexistante. |
| `PermissionDenied` | `user_id` n'est pas le propriétaire. |

---

## Visibilité et licence (V.2.3)

Même logique que Track Vote (`EventService`) : `visibility`
`public`/`private`, défaut `public` ; en `private`, seul le propriétaire ou
un membre (`playlist_members`, via `InviteToPlaylist`) peut trouver/lire la
playlist. `edit_license` `everyone` (défaut, déjà filtré par la visibilité)
ou `invited_only` (il faut être membre ou propriétaire) —
`canViewPlaylist`/`canEditPlaylist` dans `access.go`, symétriques à
`canViewEvent`/`canVoteInEvent` de l'`EventService`.

## Concurrence

Exigence explicite du sujet. Chaque mutation (`AddSongToPlaylist`,
`RemoveSongFromPlaylist`) verrouille d'abord la ligne `playlists`
(`BumpPlaylistRevision`, `UPDATE ... RETURNING revision`), ce qui sérialise
les éditeurs concurrents et rend `revision` sans trou, puis journalise le
changement dans `playlist_ops` (`AppendPlaylistOp`) à cette revision —
exactement le schéma documenté en tête de `db/query/playlists.sql`.
`ListPlaylistOpsSince` (déjà en SQL) permettrait à un client reconnecté de
rejouer la queue plutôt que de tout recharger ; pas encore exposé en RPC
(pas demandé par le sujet, qui ne décrit pas de mode hors-ligne/reconnexion
pour ce service).
