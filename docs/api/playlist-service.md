# `PlaylistService` — V.2.3 Music Playlist Editor

Implémenté dans `internal/playlist/service.go` (+ `access.go` pour la
visibilité/licence/upload de cover).

> **Authentification et identifiants.** Chaque RPC de ce service exige
> `authorization: Bearer <session_token>` ; sans token c'est `Unauthenticated`
> (401 en REST), et l'autorisation est décidée avant le handler par
> `internal/interceptor` ([`docs/authz-enforcement.md`](../authz-enforcement.md)).
>
> Les objets se nomment par **UUID public** (`*_public_id`), jamais par id
> interne : c'est ce que les chemins REST ci-dessous portent, et ce que le
> client envoie. Le champ `int64` correspondant (`playlist_id`, `user_id`...)
> existe toujours dans le message proto mais n'est **plus envoyé par le
> client** — il est rempli par le serveur après résolution et vérification du
> `*_public_id`. Un champ qui désigne l'appelant (`owner_public_id`,
> `user_public_id`, `inviter_user_public_id`...) peut être omis : rempli
> depuis la session ; y mettre l'UUID de quelqu'un d'autre est refusé en
> `PermissionDenied`.

| RPC | REST | Sujet |
| --- | --- | --- |
| [`CreatePlaylist`](#createplaylist) | `POST /v1/playlists` | Crée une playlist |
| [`SetPlaylistVisibility`](#setplaylistvisibility) | `PATCH /v1/playlists/{playlist_public_id}/visibility` | Change public/privé |
| [`SetPlaylistEditLicense`](#setplaylisteditlicense) | `PATCH /v1/playlists/{playlist_public_id}/edit-license` | Change everyone/invited_only |
| [`RenamePlaylist`](#renameplaylist) | `PATCH /v1/playlists/{playlist_public_id}/name` | Change le nom |
| [`AddSongToPlaylist`](#addsongtoplaylist) | `POST /v1/playlists/{playlist_public_id}/songs` | Ajoute un morceau |
| [`RemoveSongFromPlaylist`](#removesongfromplaylist) | `DELETE /v1/playlists/{playlist_public_id}/songs/{playlist_song_id}` | Retire un morceau |
| [`MoveSongInPlaylist`](#movesonginplaylist) | `PATCH /v1/playlists/{playlist_public_id}/songs/{playlist_song_id}/position` | Déplace un morceau |
| [`GetPlaylist`](#getplaylist) | `GET /v1/playlists/{playlist_public_id}` | Playlist + morceaux |
| [`ListPlaylists`](#listplaylists) | `GET /v1/playlists` | Toutes les playlists visibles par l'appelant |
| [`DeletePlaylist`](#deleteplaylist) | `DELETE /v1/playlists/{playlist_public_id}` | Supprime (soft-delete) |
| [`InviteToPlaylist`](#invitetoplaylist) | `POST /v1/playlists/{playlist_public_id}/members` | Invite à une playlist privée/`invited_only` |
| [`SetPlaylistMemberRole`](#setplaylistmemberrole) | `PATCH /v1/playlists/{playlist_public_id}/members/{member_user_public_id}` | Change le rôle d'un membre |
| [`TransferPlaylistOwnership`](#transferplaylistownership) | `POST /v1/playlists/{playlist_public_id}/ownership-transfer` | Passe la propriété à un membre existant |
| [`SetPlaylistCover`](#setplaylistcover) | `POST /v1/playlists/{playlist_public_id}/cover` | Pose/remplace la cover |
| [`DeletePlaylistCover`](#deleteplaylistcover) | `DELETE /v1/playlists/{playlist_public_id}/cover` | Retire la cover |
| [`ListPlaylistOpsSince`](#listplaylistopssince) | `GET /v1/playlists/{playlist_public_id}/ops` | Journal des mutations depuis une revision |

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
| `deleted_at` | `string` *(int64)* | `"0"` = pas supprimée. Posé par [`DeletePlaylist`](#deleteplaylist) ; une fois non-`"0"`, la playlist est inatteignable par toute autre RPC (voir cette section). |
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
| `position` | `int32` | Rang dans la playlist **à cette lecture**, de 1 à n. Ce n'est pas la valeur stockée (un `NUMERIC` creux, qu'un déplacement met au milieu de ses voisines) : ne pas la renvoyer au serveur, qui nomme les places par voisin (`MoveSongInPlaylist`). |
| `added_by_id` | `string` *(int64)* | `"0"` si non renseigné. |
| `created_at` | `string` *(int64)* | |
| `song` | [`SongDTO`](music-provider-service.md#songdto) | Détail complet du morceau. |

### `PlaylistMemberDTO`

Renvoyé par [`SetPlaylistMemberRole`](#setplaylistmemberrole).

| Champ | Type | Description |
| --- | --- | --- |
| `user_id` | `string` *(int64)* | |
| `display_name` | `string` | |
| `role` | `string` (`owner`\|`admin`\|`editor`\|`viewer`) | |
| `joined_at` | `string` *(int64)* | |

### `PlaylistOpDTO`

Une ligne `playlist_ops` : une mutation, à la revision qu'elle a produite.
Renvoyé par [`ListPlaylistOpsSince`](#listplaylistopssince).

| Champ | Type | Description |
| --- | --- | --- |
| `id` | `string` *(int64)* | |
| `playlist_id` | `string` *(int64)* | |
| `revision` | `string` *(int64)* | |
| `actor_id` | `string` *(int64)* | `"0"` si non renseigné — `SetPlaylistVisibility`/`SetPlaylistEditLicense`/`SetPlaylistMemberRole` n'ont pas de `CallerPublicIDField` (`policy.go`), donc l'intercepteur ne sait pas qui a appelé. |
| `op_type` | `string` (`rename`\|`add_song`\|`remove_song`\|`move_song`\|`visibility_change`\|`license_change`\|`member_change`\|`ownership_transfer`) | `create` existe dans l'enum Postgres mais n'est jamais écrit : `CreatePlaylist` ne journalise pas sa propre création (rien à rejouer avant qu'un client ait pu s'abonner). Pas de valeur `delete` non plus, volontairement — voir `DeletePlaylist` plus bas. |
| `payload` | `string` (JSON) | Forme dépendante de `op_type`, clés en `snake_case` (ce n'est **pas** du JSON protobuf) : `add_song`/`remove_song`/`move_song` → voir `appendPlaylistOp` (`internal/playlist/service.go`) ; `rename` → `{"name"}` (voir `RenamePlaylist`, même fichier) ; `visibility_change` → `{"visibility"}` ; `license_change` → `{"edit_license"}` ; `member_change` → `{"member_user_id","role"}` ; `ownership_transfer` → `{"new_owner_user_id","previous_owner_user_id"}` — ces quatre derniers via `appendOp` (`internal/playlist/repository.go`). |
| `created_at` | `string` *(int64)* | |

---

## `CreatePlaylist`

**Request** (`CreatePlaylistRequest`) — pas de `Require` OpenFGA sur cette
RPC (`policy.go`) : `owner_public_id` n'identifie que l'appelant, il n'y a
pas d'autre objet à vérifier.

| Champ | Type | Requis | Description |
| --- | --- | --- | --- |
| `owner_public_id` | `string` (UUID) | non | Peut être omis (rempli depuis la session). Ajouté comme membre `owner` dans la même transaction. |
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
| `PermissionDenied` | `owner_public_id` fourni ne correspond pas à la session. |
| `InvalidArgument` | `name` vide, ou `visibility`/`edit_license` hors des valeurs listées. |

---

## `SetPlaylistVisibility`

Ne prend pas de champ identifiant l'appelant (pas de `*_public_id` "caller"
dans `SetPlaylistVisibilityRequest`) : `can_change_visibility` (owner ou
admin) est vérifié par l'intercepteur à partir de la session directement,
sans passer par un champ du message. **Ce n'est plus l'écart que ce document
signalait avant l'intercepteur** (n'importe qui connaissant `playlist_id`
pouvait changer la visibilité) : un tiers reçoit désormais `PermissionDenied`
(`tests/playlist_editor/test_settings.py::test_non_owner_cannot_change_visibility`).

**Request** (`SetPlaylistVisibilityRequest`)

| Champ | Type | Description |
| --- | --- | --- |
| `playlist_public_id` | `string` (UUID, partie de l'URL) | |
| `visibility` | `string` (`public`\|`private`) | |

**Response** (`SetPlaylistVisibilityResponse`)

| Champ | Type | Description |
| --- | --- | --- |
| `playlist` | `PlaylistDTO` | |

**Erreurs**

| Code | Quand |
| --- | --- |
| `InvalidArgument` | `visibility` ni `public` ni `private`. |
| `PermissionDenied` | L'appelant n'est ni propriétaire ni admin de cette playlist, **ou** la playlist n'existe pas — sa `Requirement` (`policy.go`) ne porte pas `NotFound:true`, contrairement à [`GetPlaylist`](#getplaylist) : une playlist inconnue se comporte comme un refus de permission, pas comme un 404. |

---

## `SetPlaylistEditLicense`

Miroir exact de [`SetPlaylistVisibility`](#setplaylistvisibility) sur
l'autre wildcard indépendant (`open_edit`, voir
[§Visibilité et licence](#visibilité-et-licence-v23)) : même absence de
champ "caller", même permission `can_change_license` (owner ou admin, pas
propriétaire seul malgré ce que
[`docs/todo.md`](../todo.md) disait avant implémentation), même comportement
sur une playlist inconnue.

**Request** (`SetPlaylistEditLicenseRequest`)

| Champ | Type | Description |
| --- | --- | --- |
| `playlist_public_id` | `string` (UUID, partie de l'URL) | |
| `edit_license` | `string` (`everyone`\|`invited_only`) | |

**Response** (`SetPlaylistEditLicenseResponse`)

| Champ | Type | Description |
| --- | --- | --- |
| `playlist` | `PlaylistDTO` | |

**Erreurs**

| Code | Quand |
| --- | --- |
| `InvalidArgument` | `edit_license` ni `everyone` ni `invited_only`. |
| `PermissionDenied` | L'appelant n'est ni propriétaire ni admin de cette playlist, **ou** la playlist n'existe pas (même absence de `NotFound:true` que `SetPlaylistVisibility`). |

---

## `RenamePlaylist`

Même permission que [`SetPlaylistEditLicense`](#setplaylisteditlicense)
(`can_rename` : owner ou admin, pas propriétaire seul), même absence de
champ "caller". Trouvé manquant en auditant `playlist_ops` : l'enum Postgres
`playlist_op_type` avait `rename` depuis le tout début du schéma, jamais
produit faute de RPC.

**Request** (`RenamePlaylistRequest`)

| Champ | Type | Description |
| --- | --- | --- |
| `playlist_public_id` | `string` (UUID, partie de l'URL) | |
| `name` | `string` | Non vide. |

**Response** (`RenamePlaylistResponse`)

| Champ | Type | Description |
| --- | --- | --- |
| `playlist` | `PlaylistDTO` | |

**Erreurs**

| Code | Quand |
| --- | --- |
| `InvalidArgument` | `name` vide. |
| `PermissionDenied` | L'appelant n'est ni propriétaire ni admin de cette playlist, **ou** la playlist n'existe pas. |

---

## `AddSongToPlaylist`

Résout `deezer_song_id` via `MusicProviderService` (cache local `songs` si
déjà connu, sinon récupération depuis Deezer et mise en cache), puis
l'ajoute à la playlist.

**Request** (`AddSongToPlaylistRequest`)

| Champ | Type | Description |
| --- | --- | --- |
| `playlist_public_id` | `string` (UUID, partie de l'URL) | |
| `deezer_song_id` | `int64` | Id **Deezer** du morceau (pas `songs.id` interne). |
| `user_public_id` | `string` (UUID) | L'appelant — doit pouvoir voir **et** éditer la playlist (voir [§Visibilité et licence](#visibilité-et-licence-v23)). Peut être omis (rempli depuis la session). |
| `allow_duplicate` | `bool` | `false` (défaut) : refusé en `AlreadyExists` si le morceau est déjà dans la playlist, pour que l'app demande « l'ajouter quand même ? ». `true` : ajouté une fois de plus (le schéma accepte les doublons, ex. un DJ set qui repasse un morceau). |

**Response** (`AddSongToPlaylistResponse`)

| Champ | Type | Description |
| --- | --- | --- |
| `playlist` | `PlaylistDTO` | `song_count`/`total_duration_seconds`/`revision` mis à jour. |
| `songs` | `PlaylistSongDTO[]` | **Toute** la playlist après l'ajout, dans l'ordre (avant : la seule ligne ajoutée), comme `RemoveSongFromPlaylist` : le client remplace sa liste et voit du même coup les changements des autres. |

**Erreurs**

| Code | Quand |
| --- | --- |
| `InvalidArgument` | `deezer_song_id <= 0`. |
| `PermissionDenied` | L'appelant ne peut pas éditer cette playlist (visibilité ou `edit_license`), **ou la playlist n'existe pas** — sa `Requirement` (`policy.go`) ne porte pas `NotFound:true`, donc une playlist inconnue se comporte comme un refus, pas comme un 404 (voir [`RemoveSongFromPlaylist`](#removesongfromplaylist), même mécanisme, vérifié). |
| `AlreadyExists` | Ce morceau est déjà dans la playlist et `allow_duplicate` est faux. Vérifié **après** le verrou de la playlist (`BumpPlaylistRevision`) : deux ajouts simultanés du même morceau sont sérialisés et le second reçoit cette erreur, plutôt que de créer un doublon que personne n'a demandé. |
| `Internal` | Échec de récupération du morceau depuis Deezer. |

---

## `RemoveSongFromPlaylist`

Même garde d'édition qu'`AddSongToPlaylist`.

**Request** (`RemoveSongFromPlaylistRequest`)

| Champ | Type | Description |
| --- | --- | --- |
| `playlist_public_id` | `string` (UUID, partie de l'URL) | |
| `playlist_song_id` | `int64` (partie de l'URL) | Id de la ligne `playlist_songs` (pas `deezer_song_id` ni `song_id`) — **pas** un `*_public_id` : aucune permission ne le vérifie directement, sa portée vient de la requête SQL ("appartient-il à cette playlist ?"). |
| `user_public_id` | `string` (UUID, `?user_public_id=`) | Peut être omis (rempli depuis la session). |

**Response** (`RemoveSongFromPlaylistResponse`)

| Champ | Type | Description |
| --- | --- | --- |
| `playlist` | `PlaylistDTO` | Compteurs décrémentés. |
| `songs` | `PlaylistSongDTO[]` | **Tous** les morceaux restants (pas juste le retiré), pour que le client resynchronise sans un second appel. |

**Erreurs**

| Code | Quand |
| --- | --- |
| `InvalidArgument` | `playlist_song_id <= 0`. |
| `PermissionDenied` | L'appelant ne peut pas éditer cette playlist, **ou la playlist n'existe pas** (même absence de `NotFound:true` qu'[`AddSongToPlaylist`](#addsongtoplaylist) — vérifié : `tests/playlist_editor/test_not_found.py::test_remove_song_from_unknown_playlist_is_denied`). |
| `NotFound` | `playlist_song_id` n'appartient pas à cette playlist (la playlist, elle, existe et est éditable par l'appelant). |

---

## `MoveSongInPlaylist`

Place `playlist_song_id` juste après `after_playlist_song_id` (`0` = en tête).
Même garde d'édition qu'`AddSongToPlaylist` ; même transaction en trois temps
(`move_song` dans `playlist_ops`).

La place est **relative**, sans revision de base : « après Y » garde son sens
quand d'autres ont modifié la liste ailleurs entre-temps, alors qu'un contrôle
de revision refuserait tout déplacement fait pendant qu'un autre édite. Le seul
refus est `NotFound`, quand le morceau ou son voisin a été retiré. Deux
déplacements du même morceau sont sérialisés par le verrou ; le second gagne.

Seule la ligne déplacée est écrite : sa position devient
`(voisin + suivant) * 0.5`, `voisin + 1` en fin de liste, `premier - 1` en
tête. La multiplication garde le `NUMERIC` exact (une division l'arrondirait),
donc deux positions ne se rejoignent jamais et rien n'a besoin d'être
renuméroté.

**Request** (`MoveSongInPlaylistRequest`)

| Champ | Type | Description |
| --- | --- | --- |
| `playlist_id` | `int64` (partie de l'URL) | |
| `playlist_song_id` | `int64` (partie de l'URL) | La ligne à déplacer (`PlaylistSongDTO.id`). |
| `after_playlist_song_id` | `int64` | La ligne qu'elle doit suivre, `0` pour la mettre en tête. |
| `user_id` | `int64` | L'appelant. |

**Response** (`MoveSongInPlaylistResponse`)

| Champ | Type | Description |
| --- | --- | --- |
| `playlist` | `PlaylistDTO` | `revision` incrémentée. |
| `songs` | `PlaylistSongDTO[]` | Toute la playlist après le déplacement, dans l'ordre. |

**Erreurs**

| Code | Quand |
| --- | --- |
| `InvalidArgument` | `playlist_song_id <= 0`, `after_playlist_song_id < 0`, ou les deux égaux. |
| `NotFound` | Le morceau ou son voisin n'est plus dans cette playlist (retiré entre-temps). |
| `PermissionDenied` | L'appelant ne peut pas éditer cette playlist. |

---

## `GetPlaylist`

**Request** (`GetPlaylistRequest`)

| Champ | Type | Requis | Description |
| --- | --- | --- | --- |
| `playlist_public_id` | `string` (UUID, partie de l'URL) | oui | |
| `viewer_public_id` | `string` (UUID, `?viewer_public_id=`) | non | Doit pouvoir voir la playlist si elle est privée. Peut être omis (rempli depuis la session). |

**Response** (`GetPlaylistResponse`)

| Champ | Type | Description |
| --- | --- | --- |
| `playlist` | `PlaylistDTO` | |
| `songs` | `PlaylistSongDTO[]` | Triés par position. |
| `viewer_can_edit_songs` | `bool` | `playlist#can_edit_songs` pour l'appelant — la même question que l'intercepteur pose avant un ajout, un déplacement ou un retrait — pour que l'app n'affiche ces commandes qu'à qui peut s'en servir. `false` si OpenFGA ne répond pas (la lecture n'échoue pas pour autant). |

**Erreurs**

| Code | Quand |
| --- | --- |
| `PermissionDenied` | `viewer_public_id` fourni ne correspond pas à la session. |
| `NotFound` | Playlist inexistante, **ou** privée et le viewer n'y a pas accès — une seule erreur pour les deux cas (`NotFound:true` sur cette `Requirement`, contrairement aux RPC d'écriture plus haut : pas de `403` qui confirmerait l'existence à un outsider). |

---

## `ListPlaylists`

Toute playlist que l'appelant peut voir : les siennes (propriétaire, admin,
éditeur ou simple viewer — n'importe quel rôle), plus **toutes** les
playlists publiques, tous propriétaires confondus.

Pas de champ `playlist_public_id` : contrairement à toutes les autres RPC de
ce service, il n'y a pas un objet unique à vérifier avant de lancer le
handler. L'autorisation **est** la requête — `ListObjects(can_view)` côté
OpenFGA rend exactement les ids sur lesquels l'appelant a `can_view`, et
Postgres se contente d'hydrater ces ids (jamais l'inverse : reconstruire
« owner OR admin OR ... OR public » en SQL serait une deuxième copie de
`can_view` qui pourrait diverger du modèle sans que rien ne le signale).
Une playlist tout juste supprimée disparaît de la liste au prochain appel
(le filtre `deleted_at IS NULL` s'applique à l'hydratation, pas à
`ListObjects` — voir `DeletePlaylist` plus bas sur pourquoi ses tuples
survivent).

Pas de pagination : comme `GetMusicEvents`, la réponse est la liste
complète.

**Request** (`ListPlaylistsRequest`)

| Champ | Type | Requis | Description |
| --- | --- | --- | --- |
| `viewer_public_id` | `string` (UUID, `?viewer_public_id=`) | non | Peut être omis (rempli depuis la session) ; l'appelant ne peut lister que ce que LUI peut voir, jamais un autre utilisateur. |

**Response** (`ListPlaylistsResponse`)

| Champ | Type | Description |
| --- | --- | --- |
| `playlists` | `PlaylistDTO[]` | Triées par `created_at` décroissant (la plus récente en premier). Pas de `songs` — un `GetPlaylist` par playlist pour le détail. |

**Erreurs**

Aucune spécifique à cette RPC : un appelant sans aucune playlist visible
reçoit `playlists: []`, pas une erreur.

---

## `DeletePlaylist`

Soft-delete (`deleted_at`). **Propriétaire seulement** : `can_delete` n'inclut
pas `admin`, contrairement à `can_manage_members`/`can_set_cover`/`can_change_visibility`
— un admin gère la playlist au quotidien mais ne peut pas la faire
disparaître.

Pas de cascade : aucune ligne `playlist_songs`/`playlist_members`/`playlist_ops`
n'est touchée, et aucune tuple OpenFGA n'est retirée. Les deux sont inutiles :
`deleted_at IS NULL` filtre déjà toute lecture **et** toute résolution
d'UUID public (`GetPlaylistIDByPublicID`), donc la playlist devient
inatteignable par **toutes** les autres RPC dès ce commit — l'intercepteur
ne peut même plus résoudre son `playlist_public_id` pour poser une question
au graphe. Une deuxième suppression échoue donc en `PermissionDenied`
(l'intercepteur ne peut pas résoudre l'id), pas en une erreur "déjà
supprimée" distincte.

**Request** (`DeletePlaylistRequest`)

| Champ | Type | Description |
| --- | --- | --- |
| `playlist_public_id` | `string` (UUID, partie de l'URL) | |

**Response** (`DeletePlaylistResponse`)

| Champ | Type | Description |
| --- | --- | --- |
| `playlist` | `PlaylistDTO` | `deleted_at` désormais renseigné. |

**Erreurs**

| Code | Quand |
| --- | --- |
| `PermissionDenied` | L'appelant n'est pas le propriétaire, **ou** la playlist n'existe pas ou est déjà supprimée (pas de `NotFound:true` sur cette `Requirement`). |

---

## `TransferPlaylistOwnership`

Passe la propriété à un membre **existant** (n'importe quel rôle sauf
`owner`, ce qui est de toute façon le seul rôle possible dans le sens
inverse). **Propriétaire seulement** (`can_transfer_ownership`, même
restriction que `can_delete`).

**L'ancien propriétaire devient `admin`**, pas retiré de la playlist ni sans
rôle : il garde la gestion complète au quotidien (inviter, changer la
visibilité/licence/cover, gérer les rôles des autres membres) mais perd
`can_delete` et `can_transfer_ownership` — décision produit, pas une
contrainte du modèle, qui n'impose rien sur ce que devient l'ancien
propriétaire.

**Request** (`TransferPlaylistOwnershipRequest`)

| Champ | Type | Description |
| --- | --- | --- |
| `playlist_public_id` | `string` (UUID, partie de l'URL) | |
| `new_owner_user_public_id` | `string` (UUID) | Doit déjà être membre de la playlist (n'importe quel rôle). |
| `current_owner_user_public_id` | `string` (UUID) | Peut être omis (rempli depuis la session). |

**Response** (`TransferPlaylistOwnershipResponse`)

| Champ | Type | Description |
| --- | --- | --- |
| `playlist` | `PlaylistDTO` | `owner_id` mis à jour. |

**Erreurs**

| Code | Quand |
| --- | --- |
| `InvalidArgument` | `new_owner_user_public_id` égale l'appelant (on ne peut pas se transférer la propriété à soi-même). |
| `PermissionDenied` | L'appelant n'est pas le propriétaire (ou la playlist n'existe pas). |
| `NotFound` | `new_owner_user_public_id` n'existe pas (cette `Requirement` porte `NotFound:true`), **ou** existe mais n'est pas membre de cette playlist — indistinguables : la deuxième condition est vérifiée par la requête SQL, pas par l'intercepteur. |

---

## `InviteToPlaylist`

Ajoute l'invité aux membres d'une playlist, pour qu'il puisse la trouver si
elle est privée et l'éditer si sa licence est `invited_only`.
Propriétaire seulement ; pas de flux d'acceptation séparé (comme
`EventService.InviteToEvent`).

**Request** (`InviteToPlaylistRequest`)

| Champ | Type | Description |
| --- | --- | --- |
| `playlist_public_id` | `string` (UUID, partie de l'URL) | |
| `inviter_user_public_id` | `string` (UUID) | Doit être le propriétaire. Peut être omis (rempli depuis la session). |
| `invitee_user_public_id` | `string` (UUID) | Doit exister. |

**Response** (`InviteToPlaylistResponse`) — vide.

**Erreurs**

| Code | Quand |
| --- | --- |
| `PermissionDenied` | L'appelant n'est pas le propriétaire (ou la playlist n'existe pas), **ou** `invitee_user_public_id` n'existe pas — les deux `Requirement` de cette RPC (`policy.go`) ne portent pas `NotFound:true` : une playlist ou un invité inconnu remonte comme un refus, pas comme un 404 (même raisonnement que `UserService.SendFriendRequest`). |

---

## `SetPlaylistMemberRole`

Change le rôle d'un membre **existant** (`admin`\|`editor`\|`viewer` —
jamais `owner`, voir Erreurs). Propriétaire ou admin
(`can_manage_members`) ; la requête SQL exclut délibérément la ligne
`owner` (`db/query/playlists.sql`), donc **personne** ne peut changer le
rôle du propriétaire par cette route, pas même lui-même — réassigner la
propriété est `can_transfer_ownership`, une opération séparée réservée au
propriétaire (pas encore de RPC, [`docs/todo.md`](../todo.md)).

**Request** (`SetPlaylistMemberRoleRequest`)

| Champ | Type | Description |
| --- | --- | --- |
| `playlist_public_id` | `string` (UUID, partie de l'URL) | |
| `member_user_public_id` | `string` (UUID, partie de l'URL) | Le membre dont on change le rôle. Doit exister. |
| `role` | `string` (`admin`\|`editor`\|`viewer`) | |

**Response** (`SetPlaylistMemberRoleResponse`)

| Champ | Type | Description |
| --- | --- | --- |
| `member` | `PlaylistMemberDTO` | |

**Erreurs**

| Code | Quand |
| --- | --- |
| `InvalidArgument` | `role` vaut `owner`, ou une autre valeur hors de la liste. |
| `PermissionDenied` | L'appelant n'est ni propriétaire ni admin de cette playlist (ou la playlist n'existe pas). |
| `NotFound` | `member_user_public_id` n'existe pas (cette `Requirement`-là porte `NotFound:true`, contrairement à celle sur la playlist), **ou** la cible n'est pas membre de cette playlist, **ou** la cible est le propriétaire — ces trois cas sont indistinguables : la requête SQL les traite tous comme "aucune ligne à mettre à jour". |

---

## `SetPlaylistCover`

Même mécanique que `UserService.UploadAvatar` — voir
[user-service.md §Avatar](user-service.md#avatar) pour le détail du
pipeline `image-service` et de la transaction. Propriétaire seulement.

**Request** (`SetPlaylistCoverRequest`)

| Champ | Type | Description |
| --- | --- | --- |
| `playlist_public_id` | `string` (UUID, partie de l'URL) | |
| `user_public_id` | `string` (UUID) | Doit être le propriétaire. Peut être omis (rempli depuis la session). |
| `image_data` | `bytes` (base64 en JSON) | |
| `content_type` | `string` | `image/png` \| `image/jpeg` \| `image/webp` uniquement. |

**Response** (`SetPlaylistCoverResponse`)

| Champ | Type | Description |
| --- | --- | --- |
| `playlist` | `PlaylistDTO` | `cover_storage_key` pointe vers le nouveau thumbnail. |

**Erreurs**

| Code | Quand |
| --- | --- |
| `InvalidArgument` | `content_type` non supporté ; `image_data` vide, > 5 Mio, ou octets qui ne décodent pas comme une image. |
| `PermissionDenied` | L'appelant n'est pas le propriétaire, **ou la playlist n'existe pas** — pas de `NotFound:true` sur cette `Requirement` (vérifié : `tests/playlist_editor/test_cover.py::test_set_cover_of_an_unknown_playlist_is_denied`, 403 pas 404). |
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
| `playlist_public_id` | `string` (UUID, partie de l'URL) | |
| `user_public_id` | `string` (UUID, `?user_public_id=`) | Doit être le propriétaire. Peut être omis (rempli depuis la session). |

**Response** (`DeletePlaylistCoverResponse`)

| Champ | Type | Description |
| --- | --- | --- |
| `playlist` | `PlaylistDTO` | `cover_storage_key` vide. |

**Erreurs**

| Code | Quand |
| --- | --- |
| `PermissionDenied` | L'appelant n'est pas le propriétaire, **ou la playlist n'existe pas** (même `Requirement` sans `NotFound:true` que [`SetPlaylistCover`](#setplaylistcover)). |

---

## `ListPlaylistOpsSince`

Rejoue le journal `playlist_ops` pour qu'un client reconnecté rattrape les
mutations manquées sans tout recharger : `revision` est sans trou (voir
[§Concurrence](#concurrence)), donc recevoir `since_revision+1..N` prouve que
rien n'a été manqué entre-temps. Même garde que [`GetPlaylist`](#getplaylist)
(`playlist#can_view`) : le journal n'est pas plus exposé que la playlist
elle-même.

**Request** (`ListPlaylistOpsSinceRequest`)

| Champ | Type | Requis | Description |
| --- | --- | --- | --- |
| `playlist_public_id` | `string` (UUID, partie de l'URL) | oui | |
| `since_revision` | `int64` (`?since_revision=`) | non | Exclusif : ne renvoie que les ops de revision strictement supérieure. `0` (défaut) = tout l'historique. |
| `viewer_public_id` | `string` (UUID, `?viewer_public_id=`) | non | Peut être omis (rempli depuis la session). |

**Response** (`ListPlaylistOpsSinceResponse`)

| Champ | Type | Description |
| --- | --- | --- |
| `ops` | `PlaylistOpDTO[]` | Triées par `revision` croissante. |

**Erreurs**

| Code | Quand |
| --- | --- |
| `PermissionDenied` | `viewer_public_id` fourni ne correspond pas à la session. |
| `NotFound` | Playlist inexistante, ou privée et non visible pour le viewer (même comportement que `GetPlaylist`, `NotFound:true`). |

---

## Visibilité et licence (V.2.3)

Même logique que Track Vote (`EventService`) : `visibility`
`public`/`private`, défaut `public` ; en `private`, seul le propriétaire, un
admin, ou un membre invité (`playlist_members`, via `InviteToPlaylist`) peut
trouver/lire la playlist. `edit_license` `everyone` (défaut — mais n'ouvre
l'édition qu'à qui peut déjà **voir** la playlist, `can_edit_songs = can_view
AND open_edit`, donc une playlist privée avec `edit_license="everyone"` reste
réservée à ses membres, voir `authz/model.fga` et
`tests/playlist_editor/test_edit_license.py::test_open_edit_license_does_not_override_private_visibility`)
ou `invited_only` (il faut être membre, admin ou propriétaire).

Vérifié par l'intercepteur à partir du graphe OpenFGA
(`playlist#can_view`/`playlist#can_edit_songs`,
[`docs/authz-enforcement.md`](../authz-enforcement.md)), **pas** en Go :
`internal/playlist/access.go` ne contient plus que de la validation d'entrée
(`validEditLicense`, `validCoverUpload`) depuis que les anciennes fonctions
`canViewPlaylist`/`canEditPlaylist` ont été retirées au profit du graphe —
elles ne connaissaient que "propriétaire ou membre" et ne géraient donc pas
correctement les rôles `admin`/`editor` que le modèle distingue.

## Concurrence

Exigence explicite du sujet. Chaque mutation (`AddSongToPlaylist`,
`RemoveSongFromPlaylist`, `MoveSongInPlaylist`) verrouille d'abord la ligne `playlists`
(`BumpPlaylistRevision`, `UPDATE ... RETURNING revision`), ce qui sérialise
les éditeurs concurrents et rend `revision` sans trou, puis journalise le
changement dans `playlist_ops` (`AppendPlaylistOp`) à cette revision —
exactement le schéma documenté en tête de `db/query/playlists.sql`.
`ListPlaylistOpsSince` (déjà en SQL) permettrait à un client reconnecté de
rejouer la queue plutôt que de tout recharger ; pas encore exposé en RPC
(pas demandé par le sujet, qui ne décrit pas de mode hors-ligne/reconnexion
pour ce service).

Les trois mutations répondent avec **toute** la playlist, et l'app la relit
toutes les 5 s tant que sa page est ouverte (pas encore de flux, `docs/todo.md`
§5). Une réponse plus ancienne que ce que l'app affiche (sa `revision` est
plus petite) est ignorée, ce qui règle l'ordre d'arrivée des réponses.
