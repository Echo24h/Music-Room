# `UserService` — V.1 Profil, préférences musicales, réseau social

Implémenté dans `internal/user/service.go` (+ `access.go` pour la
visibilité et la validation d'upload). Distinct de
`internal/user/repository.go`, qui sert les besoins internes de
`Register`/`OAuthLogin` (`AuthService`) et n'est exposé par aucune RPC.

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
| [`GetUser`](#getuser) | `GET /v1/users/{public_id}` | Profil, filtré par visibilité |
| [`UpdateUserProfile`](#updateuserprofile) | `PATCH /v1/users/{user_public_id}/profile` | Écrit le profil et sa visibilité par champ |
| [`SetMusicPreferences`](#setmusicpreferences) | `PUT /v1/users/{user_public_id}/music-preferences` | Remplace les préférences musicales |
| [`UploadAvatar`](#uploadavatar) | `POST /v1/users/{user_public_id}/avatar` | Pose/remplace l'avatar |
| [`DeleteAvatar`](#deleteavatar) | `DELETE /v1/users/{user_public_id}/avatar` | Retire l'avatar |
| [`GetFriends`](#getfriends) | `GET /v1/users/{user_public_id}/friends` | Liste d'amis |
| [`GetFriend`](#getfriend) | `GET /v1/friends/{id}` | Détail d'un ami |
| [`SendFriendRequest`](#sendfriendrequest) | `POST /v1/users/{requester_public_id}/friend-requests` | Envoie une demande d'ami |
| [`ListFriendRequests`](#listfriendrequests) | `GET /v1/users/{user_public_id}/friend-requests` | Demandes en attente |
| [`AcceptFriendRequest`](#acceptfriendrequest) | `POST /v1/friend-requests/{request_id}/accept` | Accepte une demande |
| [`DeclineFriendRequest`](#declinefriendrequest) | `POST /v1/friend-requests/{request_id}/decline` | Refuse une demande |
| [`BlockUser`](#blockuser) | `POST /v1/users/{blocker_public_id}/blocks` | Bloque un utilisateur |
| [`UnblockUser`](#unblockuser) | `DELETE /v1/users/{blocker_public_id}/blocks/{blocked_public_id}` | Débloque |
| [`ListBlockedUsers`](#listblockedusers) | `GET /v1/users/{blocker_public_id}/blocks` | Liste des comptes bloqués |

## Types

### `UserDTO`

Renvoyé par `GetUser`, `UpdateUserProfile`, `UploadAvatar`, `DeleteAvatar`.
Représente le profil **tel que vu par un viewer donné** : un champ caché
par sa visibilité revient à sa valeur zéro plutôt que d'être omis (voir
[§Visibilité](#visibilité-du-profil) plus bas).

| Champ | Type | Description |
| --- | --- | --- |
| `id` | `string` *(int64)* | Id interne. |
| `public_id` | `string` (UUID hex, sans tirets) | Id exposé publiquement. |
| `display_name` | `string` | Toujours visible (comme le pseudo d'un compte). |
| `avatar_storage_key` | `string` | Vide si pas d'avatar. Sinon, chemin à concaténer à `GET /media/` pour obtenir l'image (voir [§Avatar](#avatar)). |
| `first_name` | `string` | Vide si non renseigné ou masqué pour ce viewer. |
| `last_name` | `string` | Idem. |
| `bio` | `string` | Idem. |
| `birth_date` | `string` (`YYYY-MM-DD`) | Idem. |
| `city` | `string` | Idem — régi par `location_visibility`. |
| `country_code` | `string` (ISO 3166-1 alpha-2) | Idem — régi par `location_visibility`. |
| `phone_number` | `string` | Idem. |
| `first_name_visibility` | `string` (`public`\|`friends`\|`private`) | Visibilité configurée — **toujours renvoyée**, même si le champ qu'elle protège est masqué. |
| `last_name_visibility` | `string` | |
| `bio_visibility` | `string` | |
| `birth_date_visibility` | `string` | |
| `location_visibility` | `string` | Couvre `city` **et** `country_code` ensemble. |
| `phone_visibility` | `string` | |
| `preferences_visibility` | `string` | |
| `music_preferences` | `MusicPreferenceDTO[]` | Liste vide si masquée par `preferences_visibility`. |

### `MusicPreferenceDTO`

| Champ | Type | Description |
| --- | --- | --- |
| `deezer_genre_id` | `string` *(int64)* | Id de genre côté Deezer (`GET /genre`, proxifié et caché par Redis côté client — pas une RPC de ce backend). |
| `genre_name` | `string` | Libellé affiché, capturé au moment de l'écriture (pas rejoint dynamiquement sur Deezer). |
| `weight` | `int32` (1 à 5) | Force de la préférence. |

### `FriendDTO`

Renvoyé par `GetFriends` et `GetFriend`. Toujours entièrement rempli (pas de
filtrage par visibilité entre amis confirmés).

| Champ | Type | Description |
| --- | --- | --- |
| `id` | `string` *(int64)* | |
| `public_id` | `string` (UUID hex) | |
| `display_name` | `string` | |
| `avatar_storage_key` | `string` | Vide si pas d'avatar. |
| `friends_since_unix` | `string` *(int64)* | Timestamp Unix de création de l'amitié (`friendships.created_at`). |

### `FriendRequestDTO`

Renvoyé par `SendFriendRequest` et `ListFriendRequests`.

| Champ | Type | Description |
| --- | --- | --- |
| `id` | `string` *(int64)* | |
| `requester_id` | `string` *(int64)* | Qui a envoyé la demande. |
| `addressee_id` | `string` *(int64)* | Qui doit y répondre. |
| `status` | `string` (`pending`\|`accepted`\|`declined`\|`cancelled`) | `cancelled` : la demande a été annulée par un blocage (voir [`BlockUser`](#blockuser)), pas par l'un des deux utilisateurs. |
| `message` | `string` | Message joint à l'envoi ; vide si aucun. |
| `created_at` | `string` *(int64)* | Timestamp Unix. |

### `BlockedUserDTO`

Renvoyé par `ListBlockedUsers`.

| Champ | Type | Description |
| --- | --- | --- |
| `id` | `string` *(int64)* | L'utilisateur **bloqué** (pas celui qui bloque). |
| `public_id` | `string` (UUID hex) | |
| `display_name` | `string` | |
| `blocked_at_unix` | `string` *(int64)* | Timestamp Unix du blocage. |

---

## `GetUser`

Lit un profil, filtré champ par champ selon la relation entre `viewer_id`
et `id` — c'est cette RPC qui implémente les "3 niveaux de confidentialité"
du sujet (`public`/`friends`/`private`, voir
[§Visibilité](#visibilité-du-profil)).

**Request** (`GetUserRequest`)

| Champ | Type | Requis | Description |
| --- | --- | --- | --- |
| `id` | `int64` (partie de l'URL) | oui | Utilisateur consulté. |
| `viewer_id` | `int64` (`?viewer_id=`) | non | `0` (ou absent) = viewer anonyme : seuls les champs `public` passent, comme pour un stranger. |

**Response** (`GetUserResponse`)

| Champ | Type | Description |
| --- | --- | --- |
| `user` | `UserDTO` | |

**Erreurs**

| Code | Quand |
| --- | --- |
| `InvalidArgument` | `id <= 0`. |
| `NotFound` | Aucun utilisateur actif avec cet id (compte supprimé compris). |

### Visibilité du profil

Trois niveaux (`user_profiles.*_visibility`, un enum par champ) : `public`,
`friends`, `private`. La relation viewer↔profil (`access.go:relationFor`) :

| Relation | Condition |
| --- | --- |
| `self` | `viewer_id == id` (et `viewer_id != 0`) — voit **toujours tout**, quelle que soit la visibilité configurée. |
| `friend` | `viewer_id != id`, et `friendships` contient la paire (`AreFriends`). |
| `stranger` | tout le reste, y compris `viewer_id == 0` (anonyme). |

Un champ passe si `visibility == public`, ou si `visibility == friends` **et**
`relation == friend`, ou si `relation == self` (`access.go:visibleTo`).
`private` ne passe qu'en `self`.

**Valeurs par défaut** (avant tout appel à `UpdateUserProfile` — aucune
ligne `user_profiles` n'est créée à l'inscription) :

| Champ | Défaut |
| --- | --- |
| `first_name_visibility` | `friends` |
| `last_name_visibility` | `friends` |
| `bio_visibility` | `public` |
| `birth_date_visibility` | `private` |
| `location_visibility` | `friends` |
| `phone_visibility` | `private` |
| `preferences_visibility` | `public` |

---

## `UpdateUserProfile`

Met à jour le profil et/ou sa visibilité, par le propriétaire uniquement
(implicite : `user_id` c'est le viewer, toujours vu en `self`). Upsert :
crée la ligne `user_profiles` au premier appel.

**Request** (`UpdateUserProfileRequest`) — **mise à jour partielle.** Les
sept champs du profil sont `optional` (présence explicite) :

- **absent** (non envoyé, ou omis du JSON) : la colonne est inchangée ;
- **présent et vide** (`""`) : la colonne est **effacée** (NULL) ;
- **présent avec une valeur** : la colonne prend cette valeur.

Côté SQL, `db/query/profiles.sql:UpsertUserProfile` reçoit un booléen
`set_<champ>` par champ, en plus de sa valeur, au lieu de l'ancien
`COALESCE(param, colonne_actuelle)` qui ne permettait jamais de vider un champ.
Les visibilités restent des chaînes simples où `""` veut dire « inchangé » :
une portée a toujours une valeur.

| Champ | Type | Description |
| --- | --- | --- |
| `user_id` | `int64` (partie de l'URL) | Propriétaire du profil. |
| `first_name` | `optional string` | |
| `last_name` | `optional string` | |
| `bio` | `optional string` | |
| `birth_date` | `optional string` (`YYYY-MM-DD`) | Rejeté (`InvalidArgument`) si non vide et mal formé ; `""` l'efface. |
| `city` | `optional string` | |
| `country_code` | `optional string` | Contrainte base : deux lettres majuscules (`user_profiles_country_code_check`) — violée, `InvalidArgument`. `""` l'efface. |
| `phone_number` | `optional string` | |
| `first_name_visibility` | `string` (`public`\|`friends`\|`private`) | |
| `last_name_visibility` | `string` | |
| `bio_visibility` | `string` | |
| `birth_date_visibility` | `string` | |
| `location_visibility` | `string` | |
| `phone_visibility` | `string` | |
| `preferences_visibility` | `string` | |

**Response** (`UpdateUserProfileResponse`)

| Champ | Type | Description |
| --- | --- | --- |
| `user` | `UserDTO` | Vu en `self` : rien n'est masqué. |

**Erreurs**

| Code | Quand |
| --- | --- |
| `InvalidArgument` | `user_id <= 0` ; une valeur de `*_visibility` hors de `public`/`friends`/`private` ; `birth_date` mal formée. |
| `NotFound` | `user_id` inexistant. |

---

## `SetMusicPreferences`

Remplace **tout** l'ensemble de préférences (delete + reinsert dans une
transaction) — ce n'est jamais un ajout ni une mise à jour d'une seule
préférence : le client renvoie l'état complet de son sélecteur de genres à
chaque appel.

**Request** (`SetMusicPreferencesRequest`)

| Champ | Type | Description |
| --- | --- | --- |
| `user_id` | `int64` (partie de l'URL) | |
| `preferences` | `MusicPreferenceDTO[]` | `deezer_genre_id` et `genre_name` obligatoires (mais `id` du DTO n'est pas utilisé en entrée) ; `weight` doit être entre 1 et 5. Liste vide = tout effacer. |

**Response** (`SetMusicPreferencesResponse`)

| Champ | Type | Description |
| --- | --- | --- |
| `preferences` | `MusicPreferenceDTO[]` | Relu en base après écriture, trié par `weight` décroissant puis nom de genre. |

**Erreurs**

| Code | Quand |
| --- | --- |
| `InvalidArgument` | `user_id <= 0` ; un élément a `deezer_genre_id <= 0` ou `weight` hors `[1,5]`. |
| `NotFound` | `user_id` inexistant. |

---

## `UploadAvatar`

**Request** (`UploadAvatarRequest`)

| Champ | Type | Description |
| --- | --- | --- |
| `user_id` | `int64` (partie de l'URL) | |
| `image_data` | `bytes` (base64 en JSON) | L'image originale, telle qu'envoyée par le client. |
| `content_type` | `string` | `image/png` \| `image/jpeg` \| `image/webp` uniquement. |

**Response** (`UploadAvatarResponse`)

| Champ | Type | Description |
| --- | --- | --- |
| `user` | `UserDTO` | `avatar_storage_key` pointe vers le nouveau thumbnail. |

**Erreurs**

| Code | Quand |
| --- | --- |
| `InvalidArgument` | `user_id <= 0` ; `content_type` non supporté ; `image_data` vide ou > 5 Mio ; ou octets qui ne décodent pas comme une image (refusés par `image-service`). |
| `NotFound` | `user_id` inexistant. |
| `Internal` | `image-service` injoignable, ou échec d'écriture disque/base. |

### Avatar

`internal/media/` envoie `image_data` au `image-service` Rust (`POST
/resize`, docker-compose) pour produire un thumbnail carré de 512×512
(toujours en PNG — c'est ce que `image-service` encode systématiquement,
quel que soit le format d'entrée). L'original et le thumbnail sont stockés
comme deux lignes `images` (`variant='original'`/`'thumb'`, liées par
`source_image_id`, requis par la contrainte
`images_variant_source_check`) et deux fichiers sous
`APP_IMAGE_STORAGE_DIR`, puis `user_profiles.avatar_image_id` pointe sur le
thumbnail.

Remplacer un avatar existant supprime l'ancien : ses deux lignes `images`
**et** ses deux fichiers. Les nouveaux fichiers sont écrits **avant** le
commit de la transaction (une ligne `images` ne doit jamais pointer vers un
fichier qui n'existe pas encore) ; les anciens fichiers ne sont supprimés
qu'**après** (un rollback ne doit jamais laisser le profil sans avatar
valide).

Pas d'objet S3/MinIO dans ce projet : les fichiers sont servis tels quels
par le backend sous `GET /media/{avatar_storage_key}`.

---

## `DeleteAvatar`

Retire l'avatar courant. Idempotent : appeler sans avatar existant reste un
succès.

**Request** (`DeleteAvatarRequest`)

| Champ | Type | Description |
| --- | --- | --- |
| `user_id` | `int64` (partie de l'URL) | |

**Response** (`DeleteAvatarResponse`)

| Champ | Type | Description |
| --- | --- | --- |
| `user` | `UserDTO` | `avatar_storage_key` vide. |

**Erreurs**

| Code | Quand |
| --- | --- |
| `InvalidArgument` | `user_id <= 0`. |
| `NotFound` | `user_id` inexistant. |

---

## `GetFriends`

Liste des amis de `user_id`. Pas de filtrage par visibilité : être dans la
liste d'amis de quelqu'un n'est pas lui-même un champ soumis à
`*_visibility` (écart potentiel — voir la note d'authentification globale,
n'importe qui connaissant `user_id` peut appeler cette RPC).

**Request** (`GetFriendsRequest`)

| Champ | Type | Description |
| --- | --- | --- |
| `user_id` | `int64` (partie de l'URL) | |

**Response** (`GetFriendsResponse`)

| Champ | Type | Description |
| --- | --- | --- |
| `friends` | `FriendDTO[]` | Triés par `display_name`. Liste vide si aucun ami. |

**Erreurs**

| Code | Quand |
| --- | --- |
| `InvalidArgument` | `user_id <= 0`. |

---

## `GetFriend`

Détail d'**un** ami, scopé aux propres amitiés de `viewer_id` — "pas mon
ami" et "n'existe pas" reviennent tous les deux en `NotFound`, comme
`PlaylistService.GetPlaylist` confond "playlist privée" et "playlist
inexistante".

**Request** (`GetFriendRequest`)

| Champ | Type | Requis | Description |
| --- | --- | --- | --- |
| `id` | `int64` (partie de l'URL) | oui | L'ami consulté. |
| `viewer_id` | `int64` (`?viewer_id=`) | oui | Celui qui consulte — contrairement à `GetUser`, `0` n'est pas une valeur valable ici (on ne peut pas être "l'ami" de personne). |

**Response** (`GetFriendResponse`)

| Champ | Type | Description |
| --- | --- | --- |
| `friend` | `FriendDTO` | |

**Erreurs**

| Code | Quand |
| --- | --- |
| `InvalidArgument` | `id <= 0` ou `viewer_id <= 0`. |
| `NotFound` | `id` n'existe pas, ou n'est pas ami avec `viewer_id`. |

---

## `SendFriendRequest`

Envoie une demande d'ami. Vérifie, dans l'ordre : pas déjà amis, pas de
blocage (`user_blocks`) dans un sens ou l'autre, puis laisse l'index unique
partiel `friend_requests_one_open_per_pair` rejeter une demande croisée
(A→B pendant que B→A est en attente).

**Request** (`SendFriendRequestRequest`)

| Champ | Type | Description |
| --- | --- | --- |
| `requester_id` | `int64` (partie de l'URL) | Qui envoie. |
| `addressee_id` | `int64` | Qui reçoit. Doit être un utilisateur actif existant, et différent de `requester_id`. |
| `message` | `string` | Optionnel, joint à la demande. |

**Response** (`SendFriendRequestResponse`)

| Champ | Type | Description |
| --- | --- | --- |
| `request` | `FriendRequestDTO` | `status = "pending"`. |

**Erreurs**

| Code | Quand |
| --- | --- |
| `InvalidArgument` | `requester_id`/`addressee_id` manquants, ou `requester_id == addressee_id`. |
| `NotFound` | `addressee_id` inexistant. |
| `AlreadyExists` | Déjà amis, **ou** une demande `pending` existe déjà entre les deux, dans n'importe quel sens. |
| `PermissionDenied` | L'un des deux a bloqué l'autre (`user_blocks`, dans n'importe quel sens) — l'appelant ne sait pas lequel. |

---

## `ListFriendRequests`

**Request** (`ListFriendRequestsRequest`)

| Champ | Type | Requis | Description |
| --- | --- | --- | --- |
| `user_id` | `int64` (partie de l'URL) | oui | |
| `direction` | `string` (`?direction=`) | non | `incoming` (défaut si omis) ou `outgoing`. Toute autre valeur → `InvalidArgument`. |

**Response** (`ListFriendRequestsResponse`)

| Champ | Type | Description |
| --- | --- | --- |
| `requests` | `FriendRequestDTO[]` | Uniquement les demandes `pending`, triées par `created_at` décroissant. |

**Erreurs**

| Code | Quand |
| --- | --- |
| `InvalidArgument` | `user_id <= 0` ; `direction` ni `incoming` ni `outgoing`. |

---

## `AcceptFriendRequest`

Accepte une demande **encore pending**, adressée à `addressee_id` — deux
opérations dans la même transaction : marquer la demande acceptée, puis
créer la ligne `friendships` canonique (`user_a_id < user_b_id`).

**Request** (`AcceptFriendRequestRequest`)

| Champ | Type | Description |
| --- | --- | --- |
| `request_id` | `int64` (partie de l'URL) | |
| `addressee_id` | `int64` | Doit être l'addressee de **cette** demande. |

**Response** (`AcceptFriendRequestResponse`)

| Champ | Type | Description |
| --- | --- | --- |
| `friend` | `FriendDTO` | Le nouvel ami (le requester d'origine). |

**Erreurs**

| Code | Quand |
| --- | --- |
| `InvalidArgument` | `request_id`/`addressee_id` manquants. |
| `NotFound` | `request_id` inexistant, `addressee_id` n'est pas l'addressee de cette demande, ou la demande n'est plus `pending` (déjà acceptée/refusée/annulée) — une seule erreur pour les trois cas, la requête SQL sous-jacente ne distingue pas. |

---

## `DeclineFriendRequest`

Même garde qu'`AcceptFriendRequest`, marque `status = "declined"` au lieu
de créer une amitié.

**Request** (`DeclineFriendRequestRequest`)

| Champ | Type | Description |
| --- | --- | --- |
| `request_id` | `int64` (partie de l'URL) | |
| `addressee_id` | `int64` | |

**Response** (`DeclineFriendRequestResponse`) — vide.

**Erreurs**

| Code | Quand |
| --- | --- |
| `InvalidArgument` | `request_id`/`addressee_id` manquants. |
| `NotFound` | Même cas qu'`AcceptFriendRequest`. |

---

## `BlockUser`

Bloque `blocked_id`. Idempotent : bloquer quelqu'un de déjà bloqué n'est
pas une erreur, c'est l'état que l'appelant voulait.

**Request** (`BlockUserRequest`)

| Champ | Type | Description |
| --- | --- | --- |
| `blocker_id` | `int64` (partie de l'URL) | |
| `blocked_id` | `int64` | Doit exister, et être différent de `blocker_id`. |

**Response** (`BlockUserResponse`) — vide.

**Erreurs**

| Code | Quand |
| --- | --- |
| `InvalidArgument` | `blocker_id`/`blocked_id` manquants, ou égaux (on ne peut pas se bloquer soi-même). |
| `NotFound` | `blocked_id` inexistant. |

Dans une seule transaction, **dans cet ordre** : rupture de l'amitié
existante entre les deux (s'il y en avait une), annulation (`status =
"cancelled"` — pas de suppression, `friend_requests` reste auditable) de
toute demande encore `pending` entre les deux, puis insertion dans
`user_blocks`. Un blocage ne laisse donc jamais une amitié ou une demande
active derrière lui. `SendFriendRequest` consulte `user_blocks` dans les
deux sens avant de laisser passer une nouvelle demande.

---

## `UnblockUser`

**Request** (`UnblockUserRequest`)

| Champ | Type | Description |
| --- | --- | --- |
| `blocker_id` | `int64` (partie de l'URL) | |
| `blocked_id` | `int64` (partie de l'URL) | |

**Response** (`UnblockUserResponse`) — vide.

**Erreurs** — aucune : supprimer un blocage inexistant reste un succès
silencieux (même raisonnement que `Logout` sur un token inconnu).

---

## `ListBlockedUsers`

**Request** (`ListBlockedUsersRequest`)

| Champ | Type | Description |
| --- | --- | --- |
| `blocker_id` | `int64` (partie de l'URL) | |

**Response** (`ListBlockedUsersResponse`)

| Champ | Type | Description |
| --- | --- | --- |
| `blocked_users` | `BlockedUserDTO[]` | Triés par date de blocage décroissante. Le blocage n'est pas symétrique : la liste de `blocked_id` ne contient pas `blocker_id`. |
