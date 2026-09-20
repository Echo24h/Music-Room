# `AuthService` — V.1 Utilisateur (compte)

**gRPC uniquement : aucune de ces RPC n'a de mapping REST.** Implémenté dans
`internal/auth/*` (un sous-package par RPC : `register`, `login`, `logout`,
`emailverif`, `oauth`) et assemblé dans `internal/services/auth_service.go`,
qui traduit les erreurs de domaine en codes gRPC (`toGRPCError`).

| RPC | Session requise | Sujet |
| --- | --- | --- |
| [`Register`](#register) | — | V.1 : création de compte email/mot de passe |
| [`Login`](#login) | — | V.1 : connexion par email/mot de passe |
| [`Logout`](#logout) | le token, lu par le handler | V.1 : révoque la session courante |
| [`RequestEmailVerification`](#requestemailverification) | **oui** | V.1 : *"the application must demand a mail validation"* |
| [`VerifyEmail`](#verifyemail) | **oui** | V.1 : consomme le code de vérification |
| [`OAuthLogin`](#oauthlogin) | — | V.1 + V.5 : connexion/inscription sociale |

Les deux RPC de vérification sont les seules d'`AuthService` à passer par
l'intercepteur d'authentification : elles agissent sur le compte de la
session, jamais sur un compte nommé dans la requête
([`authz-enforcement.md`](../authz-enforcement.md)). `Logout` reste publique
pour que se déconnecter avec une session déjà morte réussisse quand même.

**Manque pour V.1 (voir [`docs/todo.md`](../todo.md) §1) :** réinitialisation
de mot de passe oublié — aucune RPC.

---

## `Register`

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

**Response** (`OAuthLoginResponse`) — comme `LoginResponse`, à un champ
près : le client ne voit pas la différence entre une connexion par mot de
passe et une connexion sociale. **Écart connu** : `email_verified` a été
ajouté à `LoginResponse` et pas ici, donc un client connecté par OAuth ne
sait pas s'il doit réclamer une vérification — alors que le cas existe
(un provider qui ne certifie pas l'adresse laisse `email_verified_at` nul).
Voir [`todo.md`](../todo.md) §2.2.

| Champ | Type | Description |
| --- | --- | --- |
| `session_token` | `string` | |
| `expires_at_unix` | `string` *(int64)* | |
| `user_public_id` | `string` (UUID) | |
| `display_name` | `string` | |
| `email` | `string` | |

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
