# `DelegationService` — V.2.2 Music Control Delegation

Un utilisateur enregistre les appareils rattachés à son compte et peut
déléguer le contrôle de la lecture sur l'un d'eux à un ami, en licence
permanente ou limitée à un événement. Implémenté dans
`internal/delegation/service.go`.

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
| [`RegisterDevice`](#registerdevice) | `POST /v1/users/{user_public_id}/devices` | Rattache un appareil au compte |
| [`ListMyDevices`](#listmydevices) | `GET /v1/users/{user_public_id}/devices` | Liste ses propres appareils |
| [`GrantDeviceControl`](#grantdevicecontrol) | `POST /v1/devices/{device_public_id}/control-licenses` | Délègue le contrôle à un ami |
| [`RevokeDeviceControl`](#revokedevicecontrol) | `DELETE /v1/devices/{device_public_id}/control-licenses/{license_id}` | Retire une délégation |
| [`ListDeviceControlLicenses`](#listdevicecontrollicenses) | `GET /v1/devices/{device_public_id}/control-licenses` | Qui contrôle actuellement l'appareil |

`PlayNextInEventQueue`/`SetEventPlayback` (`EventService`) sont les
consommateurs de ces délégations, voir
[event-service.md](event-service.md#playnextineventqueue).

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

---

## `RegisterDevice`

Rattache un appareil au compte. Ré-appeler avec le même
`device_identifier` **met à jour** la ligne existante (upsert) plutôt que
d'en créer une seconde — pratique pour renommer un appareil ou changer sa
plateforme déclarée sans le "réenregistrer".

**Request** (`RegisterDeviceRequest`)

| Champ | Type | Description |
| --- | --- | --- |
| `user_id` | `int64` (partie de l'URL) | |
| `device_identifier` | `string` | Id stable choisi par le client (ex. un UUID généré et stocké localement à l'installation). |
| `name` | `string` | |
| `platform` | `string` (`ios`\|`android`\|`web`\|`desktop`) | |

**Response** (`RegisterDeviceResponse`)

| Champ | Type | Description |
| --- | --- | --- |
| `device` | `DeviceDTO` | |

**Erreurs**

| Code | Quand |
| --- | --- |
| `InvalidArgument` | `user_id <= 0`, `device_identifier`/`name` vide, ou `platform` hors des 4 valeurs listées. |

---

## `ListMyDevices`

**Request** (`ListMyDevicesRequest`)

| Champ | Type | Description |
| --- | --- | --- |
| `user_id` | `int64` (partie de l'URL) | |

**Response** (`ListMyDevicesResponse`)

| Champ | Type | Description |
| --- | --- | --- |
| `devices` | `DeviceDTO[]` | Uniquement les appareils actifs (`is_active`). |

**Erreurs**

| Code | Quand |
| --- | --- |
| `InvalidArgument` | `user_id <= 0`. |

---

## `GrantDeviceControl`

Délègue le contrôle d'un appareil à un ami. Réservé aux amis (sujet V.2.2 :
*"give the music control to different friends"*).

**Request** (`GrantDeviceControlRequest`)

| Champ | Type | Description |
| --- | --- | --- |
| `device_id` | `int64` (partie de l'URL) | |
| `granter_user_id` | `int64` | Doit être le propriétaire de l'appareil. |
| `grantee_user_id` | `int64` | Doit être un ami de `granter_user_id` (`friendships`), et différent de lui. |
| `event_id` | `int64` | `0` = délégation permanente. Sinon, limitée à cet événement. |

**Response** (`GrantDeviceControlResponse`)

| Champ | Type | Description |
| --- | --- | --- |
| `license` | `DeviceControlLicenseDTO` | |

**Erreurs**

| Code | Quand |
| --- | --- |
| `InvalidArgument` | Un des trois ids requis `<= 0`, ou `granter_user_id == grantee_user_id`. |
| `PermissionDenied` | `granter_user_id` n'est pas le propriétaire de l'appareil, **ou** `grantee_user_id` n'est pas un ami de `granter_user_id`. |
| `AlreadyExists` | Une délégation active existe déjà pour ce triplet (appareil, ami, portée) — `device_control_licenses_one_live_per_scope` empêche deux licences actives simultanées identiques. |

---

## `RevokeDeviceControl`

**Request** (`RevokeDeviceControlRequest`)

| Champ | Type | Description |
| --- | --- | --- |
| `device_id` | `int64` (partie de l'URL) | |
| `license_id` | `int64` (partie de l'URL) | |
| `revoker_user_id` | `int64` (`?revoker_user_id=`) | Doit être le propriétaire de l'appareil. |

**Response** (`RevokeDeviceControlResponse`) — vide.

**Erreurs**

| Code | Quand |
| --- | --- |
| `InvalidArgument` | Un des trois ids `<= 0`. |
| `PermissionDenied` | `revoker_user_id` n'est pas le propriétaire de l'appareil. |
| `NotFound` | Aucune délégation active avec ce `license_id` pour cet appareil (déjà révoquée, ou id inconnu). |

---

## `ListDeviceControlLicenses`

**Request** (`ListDeviceControlLicensesRequest`)

| Champ | Type | Description |
| --- | --- | --- |
| `device_id` | `int64` (partie de l'URL) | |
| `viewer_user_id` | `int64` (`?viewer_user_id=`) | Doit être le propriétaire de l'appareil — contrairement à d'autres RPC de lecture, il n'y a pas de "n'importe qui peut voir les délégations actives d'un appareil qu'il ne possède pas". |

**Response** (`ListDeviceControlLicensesResponse`)

| Champ | Type | Description |
| --- | --- | --- |
| `licenses` | `DeviceControlLicenseDTO[]` | Uniquement les délégations actives. |

**Erreurs**

| Code | Quand |
| --- | --- |
| `InvalidArgument` | `device_id <= 0`. |
| `PermissionDenied` | `viewer_user_id` n'est pas le propriétaire de l'appareil. |
