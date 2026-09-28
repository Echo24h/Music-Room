# `AuthService` — V.1 Utilisateur (compte)

Exposé en REST/JSON comme les cinq autres services (`RegisterAuthServiceHandlerFromEndpoint`,
`cmd/main.go`) — rien de spécifique à gRPC natif ici. Implémenté dans
`internal/auth/*` (un sous-package par RPC ou groupe de RPC : `register`,
`login`, `logout`, `emailverif`, `oauth`, `passwordreset`) et assemblé dans
`internal/services/auth_service.go`, qui traduit les erreurs de domaine en
codes gRPC (`toGRPCError`, plus quelques cas traités RPC par RPC quand le
même type d'erreur mérite un code différent selon le contexte — voir
[`LinkOAuthAccount`](#linkoauthaccount)/[`UnlinkOAuthAccount`](#unlinkoauthaccount)).

Aucune RPC de ce service ne nomme d'objet par `*_public_id` : tout agit sur
le compte de la session (résolue depuis le token), jamais sur un id fourni
par le client — donc pas de la nuance UUID-public/int64-serveur qui
concerne les cinq autres services ([`README.md`](README.md#authentification)).

| RPC | REST | Session requise | Sujet |
| --- | --- | --- | --- |
| [`Register`](#register) | `POST /v1/auth/register` | — | V.1 : création de compte email/mot de passe |
| [`Login`](#login) | `POST /v1/auth/login` | — | V.1 : connexion par email/mot de passe |
| [`Logout`](#logout) | `POST /v1/auth/logout` | le token, lu par le handler | V.1 : révoque la session courante |
| [`RequestEmailVerification`](#requestemailverification) | `POST /v1/auth/email/request` | **oui** | V.1 : *"the application must demand a mail validation"* |
| [`VerifyEmail`](#verifyemail) | `POST /v1/auth/email/verify` | **oui** | V.1 : consomme le code de vérification |
| [`OAuthLogin`](#oauthlogin) | `POST /v1/auth/oauth/login` | — | V.1 + V.5 : connexion/inscription sociale |
| [`RequestPasswordReset`](#requestpasswordreset) | `POST /v1/auth/password/request` | — | V.1 : envoie un code de réinitialisation |
| [`ResetPassword`](#resetpassword) | `POST /v1/auth/password/reset` | — | V.1 : consomme le code, change le mot de passe |
| [`LinkOAuthAccount`](#linkoauthaccount) | `POST /v1/auth/oauth/link` | **oui** | V.1 : rattache un provider à un compte existant |
| [`UnlinkOAuthAccount`](#unlinkoauthaccount) | `POST /v1/auth/oauth/unlink` | **oui** | V.1 : détache un provider |

Quatre RPC (`RequestEmailVerification`, `VerifyEmail`, `LinkOAuthAccount`,
`UnlinkOAuthAccount`) passent par l'intercepteur d'authentification : elles
agissent sur le compte de la session, jamais sur un compte nommé dans la
requête ([`authz-enforcement.md`](../authz-enforcement.md)). `Logout` reste
publique pour que se déconnecter avec une session déjà morte réussisse quand
même ; `RequestPasswordReset`/`ResetPassword`/`Register`/`Login`/`OAuthLogin`
sont les portes d'entrée, forcément publiques.

---

## `Register`

`POST /v1/auth/register`

Crée un compte email/mot de passe. `display_name` est unique en base
(`users.display_name`) au même titre que `email`. Envoie aussitôt le premier
code de vérification ; un échec d'envoi est loggé mais ne défait pas le
compte (voir [`RequestEmailVerification`](#requestemailverification)).

**Request** (`RegisterRequest`)

| Champ | Type | Description |
| --- | --- | --- |
| `email` | `string` | Adresse email, unique (`citext`, insensible à la casse). Validée avec `net/mail.ParseAddress`. |
| `password` | `string` | En clair sur le fil (TLS en prod) ; jamais persisté — hashé en Argon2id avant écriture. Longueur minimale : `APP_MIN_PASSWORD_LENGTH` (défaut et plancher absolu : 8). |
| `display_name` | `string` | Pseudo affiché, unique, non vide. |

**Response** (`RegisterResponse`)

| Champ | Type | Description |
| --- | --- | --- |
| `user_public_id` | `string` (UUID) | Identifiant public du compte créé — jamais l'id interne `bigint`. |
| `display_name` | `string` | Écho du pseudo. |
| `email` | `string` | Écho de l'email. |

**Erreurs**

| Code | Quand |
| --- | --- |
| `AlreadyExists` | `email` ou `display_name` déjà pris. |
| `InvalidArgument` | `email` invalide, `password` trop court, ou `display_name` vide (`register.ErrEmailInvalid`/`ErrPasswordTooShort`/`ErrDisplayNameInvalid`). |

---

## `Login`

`POST /v1/auth/login`

**Request** (`LoginRequest`)

| Champ | Type | Description |
| --- | --- | --- |
| `email` | `string` | |
| `password` | `string` | |

**Response** (`LoginResponse`)

| Champ | Type | Description |
| --- | --- | --- |
| `session_token` | `string` | Token de session opaque en clair, **une seule fois** — le serveur ne stocke que son empreinte SHA-256 (`user_sessions.token_hash`). À présenter ensuite en métadonnée gRPC `authorization: Bearer <token>` (voir [`Logout`](#logout)). |
| `expires_at_unix` | `string` *(int64)* | Expiration absolue de la session, timestamp Unix. Durée de vie : `APP_SESSION_TTL_DAYS` (défaut 30 jours). La session est aussi refusée après `APP_SESSION_IDLE_DAYS` (défaut 7 jours) sans requête — cette seconde échéance glisse et n'est donc pas renvoyée. |
| `user_public_id` | `string` (UUID) | |
| `display_name` | `string` | |
| `email` | `string` | |
| `email_verified` | `bool` | `false` tant que [`VerifyEmail`](#verifyemail) n'a pas réussi. Le client s'en sert pour exiger la vérification ; le serveur ne bloque pas un compte non vérifié. |

**Erreurs**

| Code | Quand |
| --- | --- |
| `Unauthenticated` | Email inconnu, mot de passe incorrect, **ou** compte créé uniquement par OAuth (pas de `password_hash`) — une seule et même erreur (`login.ErrInvalidCredentials`) dans les trois cas, pour ne pas révéler quels emails ont un compte. |

---

## `Logout`

`POST /v1/auth/logout`

Révoque la session portant le token présenté — pas dans le corps du
message (`LogoutRequest` est vide), dans la métadonnée gRPC
`authorization: Bearer <token>` (`internal/services/authctx.go:bearerToken`).

**Request** (`LogoutRequest`) — vide ; le token vient de la métadonnée.

**Response** (`LogoutResponse`) — vide.

**Erreurs**

| Code | Quand |
| --- | --- |
| `Unauthenticated` | Métadonnée `authorization` absente ou mal formée (pas de préfixe `Bearer `, ou vide après). |

Un token **inconnu ou déjà révoqué** n'est **pas** une erreur : succès
silencieux (`logout.Service.Logout`) — répondre autrement dirait à
l'appelant quels tokens existent encore.

---

## `RequestEmailVerification`

`POST /v1/auth/email/request`

**Authentifiée.** Renvoie un code au compte de la session (le premier part
avec [`Register`](#register)). L'adresse vient de la base, jamais de la
requête : un client ne peut pas faire envoyer un mail à un tiers. Invalide
le code précédent — un seul code utilisable à la fois.

**Request** (`RequestEmailVerificationRequest`) — vide.

**Response** (`RequestEmailVerificationResponse`) — vide.

**Erreurs**

| Code | Quand |
| --- | --- |
| `Unauthenticated` | Pas de session valide. |
| `FailedPrecondition` | Le compte est déjà vérifié (`emailverif.ErrAlreadyVerified`). |

---

## `VerifyEmail`

`POST /v1/auth/email/verify`

**Authentifiée.** Consomme un code de vérification à usage unique
(`user_tokens`, `purpose='email_verification'`) et marque l'email vérifié
(`users.email_verified_at`). Le code doit appartenir au compte de la session :
sans ce lien, deviner 6 chiffres sans être connecté validait le compte de
n'importe qui.

**Request** (`VerifyEmailRequest`)

| Champ | Type | Description |
| --- | --- | --- |
| `code` | `string` | Code à 6 chiffres, envoyé par email (`security.NewEmailCode`, `crypto/rand`). |

**Response** (`VerifyEmailResponse`) — vide.

**Erreurs**

| Code | Quand |
| --- | --- |
| `Unauthenticated` | Pas de session valide. |
| `InvalidArgument` | Code inconnu, déjà consommé, émis pour un autre compte, **ou** expiré (TTL `APP_EMAIL_CODE_TTL_MINUTES`, défaut 15 min) — une seule erreur pour les trois cas (`emailverif.ErrInvalidCode`), même raisonnement que `Login`. |
| `FailedPrecondition` | Le compte est déjà vérifié (`emailverif.ErrAlreadyVerified`) — cas distinct des précédents : le code lui-même était valide. |

Le code ne quitte le serveur que par mail : `tests/auth/test_verify_email.py`
pose donc en base un token qu'il connaît (`issue_email_verification_code`)
plutôt que de lire la boîte de réception.

Le client Flutter fait de cet écran un passage obligé tant que
`email_verified` est faux — une règle **du client**, pas du serveur, qui lui
laisse toutes les autres RPC ouvertes à un compte non vérifié
([`auth-client.md`](../auth-client.md)).

---

## `OAuthLogin`

`POST /v1/auth/oauth/login`

Connexion/inscription sociale (Google, Facebook, et 42 en bonus).
Implémenté dans `internal/auth/oauth/` : un `Registry` (`provider.go`) ne
contient que les providers dont les identifiants
(`APP_OAUTH_<PROVIDER>_CLIENT_ID/SECRET`) sont renseignés
(`cmd/main.go:buildOAuthRegistry`) — un provider non configuré n'est pas
enregistré plutôt que d'échouer à l'usage.

**Request** (`OAuthLoginRequest`)

| Champ | Type | Description |
| --- | --- | --- |
| `provider` | `string` | `google` \| `facebook` \| `intra42`. Doit correspondre à un provider configuré (voir ci-dessus) et à une valeur de l'enum `oauth_provider`. |
| `code` | `string` | Code d'autorisation OAuth reçu par le client après le flux navigateur. |
| `redirect_uri` | `string` | Doit correspondre exactement à l'URI enregistrée chez le provider — utilisée pour l'échange code → token, jamais suivie côté serveur. |

**Response** (`OAuthLoginResponse`) — mêmes champs que `LoginResponse` : le
client ne voit pas la différence entre une connexion par mot de passe et une
connexion sociale, `email_verified` compris (un provider qui ne certifie pas
l'adresse laisse `email_verified_at` nul, exactement comme un compte créé
par mot de passe sans code vérifié).

| Champ | Type | Description |
| --- | --- | --- |
| `session_token` | `string` | |
| `expires_at_unix` | `string` *(int64)* | |
| `user_public_id` | `string` (UUID) | |
| `display_name` | `string` | |
| `email` | `string` | |
| `email_verified` | `bool` | Même sémantique que sur `LoginResponse`. |

**Erreurs**

| Code | Quand |
| --- | --- |
| `InvalidArgument` | `provider` ne correspond à aucun provider configuré (`oauth.ErrUnknownProvider`). |
| `FailedPrecondition` | Le provider n'a renvoyé aucun email (`oauth.ErrNoEmail`) — cas connu de Facebook (compte créé par téléphone, ou email non partagé) ; `users.email` étant `NOT NULL`, le compte ne peut pas être créé. Pas de demande d'email de secours au client (prévue par `docs/data-model.md` §5, pas faite). |
| `Unauthenticated` | Échange du code contre un token échoué côté provider (`oauth.ErrExchangeFailed`), ou identité déjà liée à un **autre** compte (`user.ErrIdentityAlreadyLinked`). |

**Résolution du compte** (`Service.resolveUser`, dans cet ordre) :

1. **Identité déjà liée** (`user_oauth_accounts`, unique par
   `(provider, provider_user_id)`) → connexion directe.
2. **Email déjà connu** → liaison automatique de l'identité au compte
   existant, puis connexion. *Limite connue documentée dans le code* :
   quelqu'un qui contrôle un compte provider portant l'email d'un
   utilisateur existant prend son compte ; acceptable tant que la
   vérification email n'est pas généralisée.
3. **Inconnu** → création du compte (sans `password_hash`) puis liaison ;
   `email_verified_at` posé immédiatement si le provider l'a lui-même
   vérifié.

`intra42` (migration `00015_oauth_intra42.sql`) est un provider bonus, pas
demandé par le sujet — utile pour tester le flux en interne sans dépendre
d'un compte Google/Facebook.

---

## `RequestPasswordReset`

`POST /v1/auth/password/request`

Émet un code de réinitialisation à usage unique, envoyé par email — même
mécanisme que la vérification d'email (`onetimecode`), même TTL
(`APP_EMAIL_CODE_TTL_MINUTES` : le nom de la variable ne dit que "email",
mais elle gouverne les deux usages, qui partagent la même instance
`onetimecode.Service`) et même limite de 5 tentatives par code
(`onetimecode.DefaultMaxAttempts`).

**Réponse toujours identique**, que l'email corresponde à un compte ou non
(anti-énumération) : l'appel ne renvoie **jamais** d'erreur au client, même
si l'email est inconnu, le compte suspendu, ou l'envoi du mail échoue —
`AuthServer.RequestPasswordReset` logge l'erreur côté serveur et répond
quand même une réponse vide. Contrairement à
[`RequestEmailVerification`](#requestemailverification) (authentifiée, donc
sans raison de cacher un échec à l'appelant), cette RPC est publique : elle
reçoit un email quelconque, potentiellement celui de quelqu'un d'autre.

**Request** (`RequestPasswordResetRequest`)

| Champ | Type | Description |
| --- | --- | --- |
| `email` | `string` | |

**Response** (`RequestPasswordResetResponse`) — vide, toujours.

**Erreurs** — aucune, par design (voir ci-dessus).

---

## `ResetPassword`

`POST /v1/auth/password/reset`

Consomme le code émis par [`RequestPasswordReset`](#requestpasswordreset) et
remplace le mot de passe. Révoque **toutes** les sessions actives du compte,
dans la même transaction que le changement de mot de passe
(`user.Repository.ResetPassword`, raison `password_change`) — un mot de
passe compromis ne laisse aucune session ouverte derrière lui.

**Request** (`ResetPasswordRequest`)

| Champ | Type | Description |
| --- | --- | --- |
| `email` | `string` | |
| `code` | `string` | |
| `new_password` | `string` | Longueur minimale : `APP_MIN_PASSWORD_LENGTH` (même règle qu'à l'inscription). |

**Response** (`ResetPasswordResponse`) — vide.

**Erreurs**

| Code | Quand |
| --- | --- |
| `InvalidArgument` | `new_password` trop court (`passwordreset.ErrPasswordTooShort`, alias de `register.ErrPasswordTooShort`), **ou** code inconnu/déjà consommé/expiré/émis pour un autre compte (`passwordreset.ErrInvalidCode`, alias de `onetimecode.ErrInvalidCode`) — un email inconnu ou un compte suspendu retombe aussi sur ce cas plutôt qu'une erreur distincte (même anti-énumération que `Login`). |

---

## `LinkOAuthAccount`

`POST /v1/auth/oauth/link`

**Authentifiée.** Rattache un provider OAuth au compte de la session — pour
un compte créé par mot de passe qui veut aussi pouvoir se connecter par
Google/Facebook. Gérée par un `switch` dédié dans le handler
(`AuthServer.LinkOAuthAccount`), pas seulement par `toGRPCError` partagé :
les mêmes erreurs de domaine reçoivent un code différent ici qu'à
[`OAuthLogin`](#oauthlogin), parce que le contexte change ce qu'il est
raisonnable de révéler — l'appelant est déjà authentifié, donc plus de
raison de cacher "ce compte est déjà lié ailleurs" derrière un
`Unauthenticated` générique.

**Request** (`LinkOAuthAccountRequest`)

| Champ | Type | Description |
| --- | --- | --- |
| `provider` | `string` | |
| `code` | `string` | Code d'autorisation OAuth reçu par le client après le flux navigateur. |
| `redirect_uri` | `string` | Doit correspondre exactement à l'URI enregistrée chez le provider. |

**Response** (`LinkOAuthAccountResponse`) — vide.

**Erreurs**

| Code | Quand |
| --- | --- |
| `AlreadyExists` | L'identité provider est déjà liée à **un autre** compte (`user.ErrIdentityAlreadyLinked`), ou ce provider est déjà lié **à ce compte** (`user.ErrProviderAlreadyLinked`) — 409 ici, alors qu'`OAuthLogin` renvoie `Unauthenticated` pour le premier cas (anti-énumération à la connexion, pas de raison de le cacher une fois authentifié). |
| `InvalidArgument` | `provider` ne correspond à aucun provider **configuré** (`oauth.ErrUnknownProvider` — voir [`OAuthLogin`](#oauthlogin) ; en pratique le cas le plus probable tant que `APP_OAUTH_*_CLIENT_ID/SECRET` ne sont pas renseignés), **ou** échange du code contre un token échoué côté provider (`oauth.ErrExchangeFailed`) — `OAuthLogin` renvoie `Unauthenticated` pour cette deuxième erreur, même raisonnement que pour `AlreadyExists` ci-dessus. |
| `Unauthenticated` | Pas de session valide. |

---

## `UnlinkOAuthAccount`

`POST /v1/auth/oauth/unlink`

**Authentifiée.** Détache un provider du compte de la session. Refusé si
c'est le **dernier moyen de connexion** : un compte sans `password_hash` qui
n'a plus qu'un seul provider lié ne peut pas le détacher, sous peine de
devenir inaccessible (`user.Repository.UnlinkOAuthIdentity`, qui verrouille
la ligne `users` le temps de compter les providers restants en transaction —
pas de fenêtre où deux unlink concurrents laisseraient le compte sans aucun
moyen de connexion).

**Request** (`UnlinkOAuthAccountRequest`)

| Champ | Type | Description |
| --- | --- | --- |
| `provider` | `string` | |

**Response** (`UnlinkOAuthAccountResponse`) — vide.

**Erreurs**

| Code | Quand |
| --- | --- |
| `InvalidArgument` | `provider` ne correspond à aucun provider **configuré** (`oauth.ErrUnknownProvider`, vérifié *avant* même de regarder si ce compte l'a lié — en pratique le cas le plus probable tant qu'aucun provider n'est configuré, voir [`OAuthLogin`](#oauthlogin)). |
| `FailedPrecondition` | Détacherait le dernier moyen de connexion (`user.ErrLastLoginMethod`). |
| `NotFound` | Ce provider **est** configuré mais n'était pas lié à ce compte (`user.ErrProviderNotLinked`). |
| `Unauthenticated` | Pas de session valide. |
