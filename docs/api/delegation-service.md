# `DelegationService` — V.2.2 Music Control Delegation

Un utilisateur enregistre les appareils rattachés à son compte et peut
déléguer le contrôle de la lecture sur l'un d'eux à un ami, en licence
permanente ou limitée à un événement. Implémenté dans
`internal/delegation/service.go`.

> **Authentification et identifiants.** Chaque RPC de ce service exige
> `authorization: Bearer <session_token>` ; sans token c'est `Unauthenticated`
> (401 en REST), et l'autorisation est décidée avant le handler par
> `internal/interceptor` ([`docs/authz-enforcement.md`](../authz-enforcement.md)).
>
> Les objets se nomment par **UUID public** (`*_public_id`), jamais par id
> interne : c'est ce que les chemins REST ci-dessous portent, et ce que le
> client envoie. Le champ `int64` correspondant (`device_id`, `user_id`...)
> existe toujours dans le message proto mais n'est **plus envoyé par le
> client** — il est rempli par le serveur après résolution et vérification du
> `*_public_id`. Un champ qui désigne l'appelant peut être omis : rempli
> depuis la session ; y mettre l'UUID de quelqu'un d'autre est refusé en
> `PermissionDenied`. L'amitié entre `granter`/`grantee` (V.2.2 : *"give the
> music control to different friends"*) reste une précondition vérifiée dans
> le **handler**, pas dans le graphe OpenFGA : rien à re-vérifier à la
> lecture, donc rien à encoder en tuple, mais une conséquence à assumer
> ailleurs — se désamis ou se bloquer doit activement révoquer les
> délégations existantes (`policy.go`, Residual de `GrantDeviceControl`).

