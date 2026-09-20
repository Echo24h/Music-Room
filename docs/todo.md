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

## 2. V.6 Sécurisation

Le token de session **est** maintenant vérifié, et le graphe de permissions
**est** maintenant lu : `internal/interceptor` authentifie puis autorise chaque
RPC avant le handler, table de politique par méthode, refus par défaut
(`docs/authz-enforcement.md`). Ce qui reste est listé ci-dessous, et une bonne
partie est du code Go précis, laissé en attente plutôt qu'écrit à moitié.

### 2.1 Le code Go qui manque, par ordre de gravité

**(a) `/ws` ne voit aucun intercepteur.** Le handler WebSocket de
`cmd/main.go` est un echo server monté directement sur le `http.ServeMux` : il
ne passe ni par `grpc.NewServer`, ni par la passerelle, donc ni par
l'authentification ni par l'autorisation. Tant qu'il ne fait qu'un echo ce
n'est pas exploitable ; le jour où il transporte des RPC, c'est un contournement
complet. Il faut, dans cet ordre : résoudre le token au handshake (le même
`authn.Authenticator`, le token en query string ou en sous-protocole puisqu'un
navigateur ne peut pas poser d'en-tête sur un WebSocket), attacher l'identité à
la connexion, et **re-vérifier à chaque message** — une connexion ouverte
survit à un changement de permission.

**(b) Les flux gRPC sont refusés en bloc.** `Interceptor.Stream()` répond
PermissionDenied à tout sauf la réflexion. C'est volontaire (aucune RPC
streaming n'existe encore, et ouvrir le transport « au cas où » est la manière
de laisser un trou), mais ça veut dire que la première RPC streaming ne marchera
pas avant qu'on écrive sa vérification. Elle a besoin de deux choses que
l'unaire n'a pas : le contrôle au handshake, et le **largage des abonnés qui
perdent le droit en cours de route** — un abonné entré quand la playlist était
publique continue sinon de recevoir les ops après le passage en privé
(`docs/permissions.md` §7, question ouverte 2).

**(c) La lecture de profil ne filtre pas champ par champ via le graphe.**
`GetUser` vérifie `user#can_view_profile` (la carte de base) puis redige les
sept champs en Go depuis `user_profiles.*_visibility` — voir le PLACEHOLDER
dans `internal/user/service.go`. Les tuples et les colonnes disent la même
chose aujourd'hui, mais ce sont deux sources. Il manque :

```go
// internal/authz/check.go
func (c *Client) BatchCheck(ctx context.Context, reqs []CheckRequest) ([]bool, error)
```

et, dans `GetUser`, un seul appel pour les sept relations
`can_view_first_name` … `can_view_preferences` sur `user:<uuid>` de la cible,
puis un champ vidé par `false`. **Un BatchCheck, pas sept Check** : sept
allers-retours sur un chemin de lecture, c'est le genre de détail qui fait
qu'on désactive la vérification plus tard. C'est le seul endroit de l'API qui
en a besoin, et c'est pour ça que `internal/authz` n'en expose pas encore.

**(d) Le contrôle de lecture d'un événement est encore en SQL.**
`internal/event/access.go:canControlPlayback` résout une licence dans
`device_control_licenses`. La règle est un OU entre deux objets
(`docs/permissions.md` §12) :

```go
// PlayNextInEventQueue / SetEventPlayback
allowed, _ := checker.Check(ctx, authz.CheckRequest{
    Subject: authz.UserRef(caller), Permission: authz.PermEventControlPlayback,
    Object:  authz.Object(authz.TypeEvent, eventPublicID),
})
if !allowed && devicePublicID != "" {
    // la relation dépend du bouton pressé : can_play_pause, can_seek,
    // can_change_song...
    allowed, _ = checker.Check(ctx, authz.CheckRequest{
        Subject: authz.UserRef(caller), Permission: permissionFor(action),
        Object:  authz.Object(authz.TypeDevice, devicePublicID),
        Context: map[string]any{
            "current_time":     authz.RequestTime(time.Now()),
            "request_event_id": eventPublicID, // license_active, pour une licence limitée à un événement
        },
    })
}
```

Ce n'est pas dans la table de politique parce qu'elle ne sait pas exprimer un OU
entre deux types d'objet, et que la relation dépend de l'action. Les constantes
`PermEventControlPlayback` et les cinq `PermDevice*` n'existent pas encore :
elles ne sont créées que quand elles ont un appelant.

**(e) `events.status` n'est vérifié nulle part.** Ni avant un vote, ni avant
une suggestion, ni avant une commande de lecture. `docs/permissions.md` §11 et
§12 le demandent : on ne suggère et on ne vote que dans un événement
`scheduled` ou `live`, on ne pilote la lecture que dans un `live` ou `paused`.
Ce n'est pas un tuple et ça ne le sera pas (le statut change à chaque pause, ce
serait une écriture de tuple par action). Le PLACEHOLDER est posé dans
`requireVoteResiduals` (`internal/event/access.go`) ; il faut d'abord décider ce
que `paused` autorise, et brancher `scheduler.go` sur les transitions.

