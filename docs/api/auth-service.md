# `AuthService` — V.1 Utilisateur (compte)

**gRPC uniquement : aucune de ces RPC n'a de mapping REST.** Implémenté dans
`internal/auth/*` (un sous-package par RPC : `register`, `login`, `logout`,
`emailverif`, `oauth`) et assemblé dans `internal/services/auth_service.go`,
qui traduit les erreurs de domaine en codes gRPC (`toGRPCError`).

| RPC | Sujet |
| --- | --- |
| [`Register`](#register) | V.1 : création de compte email/mot de passe |
| [`Login`](#login) | V.1 : connexion par email/mot de passe |
| [`Logout`](#logout) | V.1 : révoque la session courante |
| [`RequestEmailVerification`](#requestemailverification) | V.1 : *"the application must demand a mail validation"* |
| [`VerifyEmail`](#verifyemail) | V.1 : consomme le code de vérification |
| [`OAuthLogin`](#oauthlogin) | V.1 + V.5 : connexion/inscription sociale |

**Manque pour V.1 (voir [`docs/todo.md`](../todo.md) §1) :** réinitialisation
de mot de passe oublié — aucune RPC.

---

## `Register`

Crée un compte email/mot de passe. `display_name` est unique en base
(`users.display_name`) au même titre que `email`.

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
| `Internal` | **Écart connu** : `email` invalide, `password` trop court, ou `display_name` vide devraient renvoyer `InvalidArgument` (`register.ErrEmailInvalid`/`ErrPasswordTooShort`/`ErrDisplayNameInvalid` existent bien côté domaine), mais `toGRPCError` n'a pas de cas pour ces trois erreurs : elles tombent dans le `default` et ressortent en `Internal`. `tests/auth/test_register.py` documente ce comportement tel quel plutôt que de le corriger silencieusement. |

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
| `expires_at_unix` | `string` *(int64)* | Expiration absolue de la session, timestamp Unix. Durée de vie : `APP_SESSION_TTL_DAYS` (défaut 30 jours). |
| `user_public_id` | `string` (UUID) | |
| `display_name` | `string` | |
| `email` | `string` | |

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

**Stub, non implémenté.** Renvoie toujours `Unimplemented` ("needs the auth
interceptor") : émettre le code suppose de savoir *qui* le demande, ce que
seul l'intercepteur d'authentification (absent, voir
[`docs/todo.md`](../todo.md) §2) pourrait fournir en toute sécurité.

**Request** (`RequestEmailVerificationRequest`) — vide.

**Response** (`RequestEmailVerificationResponse`) — vide.

**Erreurs**

| Code | Quand |
| --- | --- |
| `Unimplemented` | Toujours — quel que soit l'appelant. |

---

## `VerifyEmail`

Consomme un code de vérification à usage unique
(`user_tokens`, `purpose='email_verification'`) et marque l'email vérifié
(`users.email_verified_at`).

**Request** (`VerifyEmailRequest`)

| Champ | Type | Description |
| --- | --- | --- |
| `code` | `string` | Code à 6 chiffres, envoyé par email (`security.NewEmailCode`, `crypto/rand`). |

**Response** (`VerifyEmailResponse`) — vide.

**Erreurs**

| Code | Quand |
| --- | --- |
| `InvalidArgument` | Code inconnu, déjà consommé, **ou** expiré (TTL `APP_EMAIL_CODE_TTL_MINUTES`, défaut 15 min) — une seule erreur pour les trois cas (`emailverif.ErrInvalidCode`), même raisonnement que `Login`. |
| `FailedPrecondition` | Le compte est déjà vérifié (`emailverif.ErrAlreadyVerified`) — cas distinct des précédents : le code lui-même était valide. |

Puisque [`RequestEmailVerification`](#requestemailverification) n'émet
jamais de code, `tests/auth/test_verify_email.py` insère le token
directement en base pour exercer cette RPC.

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

**Response** (`OAuthLoginResponse`) — identique à `LoginResponse` : le
client ne voit pas la différence entre une connexion par mot de passe et
une connexion sociale.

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
