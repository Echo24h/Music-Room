# Installation

Ce guide explique comment installer Music Room sur une machine Linux (Ubuntu) et lancer l'app sur un émulateur Android. Compter environ une heure la première fois, en grande partie pour les téléchargements.

En résumé, une fois les prérequis installés :

```bash
make doctor     # vérifie que tout est installé
make            # backend
make seed       # données de démo
make frontend   # émulateur + app
```

## 0. Évaluation : une machine avec Docker et rien d'autre

Les machines d'évaluation n'ont ni Go, ni Flutter, ni SDK Android, ni Python, ni `/dev/kvm`. Tout ce qui suit tourne dans des conteneurs, à partir d'un simple `git clone`. Il faut une machine **Linux x86_64 avec Docker** (Compose v2 et buildx).

```bash
make eval-check   # vérifie Docker, Compose, buildx, la RAM et le disque
make eval         # backend + données de démo + le téléphone
```

`make eval` enchaîne :

1. `make all` : construit et démarre toute la stack (Postgres, Redis, OpenFGA, backend, service d'images).
2. `make seed` : remplit la base avec le monde de démo et 200 comptes « bots » pour la démo de charge. Cette étape est sautée si la base est déjà remplie.
3. `make phone` : construit l'app Flutter pour Linux dans Docker (le code généré, stubs Dart et client OpenAPI, est produit dans l'image), puis la lance dans un conteneur, sur un écran virtuel à la taille d'un téléphone.

L'écran du téléphone s'affiche ensuite dans le navigateur, sur **http://localhost:6080**. On se connecte avec `alex@musicroom.test` / `musicroom42`.

Pourquoi pas un émulateur Android : sans `/dev/kvm`, l'émulateur x86_64 refuse de démarrer. Le « téléphone » est donc la version Linux de la même app. Elle passe par le même code réseau que sur Android (gRPC), seule la fenêtre change. Le son passe à part, puisque noVNC n'en transporte pas : PulseAudio dans le conteneur, envoyé au navigateur par `frontend/phone/sound.js`. Il démarre seul, ou au premier clic si le navigateur bloque la lecture automatique. Le bouton en haut à droite le coupe. Pas de GPS non plus : le bouton **📍**, à côté, choisit la position du téléphone (Paris, Lyon, Marseille, des coordonnées, ou aucune). Elle sert aux événements où seules les personnes présentes sur place peuvent voter : avec deux téléphones, l'un à Paris et l'autre à Lyon, on voit l'un voter et l'autre être refusé.

| Commande | Effet |
|----------|-------|
| `make phone-2` | Un second téléphone sur http://localhost:6081, pour montrer deux comptes qui collaborent (par exemple `sarah@musicroom.test`, même mot de passe) |
| `make phone-stop` | Arrête les téléphones |
| `make phone-build` | Reconstruit l'image du téléphone après un changement du code de l'app. `make phone` ne la construit que si elle n'existe pas encore. Relancer ensuite `make phone`, qui recrée le téléphone sur la nouvelle image |
| `make loadtest-demo` | 100 bots votent dans « Friday Warm-up — Live » pendant qu'Alex regarde l'événement sur le téléphone. Le tableau de bord k6 est sur http://localhost:5665 |
| `make docker-api-test` | La suite de tests de l'API (Python), dans un conteneur |
| `make loadtest` | Mesure de la charge supportée (V.7), voir [docs/load-testing.md](docs/load-testing.md) |

**Connexion avec un compte 42 ou Google.** Les boutons « Continue with 42 » et « Continue with Google » ne s'activent qu'avec les identifiants des apps dans le `.env` à la racine (`APP_OAUTH_INTRA42_CLIENT_ID`/`_SECRET` et `APP_OAUTH_GOOGLE_CLIENT_ID`/`_SECRET`, voir `.env.example`). Tant que l'app Google est en mode « Testing », seuls les comptes Google ajoutés comme testeurs peuvent se connecter. Ce fichier n'est pas dans git : il faut l'apporter sur la machine d'évaluation avant `make eval`. Le téléphone lit les ID au moment de sa construction : après avoir rempli `.env`, lancer `make phone-build` puis `make phone`. La page de connexion du fournisseur s'ouvre dans une fenêtre du téléphone, et la croix en haut de cette fenêtre annule la connexion.
| `make seed-reset SEED_ARGS="-loadtest 200"` | Remet les données de démo à zéro. Les événements « en cours » sont datés par rapport au moment du seed, donc à relancer le jour même |
| `make apk` | L'APK Android, pour un vrai téléphone, vers `dist/music-room.apk` (voir plus bas) |

Le premier `make eval` télécharge environ 15 Go d'images et compile l'app (une dizaine de minutes). Ensuite, tout est en cache.

À savoir :

- **Sans réseau fiable le jour J** : la veille, sur une machine où tout fonctionne, lancer `make all phone-build` puis `make eval-images-save`. On emporte ensuite `dist/images.tar`, et sur la machine d'évaluation on lance `make eval-images-load` avant `make eval`. L'image doit être construite sur une machine x86_64, comme celles de l'évaluation.
- **Sur Mac** (Apple Silicon ou Intel), tout fonctionne, y compris le téléphone. L'image est construite pour l'architecture de la machine, donc on peut répéter la démo sur son Mac.
- **Un vrai téléphone Android** : `make apk` construit l'APK (en émulation x86_64 sur un Mac, donc lentement). L'app y vise l'adresse de la machine sur le réseau local, devinée par le Makefile et affichée à la fin. Si la machine a plusieurs adresses, on la donne : `make apk APK_BACKEND_HOST=192.168.1.20`. Le téléphone doit être sur le même réseau et pouvoir joindre les ports 50051 et 8081 de la machine.
- **Après la mise à jour qui a retiré l'émulateur**, le réseau Docker n'a plus de sous-réseau fixe. Si `make all` se plaint du réseau existant, lancer `make clean` une fois (les données sont conservées).

