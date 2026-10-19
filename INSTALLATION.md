# Installation

Prérequis : Docker et `make`. Tout le reste est construit dans Docker.

## PC de l'école (sans `/dev/kvm`)

> **7 Go libres minimum** pour Docker · ~10 min la première fois

```bash
make
make seed
```

App Linux sur **http://localhost:6080** et **:6081** (sans `/dev/kvm`, pas d'émulateur Android).

## PC avec `/dev/kvm`

> **25 Go libres minimum** pour Docker · ~20 min la première fois

```bash
make
make seed
make android
```

App Linux sur **:6080** et **:6081**, app Android sur **http://localhost:6082**.

## Compte

`alex@musicroom.test` / `musicroom42` (les autres dans [docs/init_script_doc.md](docs/init_script_doc.md)).

`make clean` arrête tout, `make fclean` efface tout, `make help` liste les commandes.
