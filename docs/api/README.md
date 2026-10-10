# Music Room — Documentation de l'API

Référence humaine de l'API, un fichier par service gRPC, organisée par
chapitre du sujet (`en.subject.pdf`). Chaque fichier détaille, RPC par RPC,
les champs de la requête et de la réponse — pas juste leur nom, mais leur
type, leur caractère optionnel et ce qu'ils déclenchent côté serveur.

La référence *technique* (méthodes, types, codes HTTP) reste aussi
auto-générée depuis les `.proto` (exigence V.4 : *"self-generated with
Swagger"*), en OpenAPI v2, dans deux copies identiques (une par
consommateur, voir `buf.gen.yaml`) :

```
frontend/app/lib/gen/api_spec.swagger.json   # consommé par le client Flutter
backend/internal/apidocs/api_spec.swagger.json   # servi par le backend lui-même
```

La deuxième copie est servie en direct, avec une page Swagger UI qui la lit :
sur un backend qui tourne, **http://localhost:8081/docs/**.

Régénérer les deux après tout changement de `.proto` :

```bash
make buf-rebuild
```

Ce document (les fichiers de ce dossier) est écrit et maintenu à la main ;
le Swagger généré est la source de vérité *mécanique*, celui-ci est la
source de vérité *pour comprendre pourquoi*.

Le texte du Swagger (résumé et description de chaque route, sens de chaque
champ, erreurs, route publique ou non) n'est pas écrit ici : il vient des
commentaires des `.proto` eux-mêmes, que `protoc-gen-openapiv2` recopie. Les
réglages communs à toute l'API (description générale, schéma `bearer`,
réponses 400/401/403/404) sont dans
[`proto/music_room/v1/services/openapi.proto`](../../proto/music_room/v1/services/openapi.proto),
et une route publique remet `security` à vide avec une option
`openapiv2_operation` à côté de sa RPC. Un changement de contrat se documente
donc d'abord dans le `.proto` ; les fichiers de ce dossier gardent le
pourquoi, qui n'a pas sa place dans un commentaire de champ.

## Les services

| Fichier | Service gRPC | Chapitre du sujet |
| --- | --- | --- |
| [`auth-service.md`](auth-service.md) | `AuthService` | V.1 Utilisateur (compte) |
| [`user-service.md`](user-service.md) | `UserService` | V.1 Profil, préférences musicales, réseau social |
| [`music-provider-service.md`](music-provider-service.md) | `MusicProviderService` | support technique (catalogue Deezer) |
| [`playlist-service.md`](playlist-service.md) | `PlaylistService` | V.2.3 Music Playlist Editor |
| [`event-service.md`](event-service.md) | `EventService` | V.2.1 Music Track Vote |
| [`delegation-service.md`](delegation-service.md) | `DelegationService` | V.2.2 Music Control Delegation |

Pour les trous restants par rapport au sujet (RPC manquantes, écarts
connus), voir [`docs/todo.md`](../todo.md).

## Transport : REST/JSON et gRPC natif

Chaque service gRPC est aussi exposé en REST/JSON via grpc-gateway, sur le
même backend :

| | Défaut | Variable d'env |
| --- | --- | --- |
| gRPC natif | `:50051` | `APP_GRPC_ADDR` |
| REST/JSON (grpc-gateway) | `:8081` (`:8080` en local hors Docker) | `APP_HTTP_ADDR` |

Chaque fichier de service donne, pour les RPC qui en ont un, le verbe et le
chemin REST (annotation `google.api.http` du `.proto`). Les six services
sont exposés en REST, `AuthService` compris (`RegisterAuthServiceHandlerFromEndpoint`
dans `cmd/main.go`) — voir [`auth-service.md`](auth-service.md).

Un champ du message lié à un paramètre de chemin (`{playlist_public_id}` par
exemple) n'apparaît pas dans le corps JSON : grpc-gateway le lit dans l'URL.
Sur un `GET`/`DELETE` sans `body`, les champs restants passent en paramètres
de requête (`?viewer_id=42`) plutôt que dans un corps.

## Authentification

Presque toutes les RPC exigent un token de session :

```
authorization: Bearer <session_token>      # métadonnée gRPC, ou en-tête HTTP en REST
```

Les seules exceptions (`Public: true` dans `internal/interceptor/policy.go`)
sont les trois portes d'entrée — `Register`, `Login`, `OAuthLogin` — les deux
RPC de mot de passe oublié — `RequestPasswordReset`, `ResetPassword`, faute de
session par définition — plus `Logout`, publique pour que se déconnecter avec
une session déjà morte réussisse quand même. Dans Swagger UI, `Logout` garde
pourtant son cadenas : elle lit le token dans l'en-tête, il faut donc que
l'interface l'envoie. Les deux RPC de vérification email
d'`AuthService` (`RequestEmailVerification`, `VerifyEmail`) exigent bien un
token : elles agissent sur le compte de la session.

Le token est celui que renvoie `Login`/`OAuthLogin`. Il est opaque et révocable
côté serveur (`user_sessions`, pas de JWT). Sans lui : `Unauthenticated` (16),
que grpc-gateway rend en **401**. L'autorisation, elle, est décidée avant le
handler par `internal/interceptor`, à partir du graphe OpenFGA — les règles sont
dans [`permissions.md`](../permissions.md), le mécanisme dans
[`authz-enforcement.md`](../authz-enforcement.md).

