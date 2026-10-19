# Installation

Prérequis : Docker et `make`. Tout le reste est construit dans Docker.

## PC de l'école (sans `/dev/kvm`)

```bash
make
make seed
```

App sur **http://localhost:6080** et **:6081** (version Linux de l'app : sans `/dev/kvm`, pas
d'émulateur Android possible).

## PC avec `/dev/kvm`

```bash
make
make seed
make android
```

App Android sur **http://localhost:6082**. Prévoir ~25 Go libres.

## Compte

`alex@musicroom.test` / `musicroom42` (les autres dans [docs/init_script_doc.md](docs/init_script_doc.md)).

`make clean` arrête tout, `make fclean` efface tout, `make help` liste les commandes.