**(f) Aucune liste n'est filtrée par les permissions.** `GetMusicEvents` ne
renvoie plus que les événements dont l'appelant est l'hôte (l'intercepteur
écrase `user_id` avec celui de la session), ce qui ferme la fuite mais supprime
au passage « voir les événements publics de quelqu'un d'autre ». Un vrai
listing, une recherche, un « les playlists que je peux voir » demandent
`ListObjects`, pas `Check` :

```go
// internal/authz/check.go
func (c *Client) ListObjects(ctx context.Context, subject string,
    permission Permission, objectType ObjectType) ([]string, error)
```

Filtrer un `SELECT` complet en Go est explicitement la manière dont un
événement privé fuite dans une recherche (`docs/permissions.md` §10).

**(g) ~~La fenêtre d'inactivité des sessions n'est pas appliquée.~~** Fait :
`authn.Authenticate` refuse une session inutilisée depuis
`APP_SESSION_IDLE_DAYS` (défaut 7 jours) et n'appelle `TouchSession` que si
`last_used_at` a plus d'une minute.

**(h) Aucun log d'activité.** Inchangé : `activity_logs` existe (table
partitionnée, 25 partitions mensuelles), rien ne l'écrit. C'est maintenant un
intercepteur de plus, à chaîner après celui des permissions, et **les refus
sont les lignes qui valent la peine** — `result_code = 7`. Les colonnes
`devices.platform/model/app_version` existent pour ça
(`docs/data-model.md` §11).

**(i) Anti-bruteforce** — `login_attempts` existe en base ; pas vérifié ici si
`internal/auth/login` le consulte. À auditer.

### 2.2 Dette laissée par ce changement

- **La suite de tests Python est rouge : 100 échecs sur 128, tous en 401.**
  C'est la conséquence assumée d'activer le refus par défaut : les tests
  insèrent leurs utilisateurs directement en base et appellent le REST sans
  token. Ils ne *peuvent* pas se connecter non plus, parce que **`AuthService`
  n'a pas de mapping REST** — il n'est même pas enregistré sur la passerelle
  (`RegisterAuthServiceHandlerFromEndpoint` manque dans `cmd/main.go`). Pour
  les remettre au vert : enregistrer AuthService sur la passerelle, puis une
  fixture `authed_api` dans `tests/conftest.py` qui s'inscrit, se connecte et
  pose `Authorization: Bearer`. Les 28 tests `tests/auth` sont épargnés : ils
  parlent gRPC via `grpcurl` et portent maintenant un vrai token.
  La même absence de mapping REST bloque le client web : l'app Flutter n'a
  pas de moitié web pour `AuthService`, donc un build web ne peut pas se
  connecter du tout ([`auth-client.md`](auth-client.md)).
- **Un aller-retour SQL par objet nommé dans une requête.**
  `internal/interceptor/resolver.go` traduit l'UUID public en id interne parce
  que les handlers et le SQL parlent en ids internes. L'état final sans
  résolution, c'est une requête de chargement qui porte sur `public_id` —
  `GetPlaylistByPublicID` plutôt que `GetPlaylistByID` — à faire une requête à
  la fois. Un cache est sûr (la correspondance est immuable) mais c'est un
  deuxième endroit où « ça existe encore ? » peut être faux.
- **`docs/api/*.md` décrit encore les champs int64 comme ceux que le client
  envoie.** Les chemins REST sont à jour, les tableaux de champs de chaque RPC
  ne le sont pas : ils devraient nommer les `*_public_id` et marquer les int64
  comme remplis par le serveur.
- **`OAuthLoginResponse` n'a pas de champ `email_verified`.** `LoginResponse`
  en a un (le client s'en sert pour imposer l'écran de vérification) ; la
  réponse OAuth ne l'a pas, alors que le cas existe — un provider qui ne
  certifie pas l'adresse laisse `email_verified_at` nul. Un client connecté
  par OAuth ne sait donc pas s'il doit réclamer un code. Un champ à ajouter
  dans le proto et à remplir dans `internal/auth/oauth`.
- **Il n'existe aucune RPC pour retirer une entrée de la file de vote**, alors
  que `queue_entry#can_remove` est dans le modèle depuis le début (le
  suggéreur, ou l'hôte). Ni pour changer le rôle d'un membre, ni pour
  transférer une propriété, ni pour supprimer une playlist ou un événement —
  les relations `can_manage_members`, `can_transfer_ownership` et `can_delete`
  n'ont donc aucun appelant.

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