Deux conséquences visibles sur la forme des requêtes :

- **Les objets se nomment par UUID public.** `playlist_public_id`,
  `event_public_id`, `device_public_id`… — c'est le seul id qu'un client reçoit,
  et c'est celui que les chemins REST portent. Le champ `int64` correspondant
  (`playlist_id`) est rempli par le serveur après vérification ; un client ne
  l'envoie pas.
- **L'appelant vient de la session, jamais du corps.** Un champ qui désigne
  l'appelant (`viewer_public_id`, `user_public_id`, `owner_public_id`…) peut être
  omis : il est rempli depuis le token. Envoyer celui de quelqu'un d'autre est
  refusé en `PermissionDenied`, plutôt que corrigé en silence.

`AuthService` est enregistré sur la passerelle REST comme les cinq autres
services : un client REST obtient un token via `POST /v1/auth/login` (ou
`/v1/auth/register`) sans passer par gRPC natif.

## Conventions JSON

Le JSON REST est produit par `protojson` (pas un encodeur maison), ce qui
implique quelques surprises pour qui vient d'un JSON "naturel" :

- **Les champs `int64` (ids, timestamps Unix, compteurs) reviennent en
  chaîne** : `"id": "42"`, pas `"id": 42`. C'est vrai pour tout `int64` du
  proto, y compris les timestamps (`created_at`, `friends_since_unix`...),
  qui sont des secondes Unix en chaîne, pas de l'ISO 8601. Un client convertit
  avec `int(...)`/`Int64.parse(...)` ; les tests de ce dépôt en tiennent
  compte (`tests/conftest.py`).
- **Les champs `int32`/`bool`/`string` restent natifs** (`42`, `true`,
  `"texte"`).
- **Les champs `bytes` sont en base64 standard** (`image_data` des RPC
  d'upload d'image — voir `user-service.md` §Avatar et `playlist-service.md`
  §Cover).
- **Les enums du domaine (`visibility`, `edit_license`, `vote_license`,
  `status`...) sont des `string`**, pas l'enum protobuf natif : chaque champ
  concerné liste ses valeurs possibles dans sa description.
- **Un champ omis dans le JSON de réponse vaut sa valeur zéro** (`""` pour
  `string`, `"0"` pour `int64`, `false` pour `bool`, `[]` pour `repeated`) —
  protojson n'envoie jamais `null`.

## Erreurs

Une erreur gRPC traverse grpc-gateway sous cette forme, quel que soit le
service :

```json
{ "code": 5, "message": "user not found", "details": [] }
```

`code` est le code numérique standard du package `google.golang.org/grpc/codes`
(pas le code HTTP). grpc-gateway traduit aussi ce code en statut HTTP sur la
réponse elle-même ; le tableau ci-dessous liste les codes effectivement
utilisés dans ce backend et leur statut HTTP (mapping par défaut de
grpc-gateway, `runtime.HTTPStatusFromCode` — les lignes cochées ✓ ont été
vérifiées empiriquement pendant ce travail de documentation, les autres
suivent le mapping par défaut documenté de la librairie) :

| Code | Nom | HTTP | Vérifié | Exemple |
| --- | --- | --- | --- | --- |
| 3 | `InvalidArgument` | 400 | ✓ | champ requis manquant, format invalide |
| 5 | `NotFound` | 404 | ✓ | ressource inexistante, ou existante mais non visible (confond volontairement les deux, voir chaque service) |
| 6 | `AlreadyExists` | 409 | ✓ | doublon (email, display_name, demande d'ami déjà pendante...) |
| 7 | `PermissionDenied` | 403 | ✓ | l'appelant n'a pas le droit de faire cette action |
| 10 | `Aborted` | 409 | — | conflit de concurrence optimiste par `base_revision` — plus aucune RPC ne l'utilise : `MoveSongInPlaylist` a choisi un déplacement relatif (« après la ligne Y ») sans revision de base, justement pour ne jamais avoir à refuser un déplacement concurrent (voir [`playlist-service.md`](playlist-service.md#movesonginplaylist)). Gardé au tableau pour référence du mapping HTTP, au cas où une future RPC en ait besoin. |
| 9 | `FailedPrecondition` | 400 | ✓ | l'état actuel ne permet pas l'opération (ex. file de lecture vide) |
| 13 | `Internal` | 500 | — | panne interne (base de données, `image-service` injoignable...) |
| 16 | `Unauthenticated` | 401 | ✓ | token de session manquant, invalide, révoqué ou expiré — sur **toute** RPC, pas seulement `AuthService` |
| 12 | `Unimplemented` | — (gRPC only) | — | RPC pas encore implémentée côté serveur (aucune aujourd'hui) |

## Côté client

Comment l'app Flutter obtient le token, le range, l'attache à chaque appel et
réagit quand le serveur le refuse : [`docs/auth-client.md`](../auth-client.md).
Un point y est une décision du client et non de l'API — l'app interdit tout
sauf l'écran de vérification tant que `email_verified` est faux, alors que le
serveur, lui, laisse un compte non vérifié appeler n'importe quelle RPC.