| RPC | REST | Sujet |
| --- | --- | --- |
| [`RegisterDevice`](#registerdevice) | `POST /v1/users/{user_public_id}/devices` | Rattache un appareil au compte |
| [`ListMyDevices`](#listmydevices) | `GET /v1/users/{user_public_id}/devices` | Liste ses propres appareils |
| [`GrantDeviceControl`](#grantdevicecontrol) | `POST /v1/devices/{device_public_id}/control-licenses` | Délègue le contrôle à un ami |
| [`RevokeDeviceControl`](#revokedevicecontrol) | `DELETE /v1/devices/{device_public_id}/control-licenses/{license_id}` | Retire une délégation |
| [`ListDeviceControlLicenses`](#listdevicecontrollicenses) | `GET /v1/devices/{device_public_id}/control-licenses` | Qui contrôle actuellement l'appareil |

`PlayNextInEventQueue`/`SetEventPlayback` (`EventService`) sont les
consommateurs de ces délégations, voir
[event-service.md](event-service.md#playnextineventqueue). Une délégation n'y
compte que si elle porte sur l'**enceinte** de l'événement
(`EventPlaybackDTO.speaker_device_id`, l'appareil du premier play de l'hôte) :
c'est ce qui la rend propre à un appareil. Dans l'app, l'hôte la donne depuis
le lecteur de l'événement (« Delegate controls »), pour cet événement et sur
l'appareil qu'il tient. Une délégation limitée à un événement, accordée ou
retirée, réveille les `WatchEvent` de cet événement : les boutons de l'ami
apparaissent ou disparaissent aussitôt.

## Types

### `DeviceDTO`

| Champ | Type | Description |
| --- | --- | --- |
| `id` | `string` *(int64)* | |
| `user_id` | `string` *(int64)* | Propriétaire. |
| `device_identifier` | `string` | Id stable généré une fois par le client à l'installation. |
| `name` | `string` | |
| `platform` | `string` (`ios`\|`android`\|`web`\|`desktop`) | |
| `is_active` | `bool` | |

### `DeviceControlLicenseDTO`

Une délégation de contrôle de lecture sur un appareil, à un ami.

| Champ | Type | Description |
| --- | --- | --- |
| `id` | `string` *(int64)* | |
| `device_id` | `string` *(int64)* | |
| `grantee_user_id` | `string` *(int64)* | Le bénéficiaire de la délégation. |
| `granted_by_id` | `string` *(int64)* | Le propriétaire de l'appareil qui l'a accordée. |
| `event_id` | `string` *(int64)* | `"0"` = délégation permanente ("tu peux piloter ma enceinte"). Sinon, limitée à cet événement uniquement. |
| `created_at` | `string` *(int64)* | |
| `grantee_user_public_id` | `string` (UUID) | Le bénéficiaire, tel que l'app le nomme. |
| `event_public_id` | `string` (UUID) | Vide = délégation permanente. |

---

## `RegisterDevice`

Rattache un appareil au compte. Ré-appeler avec le même
`device_identifier` **met à jour** la ligne existante (upsert) plutôt que
d'en créer une seconde — pratique pour renommer un appareil ou changer sa
plateforme déclarée sans le "réenregistrer". **Self-only** :
`user_public_id` est à la fois le champ vérifié par l'intercepteur
(`can_manage_devices: self`) et celui qui identifie l'appelant.

Rattache aussi **la session appelante** à l'appareil (`user_sessions.device_id`).
Chaque appel suivant fait avec ce token est donc journalisé (V.6) avec son
`device_id`, et la plateforme et la version de l'app sont recopiées de l'appareil
(`platform_snapshot`, `app_version_snapshot`), sans en-tête ni requête de plus.
L'app l'appelle à chaque connexion et à chaque lancement, ce qui garde aussi
`app_version` à jour après une mise à jour.

**Request** (`RegisterDeviceRequest`)

| Champ | Type | Description |
| --- | --- | --- |
| `user_public_id` | `string` (UUID, partie de l'URL) | Peut être omis (rempli depuis la session). |
| `device_identifier` | `string` | Id stable choisi par le client (ex. un UUID généré et stocké localement à l'installation). |
| `name` | `string` | |
| `platform` | `string` (`ios`\|`android`\|`web`\|`desktop`) | |
| `model` | `string` | Optionnel. |
| `os_version` | `string` | Optionnel. |
| `app_version` | `string` | Optionnel. Recopiée dans chaque ligne d'`activity_logs` de la session. |

**Response** (`RegisterDeviceResponse`)

| Champ | Type | Description |
| --- | --- | --- |
| `device` | `DeviceDTO` | |

**Erreurs**

| Code | Quand |
| --- | --- |
| `PermissionDenied` | `user_public_id` fourni ne correspond pas à la session. |
| `InvalidArgument` | `device_identifier`/`name` vide, ou `platform` hors des 4 valeurs listées. |

---

## `ListMyDevices`

**Self-only** (pas de `Require` séparé, juste `user_public_id` en
`CallerPublicIDField`) : impossible de lister les appareils de quelqu'un
d'autre, quel que soit son id.

**Request** (`ListMyDevicesRequest`)

| Champ | Type | Description |
| --- | --- | --- |
| `user_public_id` | `string` (UUID, partie de l'URL) | Peut être omis (rempli depuis la session). |

**Response** (`ListMyDevicesResponse`)

| Champ | Type | Description |
| --- | --- | --- |
| `devices` | `DeviceDTO[]` | Uniquement les appareils actifs (`is_active`). |

**Erreurs**

| Code | Quand |
| --- | --- |
| `PermissionDenied` | `user_public_id` fourni ne correspond pas à la session. |

---

## `GrantDeviceControl`

Délègue le contrôle d'un appareil à un ami. Réservé aux amis (sujet V.2.2 :
*"give the music control to different friends"*).

**Request** (`GrantDeviceControlRequest`) — trois objets nommés, trois
`Requirement` (`policy.go`) qui ne se comportent **pas pareil** sur un id
inconnu :

| Champ | Type | Description |
| --- | --- | --- |
| `device_public_id` | `string` (UUID, partie de l'URL) | |
| `granter_user_public_id` | `string` (UUID) | Doit être le propriétaire de l'appareil. Peut être omis (rempli depuis la session). |
| `grantee_user_public_id` | `string` (UUID) | Doit être un ami du granter (`friendships`), et différent de lui. |
| `event_public_id` | `string` (UUID) | Vide = délégation permanente. Sinon, limitée à cet événement — doit exister. |

**Response** (`GrantDeviceControlResponse`)

| Champ | Type | Description |
| --- | --- | --- |
| `license` | `DeviceControlLicenseDTO` | |

**Erreurs**

| Code | Quand |
| --- | --- |
| `InvalidArgument` | `granter_user_public_id == grantee_user_public_id`. |
| `PermissionDenied` | L'appelant n'est pas le propriétaire de l'appareil (ou `device_public_id` n'existe pas — pas de `NotFound:true` sur cette `Requirement`), **ou** `grantee_user_public_id` n'est pas un ami du granter (précondition vérifiée dans le handler, pas dans le graphe — voir la note en tête de page). |
| `NotFound` | `grantee_user_public_id` n'existe pas (cette `Requirement`-là n'a pas de `Permission`, juste une résolution + `NotFound:true`), **ou** `event_public_id` fourni mais inexistant. |
| `AlreadyExists` | Une délégation active existe déjà pour ce triplet (appareil, ami, portée) — `device_control_licenses_one_live_per_scope` empêche deux licences actives simultanées identiques, y compris sous accès concurrent (`tests/control_delegation/test_concurrency.py`). |

---

## `RevokeDeviceControl`

**Request** (`RevokeDeviceControlRequest`)

| Champ | Type | Description |
| --- | --- | --- |
| `device_public_id` | `string` (UUID, partie de l'URL) | |
| `license_id` | `int64` (partie de l'URL) | Id interne, **pas** un `*_public_id` : aucune `Requirement` ne le vérifie, sa portée vient de la requête SQL ("appartient-il à `device_public_id` ?" — `policy.go`, Residual). |
| `revoker_user_public_id` | `string` (UUID, `?revoker_user_public_id=`) | Doit être le propriétaire de l'appareil. Peut être omis (rempli depuis la session). |

**Response** (`RevokeDeviceControlResponse`) — vide.

**Erreurs**

| Code | Quand |
| --- | --- |
| `PermissionDenied` | L'appelant n'est pas le propriétaire de l'appareil, **ou `device_public_id` n'existe pas** (pas de `NotFound:true` sur cette `Requirement`) — vérifié désormais par l'intercepteur, **avant** le handler : un non-propriétaire n'atteint plus le `WHERE` SQL qui répondait 404 avant l'intercepteur (`tests/control_delegation/test_revoking.py`). |
| `NotFound` | `license_id` n'appartient pas à `device_public_id`, ou n'est plus active (déjà révoquée) — la portée SQL, elle, n'a pas changé. |

---

## `ListDeviceControlLicenses`

**Request** (`ListDeviceControlLicensesRequest`)

| Champ | Type | Description |
| --- | --- | --- |
| `device_public_id` | `string` (UUID, partie de l'URL) | |
| `viewer_user_public_id` | `string` (UUID, `?viewer_user_public_id=`) | Doit être le propriétaire de l'appareil — contrairement à d'autres RPC de lecture, il n'y a pas de "n'importe qui peut voir les délégations actives d'un appareil qu'il ne possède pas". Peut être omis (rempli depuis la session). |

**Response** (`ListDeviceControlLicensesResponse`)

| Champ | Type | Description |
| --- | --- | --- |
| `licenses` | `DeviceControlLicenseDTO[]` | Uniquement les délégations actives. |

**Erreurs**

| Code | Quand |
| --- | --- |
| `NotFound` | L'appelant n'est pas le propriétaire de l'appareil, **ou `device_public_id` n'existe pas** — cette `Requirement` porte `NotFound:true` (c'est une lecture, `can_view: owner`), contrairement à [`RevokeDeviceControl`](#revokedevicecontrol) juste au-dessus (même objet `device`, permission différente, comportement différent) : un appareil qui n'est pas le vôtre se comporte comme un appareil inexistant, pas comme un refus qui confirmerait qu'il existe. |