## 1. Prérequis

### Outils système

| Outil | Pourquoi | Installation |
|-------|----------|--------------|
| Docker et Docker Compose | Toute la stack backend tourne dans Docker | [docs.docker.com](https://docs.docker.com/engine/install/ubuntu/), puis `sudo usermod -aG docker $USER` et se reconnecter |
| Go | Seulement pour installer les outils de génération de code | [go.dev/doc/install](https://go.dev/doc/install) |
| Flutter | Pour compiler et lancer l'app | [docs.flutter.dev](https://docs.flutter.dev/get-started/install/linux) |
| Android Studio | Pour obtenir le SDK Android | [developer.android.com/studio](https://developer.android.com/studio) |

Dans Android Studio, ouvrir **Settings > Languages & Frameworks > Android SDK > SDK Tools** et cocher ces trois outils :

- Android SDK Command-line Tools
- Android SDK Platform-Tools
- Android Emulator

Pour que l'émulateur soit fluide, l'utilisateur doit avoir accès à KVM : `sudo usermod -aG kvm $USER`, puis se reconnecter. Sans KVM (c'est le cas des machines de l'école), l'émulateur ne démarre pas : utiliser `make frontend-linux`, ou `make phone` (section 0).

### Outils de génération de code

`make` régénère le code gRPC et sqlc. Pour ça, il lui faut `buf`, `sqlc` et six plugins protoc. Une seule commande les installe, avec les versions utilisées par le projet :

```bash
make tools
```

Ils sont installés dans `$(go env GOPATH)/bin` et `~/.pub-cache/bin`, et ces deux dossiers doivent être dans le `PATH`. Si ce n'est pas déjà le cas, ajouter cette ligne à `~/.bashrc`, puis ouvrir un nouveau terminal :

```bash
export PATH="$PATH:$(go env GOPATH)/bin:$HOME/.pub-cache/bin"
```

### Vérifier l'installation

```bash
make doctor
```

Cette commande liste chaque outil avec `ok` ou `MISSING`, et indique comment installer ceux qui manquent.

## 2. Lancer le backend

```bash
cp .env.example .env    # optionnel : credentials OAuth, SMTP, etc.
make
```

`make` génère le code (protobuf et sqlc), puis construit et démarre toute la stack Docker : Postgres, Redis, OpenFGA, le backend et le service d'images. Le backend écoute ensuite sur `localhost:50051` (gRPC) et `localhost:8081` (HTTP).

### Données de démo

```bash
make seed
```

Cette commande remplit la base avec 122 comptes, des playlists, des événements, etc. Tous les comptes ont le mot de passe `musicroom42`. Le compte principal est `alex@musicroom.test`. Le détail est dans [docs/init_script_doc.md](docs/init_script_doc.md).

## 3. Lancer l'app sur l'émulateur Android

```bash
cp frontend/app/.env.example frontend/app/.env    # optionnel : identifiants OAuth, etc.
make frontend
```

Sans `frontend/app/.env`, l'app utilise les valeurs par défaut, qui suffisent pour le backend local.

Cette commande enchaîne automatiquement :

1. Elle crée un émulateur si la machine n'en a aucun (environ 1,5 Go à télécharger, clavier du PC activé).
2. Elle génère le client HTTP de l'app, si besoin via Docker.
3. Elle installe les dépendances Flutter.
4. Elle démarre l'émulateur s'il n'est pas déjà allumé et attend la fin de son démarrage.
5. Elle compile et lance l'app, branchée sur le backend local.

Le premier build prend plusieurs minutes. Ensuite, dans le terminal :

| Touche | Effet |
|--------|-------|
| `r` | Recharge l'app après une modification du code (hot reload) |
| `R` | Redémarre l'app |
| `q` | Quitte |

### Options

| Commande | Effet |
|----------|-------|
| `make frontend EMULATOR=<nom>` | Choisit l'émulateur (liste avec `emulator -list-avds`). S'il n'existe pas, il est créé |
| `make frontend-second` | Lance l'app sur un second émulateur, par exemple pour tester avec deux comptes. À lancer dans un autre terminal, une fois le premier `make frontend` démarré. Prévoir environ 3 Go de RAM en plus |
| `make frontend ANDROID_BACKEND_HOST=<ip>` | Vise un autre backend. Par défaut `10.0.2.2`, l'adresse du PC vue depuis l'émulateur |
| `make frontend-linux` | Lance l'app dans une fenêtre Linux, sans émulateur |
| `make run-ios` | iOS : nécessite un Mac avec Xcode |

La version web n'est pas supportée : l'app utilise du gRPC natif, qui ne fonctionne pas dans un navigateur.

## 4. Commandes utiles

| Commande | Effet |
|----------|-------|
| `make help` | Liste toutes les commandes |
| `make seed-reset` | **Efface toute la base**, puis remet les données de démo |
| `make api-test` | Lance la suite de tests de l'API (Python) |
| `make activity-logs` | Affiche les derniers logs d'activité |
| `make clean` | Arrête les conteneurs |
| `make fclean` | **Supprime tout**, y compris les volumes Docker (la base est perdue) |
