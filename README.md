# 🎵 Music Room
 
> Application mobile, connectée et collaborative pour l'écoute et la gestion de musique en groupe.
 
## 📋 Description
 
Music Room est un projet visant à mettre en œuvre l'ensemble des concepts nécessaires à la création d'une application mobile connectée et collaborative, dans le respect des contraintes d'un produit réel : architecture client/serveur, choix de stockage des données, définition d'une API de communication, gestion de la montée en charge et de la sécurité, intégration de SDK tiers.
 
L'application doit implémenter **au moins 2 des 3 services** suivants :
 
- **Music Track Vote** — file d'attente musicale en live avec système de vote
- **Music Control Delegation** — délégation du contrôle de la musique
- **Music Playlist Editor** — édition de playlist collaborative en temps réel
> ⚠️ Le SDK choisi ne doit pas faire le travail à votre place.
 
## 🎯 Objectifs
 
- Concevoir une architecture client/serveur robuste
- Définir une API de communication claire entre serveur et clients
- Anticiper les problématiques de montée en charge (ramp-up) et de sécurité
- Intégrer des SDK et services tiers (réseaux sociaux, etc.)
- Justifier chaque choix technique (langage, framework, format d'échange, protocole)
## 🏗️ Architecture logicielle
 
- Aucune contrainte de langage ou de framework pour le back-end : les technologies utilisées doivent être choisies et **justifiées**
- Interdiction de commiter des librairies non écrites par l'équipe
- Les dépendances du projet doivent être automatiquement téléchargeables après un clone du repo (Makefile ou mécanisme équivalent)
## 📱 Expérience mobile
 
- L'application mobile doit permettre d'effectuer **toutes** les actions nécessaires au bon fonctionnement du projet
- Développable indifféremment sur **Android** ou **iOS**, avec la technologie de votre choix
- L'application n'est qu'une "télécommande" vers le back-end : l'adresse du back-end doit être **configurable** (pour les tests)
## 👤 Utilisateurs
 
- Création de compte obligatoire à la première utilisation : email/mot de passe ou via réseau social (Facebook / Google)
- Possibilité de lier son compte à un réseau social après inscription
- Gestion du profil avec 4 niveaux de visibilité :
  - Informations publiques
  - Informations visibles par les amis uniquement
  - Informations privées
  - Préférences musicales
- Si inscription par email/mot de passe :
  - Validation de l'adresse email obligatoire
  - Réinitialisation de mot de passe proposée en cas d'oubli
## 🎶 Services
 
### 1. Music Track Vote
 
File d'attente musicale live avec système de vote, dans un lieu donné (soirée, événement...).
 
- Tout le monde peut proposer ou voter pour le prochain morceau
- Plus un morceau reçoit de votes, plus il remonte dans la liste
- **Visibilité** : événement public par défaut ; en privé, seuls les invités peuvent trouver l'événement et voter
- **Licence** :
  - Par défaut, tout le monde peut voter
  - Option : seuls les invités peuvent voter
  - Option : seules les personnes présentes dans un lieu donné à un créneau donné peuvent voter (ex. 16h-18h)
- ⚠️ Attention particulière à gérer aux **conflits de concurrence** (plusieurs votes simultanés sur des morceaux différents ou identiques)
### 2. Music Control Delegation
 
Délégation du contrôle de la musique.
 
- Gestion de licence spécifique à chaque appareil rattaché au compte utilisateur
- L'utilisateur peut déléguer le contrôle de la musique à différents amis
### 3. Music Playlist Editor
 
Édition de playlist collaborative en temps réel.
 
- Création de playlists / stations radio à plusieurs, en temps réel
- **Visibilité** : playlist publique par défaut ; en privé, seuls les invités y ont accès
- **Licence** :
  - Par défaut, tout le monde peut éditer la playlist
  - Option : seuls les invités peuvent l'éditer
- ⚠️ Attention particulière à gérer aux **conflits de concurrence** (plusieurs déplacements simultanés d'un même morceau ou de morceaux différents)
## 🖥️ Back-end
 
- Toutes les données des services sont stockées côté back-end, qui fait office de **source de vérité**
- Technologie et framework libres (PHP, Node.js, Golang, Rebase, etc.)
## 🔌 API
 
- Documentation de référence obligatoire (méthodes, entrées, sorties), auto-générable via Swagger par exemple
- Architecture privilégiée : **REST** (ou toute autre approche justifiée)
- Format d'échange privilégié : **JSON** (ou tout autre format justifié)
## 🔐 Sécurité
 
- Un utilisateur authentifié ne doit accéder qu'à ses propres données
- Anticiper les comportements malveillants (bruteforce de l'API, vol de session, etc.)
  - Mettre en place des mécanismes de protection
  - Identifier les autres risques et expliquer les protections envisageables
- Toute action sur l'application mobile doit générer un log côté back-end, incluant :
  - Plateforme (Android, iOS...)
  - Appareil (iPhone 6, iPad Air, Samsung Edge...)
  - Version de l'application
> 🔒 Toutes les credentials, clés d'API et variables d'environnement doivent être stockées dans un fichier `.env` local, exclu du dépôt Git. Toute credential publiée entraînera l'échec direct du projet.
 
## 📈 Montée en charge (Ramp-up)
 
- Évaluer et mesurer la charge supportable par l'API et le back-end (nombre d'utilisateurs simultanés sur les 3 services)
- Outils suggérés : AB (Apache Benchmark), Gatling, Siege, Tsung, JMeter
- Préciser les caractéristiques des serveurs utilisés (CPU, RAM, Cloud ou On-Premise...)
- Le nombre maximal d'utilisateurs doit être cohérent avec l'infrastructure choisie (dizaines pour un Raspberry Pi, milliers pour un serveur bas de gamme)
## 🔄 Agilité, qualité et intégration continue
 
- Travail en équipe organisé de manière agile
- Capacité à remettre en question ses propres choix
- Mise en place de tests unitaires spécifiques à chaque couche de l'application
## 🚀 Installation
 
```bash
make doctor     # vérifie que tous les outils sont installés
make            # backend : génère le code et démarre la stack Docker
make seed       # données de démo (mot de passe de tous les comptes : musicroom42)
make frontend   # crée/démarre l'émulateur Android et lance l'app
```

Les prérequis, les options et les problèmes fréquents sont détaillés dans **[INSTALLATION.md](INSTALLATION.md)**.
 
## 🛠️ Stack technique
 
| Composant       | Technologie |
|-----------------|-------------|
| Frontend        | Flutter |
| Back-end        | Go |
| Base de données | PostgreSQL (requêtes générées via sqlc) |
| Cache           | Redis |
| Service image   | Rust |
| Communication frontend/backend | gRPC (Protocol Buffers) |
| Authentification sociale | Facebook / Google |
 
### Génération de code
 
Le code sqlc (accès base de données) et le code gRPC/protobuf (communication frontend/backend) sont générés et régénérés via :
 
```bash
make all
```

Attention : `make re` régénère aussi, mais il passe par `make fclean`, qui supprime les volumes Docker et donc la base de données.
 
| Génération | Emplacement des fichiers |
|------------|---------------------------|
| sqlc       | `backend/db/` |
| gRPC / protobuf | `proto/music_room/v1` |
 
## 👥 Équipe
 
- _Nom Prénom_ — rôle
- _Nom Prénom_ — rôle
## 📄 Licence
 
_À définir_
 
