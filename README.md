# Music Room

Base technique pour une app Music Room avec:

- Frontend Flutter
- Backend Go
- PostgreSQL
- Redis (cache)
- Service image en Rust
- gRPC pour la communication frontend/backend

## Structure

- `backend/`: API gRPC Go, migrations, sqlc, proto
- `frontend/flutter_app/`: client Flutter gRPC
- `image-service/`: microservice Rust pour traitement d'images (resize)
- `docker-compose.yaml`: orchestration locale PostgreSQL + Redis + backend + image service

## Prerequis

- Docker + Docker Compose
- Go 1.24+
- Buf CLI + plugins Go installes
- Flutter SDK 3.5+

## Lancer la stack infra + services

```bash
docker compose up --build
```

Services exposes:

- gRPC backend: `localhost:50051`
- Image service (HTTP): `localhost:8080`
- PostgreSQL: `localhost:5432`
- Redis: `localhost:6379`

## Generation protobuf

Depuis `backend/`:

```bash
buf generate
```

Cela genere:

- Go gRPC dans `backend/gen/go`
- Dart gRPC dans `frontend/flutter_app/lib/gen`

## Backend Go (hors Docker)

Depuis `backend/`:

```bash
go mod tidy
go run ./cmd
```

Variables d'environnement supportees:

- `APP_GRPC_ADDR` (defaut `:50051`)
- `APP_DATABASE_URL` (defaut `postgres://postgres:secret@localhost:5432/music_room?sslmode=disable`)
- `APP_REDIS_ADDR` (defaut `localhost:6379`)
- `APP_REDIS_DB` (defaut `0`)

## Flutter

Depuis `frontend/flutter_app/`:

```bash
flutter pub get
flutter run
```

L'ecran de base contient un bouton `Tester GetSong` qui appelle le backend gRPC.

## Image Service Rust

Depuis `image-service/`:

```bash
cargo run
```

Endpoints:

- `GET /health`
- `POST /resize` (JSON: `image_base64`, `width`, `height`)