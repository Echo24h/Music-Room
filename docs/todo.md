# Music Room — Ce qui reste à faire

Suivi des trous par rapport au sujet (`en.subject.pdf`), en regard de l'état
décrit dans [`docs/api/`](api/README.md).

---

## 1. V.1 Utilisateur

- **Réinitialisation de mot de passe oublié** — demandée explicitement,
  aucune RPC. (Connexion/inscription sociale Facebook/Google, profil avec
  visibilité par champ, préférences musicales, demandes d'ami, blocage et
  avatar (upload + resize via `image-service`) sont faits — voir
  [`api/auth-service.md`](api/auth-service.md#oauthlogin) et
  [`api/user-service.md`](api/user-service.md).)
- **`RequestEmailVerification` est un stub** — renvoie `Unimplemented`
  ("needs the auth interceptor", `internal/services/auth_service.go`).
  `VerifyEmail`, lui, marche (couvert par `tests/auth/test_verify_email.py`,
  qui pose le code directement en base faute d'un moyen de l'obtenir par
  l'API).
- **`toGRPCError` ne traduit pas les erreurs de validation de `Register`**
  (`register.ErrEmailInvalid`/`ErrPasswordTooShort`/`ErrDisplayNameInvalid`) —
  elles tombent dans le cas par défaut et ressortent en `Internal` plutôt
  qu'`InvalidArgument` (`tests/auth/test_register.py` documente ce
  comportement tel quel).

## 2. V.6 Sécurisation — le trou le plus critique

- **Aucun intercepteur gRPC ne vérifie le `session_token`.** `Login` en
  émet un, mais rien ne le lit ensuite : chaque service fait confiance à
  l'`user_id` fourni tel quel dans le corps de la requête. Tant que ce
  n'est pas câblé (middleware qui résout le token → `Identity` via
  `internal/auth/authn`, puis injecte l'utilisateur authentifié dans le
  contexte au lieu de faire confiance au `user_id` du payload), **tous les
  contrôles d'autorisation ajoutés cette session (visibilité, licence,
  délégation) peuvent être contournés en mentant sur `user_id`.**
- **Aucun log d'activité.** `activity_logs` existe (table partitionnée,
  25 partitions mensuelles), mais rien ne l'écrit. Le sujet exige un log par
  action mobile avec plateforme/appareil/version d'application — les
  colonnes `devices.platform/model/app_version` existent justement pour ça
  (`docs/data-model.md` §11 note), il manque l'intercepteur qui écrit la
  ligne.
- **Anti-bruteforce** — `login_attempts` existe en base ; pas vérifié ici
  si `internal/auth/login` le consulte pour limiter les tentatives (à
  auditer si besoin).

## 3. V.7 Montée en charge

Aucun test de charge, aucune configuration de serveur documentée. Le sujet
demande explicitement de mesurer et justifier le nombre d'utilisateurs
simultanés supportés sur les 3 services (outils suggérés : AB, Gatling,
Siege, Tsung, JMeter). Rien de tout ça n'existe encore dans le repo.

## 4. Bonus (non évalués tant que le mandatory n'est pas parfait)

Multi-plateforme web, IoT (IBeacon), abonnement payant, mode hors-ligne —
aucun commencé, et le sujet est explicite : *"the bonus part will only be
assessed if the mandatory part is PERFECT."* Pas une priorité avant que
§1–§3 soient traités.
