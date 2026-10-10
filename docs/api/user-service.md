# `UserService` — V.1 Profil, préférences musicales, réseau social

Implémenté dans `internal/user/service.go` (+ `access.go` pour la
visibilité et la validation d'upload). Distinct de
`internal/user/repository.go`, qui sert les besoins internes de
`Register`/`OAuthLogin` (`AuthService`) et n'est exposé par aucune RPC.

> **Authentification et identifiants.** Chaque RPC de ce service exige
> `authorization: Bearer <session_token>` ; sans token c'est `Unauthenticated`
> (401 en REST), et l'autorisation est décidée avant le handler par
> `internal/interceptor` ([`docs/authz-enforcement.md`](../authz-enforcement.md)).
>
> Les objets se nomment par **UUID public** (`*_public_id`), jamais par id
> interne : c'est ce que les chemins REST ci-dessous portent, et ce que le
> client envoie dans le corps/la requête. Le champ `int64` correspondant
> (`user_id`, `blocker_id`...) existe toujours dans le message proto mais
> n'est **plus envoyé par le client** — il est rempli par le serveur après
> résolution et vérification du `*_public_id`. Un champ qui désigne
> l'appelant (ex. `user_public_id` sur les routes self-only) peut être omis :
> rempli depuis la session ; y mettre l'UUID de quelqu'un d'autre est refusé
> en `PermissionDenied`. Deux routes gardent un id entier **non converti**,
> parce que l'objet qu'elles nomment n'est vérifié par aucune permission
> (juste scopé par la requête SQL) : le `id` de [`GetFriend`](#getfriend) et
> le `request_id` d'[`AcceptFriendRequest`](#acceptfriendrequest)/[`DeclineFriendRequest`](#declinefriendrequest).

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

Lit un profil, filtré champ par champ selon la relation entre le viewer
(l'appelant, toujours authentifié — plus de notion de viewer anonyme, voir
ci-dessous) et `public_id` — c'est cette RPC qui implémente les "3 niveaux
de confidentialité" du sujet (`public`/`friends`/`private`, voir
[§Visibilité](#visibilité-du-profil)).

**Request** (`GetUserRequest`)

| Champ | Type | Requis | Description |
| --- | --- | --- | --- |
| `public_id` | `string` (UUID, partie de l'URL) | oui | Utilisateur consulté. |
| `viewer_public_id` | `string` (UUID, `?viewer_public_id=`) | non | L'appelant ; peut être omis (rempli depuis la session), mais y mettre l'UUID de quelqu'un d'autre est refusé (`PermissionDenied`). |

**Response** (`GetUserResponse`)

| Champ | Type | Description |
| --- | --- | --- |
| `user` | `UserDTO` | |

**Erreurs**

| Code | Quand |
| --- | --- |
| `Unauthenticated` | Pas de token de session valide — il n'existe plus de lecture "anonyme" : chaque appel authentifie un viewer réel (voir [`tests/test_interceptor.py`](../../tests/test_interceptor.py)). |
| `PermissionDenied` | `viewer_public_id` fourni ne correspond pas à la session. |
| `NotFound` | Aucun utilisateur actif avec ce `public_id` (compte supprimé compris), **ou** viewer et cible se sont mutuellement bloqués (`can_view_profile: anyone but not blocked`) — même confusion volontaire "n'existe pas"/"pas visible" que sur les autres services. |

### Visibilité du profil

Trois niveaux (`user_profiles.*_visibility`, un enum par champ) : `public`,
`friends`, `private`. La relation viewer↔profil (`access.go:relationFor`) :

| Relation | Condition |
| --- | --- |
| `self` | le viewer (résolu depuis la session) consulte son propre profil — voit **toujours tout**, quelle que soit la visibilité configurée. |
| `friend` | viewer différent de la cible, et `friendships` contient la paire (`AreFriends`). |
| `stranger` | tout le reste — n'importe quel autre compte authentifié. Il n'y a plus de relation "anonyme" : voir [`GetUser`](#getuser). |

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

Met à jour le profil et/ou sa visibilité — **self-only** : `user_public_id`
est à la fois le champ vérifié par l'intercepteur et celui qui identifie
l'appelant (`policy.go`), donc il ne peut jamais désigner que la session
elle-même ; il n'y a pas de "propriétaire ≠ appelant" à ce niveau. Upsert :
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
| `user_public_id` | `string` (UUID, partie de l'URL) | Peut être omis (rempli depuis la session) ; y mettre l'UUID de quelqu'un d'autre est refusé. |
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
| `PermissionDenied` | `user_public_id` fourni ne correspond pas à la session — refusé avant même d'atteindre le profil, donc il n'y a plus de "cible inconnue" distincte : voir [`tests/user/test_not_found.py`](../../tests/user/test_not_found.py). |
| `InvalidArgument` | Une valeur de `*_visibility` hors de `public`/`friends`/`private` ; `birth_date` mal formée. |

---

## `SetMusicPreferences`

Remplace **tout** l'ensemble de préférences (delete + reinsert dans une
transaction) — ce n'est jamais un ajout ni une mise à jour d'une seule
préférence : le client renvoie l'état complet de son sélecteur de genres à
chaque appel. **Self-only**, même raisonnement qu'[`UpdateUserProfile`](#updateuserprofile).

**Request** (`SetMusicPreferencesRequest`)

| Champ | Type | Description |
| --- | --- | --- |
| `user_public_id` | `string` (UUID, partie de l'URL) | Peut être omis (rempli depuis la session). |
| `preferences` | `MusicPreferenceDTO[]` | `deezer_genre_id` et `genre_name` obligatoires (mais `id` du DTO n'est pas utilisé en entrée) ; `weight` doit être entre 1 et 5. Liste vide = tout effacer. |

**Response** (`SetMusicPreferencesResponse`)

| Champ | Type | Description |
| --- | --- | --- |
| `preferences` | `MusicPreferenceDTO[]` | Relu en base après écriture, trié par `weight` décroissant puis nom de genre. |

**Erreurs**

| Code | Quand |
| --- | --- |
| `PermissionDenied` | `user_public_id` fourni ne correspond pas à la session. |
| `InvalidArgument` | Un élément a `deezer_genre_id <= 0` ou `weight` hors `[1,5]`. |

---

## `UploadAvatar`

**Self-only**, même raisonnement qu'[`UpdateUserProfile`](#updateuserprofile).

**Request** (`UploadAvatarRequest`)

| Champ | Type | Description |
| --- | --- | --- |
| `user_public_id` | `string` (UUID, partie de l'URL) | Peut être omis (rempli depuis la session). |
| `image_data` | `bytes` (base64 en JSON) | L'image originale, telle qu'envoyée par le client. |
| `content_type` | `string` | `image/png` \| `image/jpeg` \| `image/webp` uniquement. |

**Response** (`UploadAvatarResponse`)

| Champ | Type | Description |
| --- | --- | --- |
| `user` | `UserDTO` | `avatar_storage_key` pointe vers le nouveau thumbnail. |

**Erreurs**

| Code | Quand |
| --- | --- |
| `PermissionDenied` | `user_public_id` fourni ne correspond pas à la session. |
| `InvalidArgument` | `content_type` non supporté ; `image_data` vide ou > 5 Mio ; ou octets qui ne décodent pas comme une image (refusés par `image-service`). |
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
succès. **Self-only**, même raisonnement qu'[`UpdateUserProfile`](#updateuserprofile).

**Request** (`DeleteAvatarRequest`)

| Champ | Type | Description |
| --- | --- | --- |
| `user_public_id` | `string` (UUID, partie de l'URL) | Peut être omis (rempli depuis la session). |

**Response** (`DeleteAvatarResponse`)

| Champ | Type | Description |
| --- | --- | --- |
| `user` | `UserDTO` | `avatar_storage_key` vide. |

**Erreurs**

| Code | Quand |
| --- | --- |
| `PermissionDenied` | `user_public_id` fourni ne correspond pas à la session. |

---

## `GetFriends`

Liste des amis de l'appelant. **Self-only** : `user_public_id` identifie
l'appelant (pas de `Require` séparé dans `policy.go`, juste le champ
caller), donc il ne reste plus possible de lister la liste d'amis de
quelqu'un d'autre en changeant l'id dans l'URL — contrairement à l'ancien
comportement avant l'intercepteur (l'"écart potentiel" que cette section
mentionnait est refermé).

**Request** (`GetFriendsRequest`)

| Champ | Type | Description |
| --- | --- | --- |
| `user_public_id` | `string` (UUID, partie de l'URL) | Peut être omis (rempli depuis la session). |

**Response** (`GetFriendsResponse`)

| Champ | Type | Description |
| --- | --- | --- |
| `friends` | `FriendDTO[]` | Triés par `display_name`. Liste vide si aucun ami. |

**Erreurs**

| Code | Quand |
| --- | --- |
| `PermissionDenied` | `user_public_id` fourni ne correspond pas à la session. |

---

## `GetFriend`

Détail d'**un** ami, scopé aux propres amitiés du viewer — "pas mon ami" et
"n'existe pas" reviennent tous les deux en `NotFound`, comme
`PlaylistService.GetPlaylist` confond "playlist privée" et "playlist
inexistante".

**La seule route de ce service dont l'id "objet" n'est pas un `*_public_id`** :
`id` reste l'id interne de l'AMI consulté, en clair dans le chemin — parce
qu'aucune permission OpenFGA ne le vérifie (`policy.go` : pas de `Require`,
juste `viewer_public_id` en `CallerPublicIDField`), la portée vient
entièrement de la requête SQL ("cette amitié appartient-elle au viewer ?"),
qui n'a pas besoin de l'UUID public pour ça.

**Request** (`GetFriendRequest`)

| Champ | Type | Requis | Description |
| --- | --- | --- | --- |
| `id` | `int64` (partie de l'URL) | oui | L'ami consulté — id interne, **pas** un `*_public_id` (voir ci-dessus). |
| `viewer_public_id` | `string` (UUID, `?viewer_public_id=`) | non | Celui qui consulte ; peut être omis (rempli depuis la session). |

**Response** (`GetFriendResponse`)

| Champ | Type | Description |
| --- | --- | --- |
| `friend` | `FriendDTO` | |

**Erreurs**

| Code | Quand |
| --- | --- |
| `InvalidArgument` | `id <= 0`. |
| `PermissionDenied` | `viewer_public_id` fourni ne correspond pas à la session. |
| `NotFound` | `id` n'existe pas, ou n'est pas ami avec le viewer. |

---

## `SendFriendRequest`

Envoie une demande d'ami. Vérifie, dans l'ordre : pas déjà amis, pas de
blocage (`user_blocks`) dans un sens ou l'autre, puis laisse l'index unique
partiel `friend_requests_one_open_per_pair` rejeter une demande croisée
(A→B pendant que B→A est en attente).

**Request** (`SendFriendRequestRequest`)

| Champ | Type | Description |
| --- | --- | --- |
| `requester_public_id` | `string` (UUID, partie de l'URL) | Qui envoie ; peut être omis (rempli depuis la session). |
| `addressee_public_id` | `string` (UUID) | Qui reçoit. Doit être un utilisateur actif existant, et différent du requester. |
| `message` | `string` | Optionnel, joint à la demande. |

**Response** (`SendFriendRequestResponse`)

| Champ | Type | Description |
| --- | --- | --- |
| `request` | `FriendRequestDTO` | `status = "pending"`. |

**Erreurs**

| Code | Quand |
| --- | --- |
| `InvalidArgument` | `requester_public_id == addressee_public_id`. |
| `PermissionDenied` | `can_send_friend_request` refusé sur `addressee_public_id` — soit l'un des deux a bloqué l'autre (`user_blocks`, dans n'importe quel sens, l'appelant ne sait pas lequel), **soit `addressee_public_id` n'existe pas** : sa `Requirement` (`policy.go`) ne porte pas `NotFound:true`, contrairement à la plupart des lectures — un destinataire inconnu se comporte donc comme un blocage, pas comme un 404. |
| `AlreadyExists` | Déjà amis, **ou** une demande `pending` existe déjà entre les deux, dans n'importe quel sens. |

---

## `ListFriendRequests`

**Self-only**, même raisonnement que [`GetFriends`](#getfriends).

**Request** (`ListFriendRequestsRequest`)

| Champ | Type | Requis | Description |
| --- | --- | --- | --- |
| `user_public_id` | `string` (UUID, partie de l'URL) | non | Peut être omis (rempli depuis la session). |
| `direction` | `string` (`?direction=`) | non | `incoming` (défaut si omis) ou `outgoing`. Toute autre valeur → `InvalidArgument`. |

**Response** (`ListFriendRequestsResponse`)

| Champ | Type | Description |
| --- | --- | --- |
| `requests` | `FriendRequestDTO[]` | Uniquement les demandes `pending`, triées par `created_at` décroissant. |

**Erreurs**

| Code | Quand |
| --- | --- |
| `PermissionDenied` | `user_public_id` fourni ne correspond pas à la session. |
| `InvalidArgument` | `direction` ni `incoming` ni `outgoing`. |

---

## `AcceptFriendRequest`

Accepte une demande **encore pending**, adressée à l'appelant — deux
opérations dans la même transaction : marquer la demande acceptée, puis
créer la ligne `friendships` canonique (`user_a_id < user_b_id`). `request_id`
reste un id interne en clair dans le chemin, même raison que
[`GetFriend`](#getfriend) : pas de `Require` OpenFGA dessus, la portée vient
de la requête SQL ("cette demande est-elle adressée à l'appelant ?").

**Request** (`AcceptFriendRequestRequest`)

| Champ | Type | Description |
| --- | --- | --- |
| `request_id` | `int64` (partie de l'URL) | Id interne, pas un `*_public_id`. |
| `addressee_public_id` | `string` (UUID) | Peut être omis (rempli depuis la session) ; doit être l'addressee de **cette** demande. |

**Response** (`AcceptFriendRequestResponse`)

| Champ | Type | Description |
| --- | --- | --- |
| `friend` | `FriendDTO` | Le nouvel ami (le requester d'origine). |

**Erreurs**

| Code | Quand |
| --- | --- |
| `InvalidArgument` | `request_id` manquant. |
| `PermissionDenied` | `addressee_public_id` fourni ne correspond pas à la session. |
| `NotFound` | `request_id` inexistant, l'appelant n'est pas l'addressee de cette demande, ou la demande n'est plus `pending` (déjà acceptée/refusée/annulée) — une seule erreur pour les trois cas, la requête SQL sous-jacente ne distingue pas. |

---

## `DeclineFriendRequest`

Même garde qu'`AcceptFriendRequest`, marque `status = "declined"` au lieu
de créer une amitié.

**Request** (`DeclineFriendRequestRequest`)

| Champ | Type | Description |
| --- | --- | --- |
| `request_id` | `int64` (partie de l'URL) | Id interne, pas un `*_public_id`. |
| `addressee_public_id` | `string` (UUID) | Peut être omis (rempli depuis la session). |

**Response** (`DeclineFriendRequestResponse`) — vide.

**Erreurs**

| Code | Quand |
| --- | --- |
| `InvalidArgument` | `request_id` manquant. |
| `PermissionDenied` | `addressee_public_id` fourni ne correspond pas à la session. |
| `NotFound` | Même cas qu'`AcceptFriendRequest`. |

---

## `BlockUser`

Bloque `blocked_id`. Idempotent : bloquer quelqu'un de déjà bloqué n'est
pas une erreur, c'est l'état que l'appelant voulait.

**Request** (`BlockUserRequest`)

| Champ | Type | Description |
| --- | --- | --- |
| `blocker_public_id` | `string` (UUID, partie de l'URL) | Peut être omis (rempli depuis la session). |
| `blocked_public_id` | `string` (UUID) | Doit exister, et être différent de `blocker_public_id`. |

**Response** (`BlockUserResponse`) — vide.

**Erreurs**

| Code | Quand |
| --- | --- |
| `PermissionDenied` | `blocker_public_id` fourni ne correspond pas à la session. |
| `InvalidArgument` | `blocker_public_id == blocked_public_id` (on ne peut pas se bloquer soi-même). |
| `NotFound` | `blocked_public_id` inexistant — cette `Requirement` porte bien `NotFound:true` (`policy.go`), contrairement à celle de [`SendFriendRequest`](#sendfriendrequest) : pas de permission à vérifier ici (bloquer est inconditionnel), juste l'existence de la cible. |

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
| `blocker_public_id` | `string` (UUID, partie de l'URL) | Peut être omis (rempli depuis la session). |
| `blocked_public_id` | `string` (UUID, partie de l'URL) | |

**Response** (`UnblockUserResponse`) — vide.

**Erreurs**

| Code | Quand |
| --- | --- |
| `PermissionDenied` | `blocker_public_id` fourni ne correspond pas à la session. |
| `NotFound` | `blocked_public_id` inexistant (même `NotFound:true` que `BlockUser`). Supprimer un blocage qui n'existait pas (mais dont la cible existe) reste, lui, un succès silencieux — même raisonnement que `Logout` sur un token inconnu. |

---

## `ListBlockedUsers`

**Self-only**, même raisonnement que [`GetFriends`](#getfriends).

**Request** (`ListBlockedUsersRequest`)

| Champ | Type | Description |
| --- | --- | --- |
| `blocker_public_id` | `string` (UUID, partie de l'URL) | Peut être omis (rempli depuis la session). |

**Response** (`ListBlockedUsersResponse`)

| Champ | Type | Description |
| --- | --- | --- |
| `blocked_users` | `BlockedUserDTO[]` | Triés par date de blocage décroissante. Le blocage n'est pas symétrique : la liste de `blocked_id` ne contient pas `blocker_id`. |

**Erreurs**

| Code | Quand |
| --- | --- |
| `PermissionDenied` | `blocker_public_id` fourni ne correspond pas à la session. |
