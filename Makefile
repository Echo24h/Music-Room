# ==============================================================================
# Variables
# ==============================================================================
BACKEND_DIR  ?= backend
FRONTEND_DIR ?= frontend/app
MACOS_DIR    := $(FRONTEND_DIR)/macos
IOS_DIR      := $(FRONTEND_DIR)/ios
MACOS_LOCAL_CONFIG := $(MACOS_DIR)/Runner/Configs/Local.xcconfig
IOS_LOCAL_CONFIG   := $(IOS_DIR)/Flutter/Local.xcconfig

BUILD_DIR    ?= $(BACKEND_DIR)/bin
APP_NAME     ?= app-backend
MAIN_FILE    ?= cmd/main.go

SWAGGER_PATH ?= $(FRONTEND_DIR)/lib/gen/api_spec.swagger.json
OPENAPI_OUT  ?= $(FRONTEND_DIR)/lib/gen/openapi_client
PUB_NAME     ?= openapi_client

API_TESTS_DIR  ?= tests
API_TESTS_VENV ?= $(API_TESTS_DIR)/.venv

# Containerised Go toolchain. No Go is assumed on the host.
#
# The repository ROOT is mounted, not backend/: internal/authz's tests read
# authz/model.fga, which lives above it. Two named volumes keep the module
# cache and the build cache between runs -- without them every invocation
# re-downloads the dependency tree.
GO_IMAGE      ?= golang:1.25-alpine
GO_MOD_VOLUME ?= music-room-gomod
GO_BUILD_CACHE ?= music-room-gobuild
DOCKER_GO = docker run --rm \
	-v "$(CURDIR):/work" \
	-v $(GO_MOD_VOLUME):/go/pkg/mod \
	-v $(GO_BUILD_CACHE):/root/.cache/go-build \
	-w /work/$(BACKEND_DIR) $(GO_IMAGE)

# The same, joined to the compose network so a test can reach the services by
# their container names.
DOCKER_GO_NET = docker run --rm \
	--network music-room_default \
	-v "$(CURDIR):/work" \
	-v $(GO_MOD_VOLUME):/go/pkg/mod \
	-v $(GO_BUILD_CACHE):/root/.cache/go-build \
	-e APP_DATABASE_URL=postgres://postgres:secret@postgres:5432/music_room?sslmode=disable \
	-e APP_OPENFGA_API_URL=http://openfga:8080 \
	-w /work/$(BACKEND_DIR) $(GO_IMAGE)

FGA_STORE_ID ?= 01MRAVTHZ00000000000000000

# ==============================================================================
# Targets
# ==============================================================================

.PHONY: all help clean fclean re backend frontend \
        backend-build backend-test backend-test-coverage backend-lint tidy \
	buf-dep buf-lint buf-format buf-generate buf-breaking buf-clean buf-rebuild \
	sqlc-generate sqlc-clean sqlc-rebuild \
        generate-openapi build-runner build-runner-clean rebuild-runner generate \
		setup-local-configs provision-macos provision-ios provision-all run-macos run-ios \
		api-test-up api-test-down api-test-deps api-test \
		seed seed-reset seed-local seed-doc \
		docker-backend-build docker-backend-test docker-backend-test-integration \
		docker-backend-lint docker-generate openfga fga-validate fga-model \
		activity-logs

## Default target: Build and start Docker containers in detached mode
all: buf-rebuild sqlc-rebuild
	docker compose up --build -d

## Help target to display available commands
help:
	@echo "Usage: make [target]"
	@echo ""
	@echo "Available targets:"
	@echo "  all                   Build and start Docker containers (default)"
	@echo "  backend               Start postgres/redis containers and run Go backend"
	@echo "  frontend              Run Flutter application"
	@echo "  backend-build         Build the Go backend server binary"
	@echo "  backend-test          Run Go backend unit tests with race detector"
	@echo "  backend-test-coverage Run Go backend unit tests with HTML coverage report"
	@echo "  backend-lint          Run golangci-lint on Go backend code"
	@echo "  tidy                  Run 'go mod tidy' inside the backend directory"
	@echo "  sqlc-generate         Regenerate db/sqlc (containerised sqlc)"
	@echo "  docker-backend-build  Build the backend with a containerised Go toolchain"
	@echo "  docker-backend-test   Run backend unit tests in a container"
	@echo "  docker-backend-test-integration  ... plus tests needing live Postgres/OpenFGA"
	@echo "  docker-backend-lint   gofmt + go vet in a container"
	@echo "  openfga               Start the OpenFGA server and its database"
	@echo "  fga-validate          Validate authz/model.fga locally (requires the fga CLI)"
	@echo "  fga-model             Push authz/model.fga into the running OpenFGA store"
	@echo "  seed                  Fill the stack with the demo world (docs/init_script_doc.md)"
	@echo "  seed-reset            DESTRUCTIVE: wipe the database, OpenFGA and images, then seed"
	@echo "  seed-local            Seed for a backend run on the host (make backend)"
	@echo "  seed-doc              Rewrite docs/init_script_doc.md from the seeder"
	@echo "  activity-logs         Tail the most recent activity_logs rows (N=50 for more)"
	@echo "  clean                 Stop Docker containers and remove build/test artifacts"
	@echo "  fclean                Full Docker clean (containers, volumes, images, generated code)"
	@echo "  re                    Rebuild and restart the Docker environment"
	@echo "  buf-dep               Update Buf dependencies"
	@echo "  buf-lint              Run buf linter on proto files"
	@echo "  buf-format            Format proto files with buf"
	@echo "  buf-generate          Generate code from proto using buf"
	@echo "  buf-breaking          Check for breaking changes against main branch"
	@echo "  generate-openapi      Generate Dart client from Swagger/OpenAPI spec"
	@echo "  build-runner          Generate Flutter code using build_runner"
	@echo "  build-runner-clean     Clean the build_runner cache"
	@echo "  rebuild-runner        Clean cache and regenerate Flutter code in one step"
	@echo "  generate              Run all code generation pipelines (buf + openapi + build-runner)"
	@echo "  setup-local-configs   Generate untracked Local.xcconfig templates for iOS & macOS"
	@echo "  provision-macos       Register bundle ID and fetch macOS provisioning profile via Xcode"
	@echo "  provision-ios         Register bundle ID and fetch iOS provisioning profile via Xcode"
	@echo "  provision-all         Run provisioning for both macOS and iOS"
	@echo "  run-macos             Launch Flutter macOS desktop application"
	@echo "  run-ios               Launch Flutter iOS application"
	@echo "  api-test              Start the stack, install deps and run the Python API test suite"
	@echo "  api-test-up           Start postgres/redis/backend for the API test suite"
	@echo "  api-test-down         Stop postgres/redis/backend started for the API test suite"
	@echo "  api-test-deps         Create/refresh the tests/.venv virtualenv"

# ==============================================================================
# Application Execution & Backend Tooling
# ==============================================================================

## Start Postgres, Redis & OpenFGA containers then run the Go backend server
## OpenFGA is not optional here: the backend refuses to boot without a reachable
## store holding an authorization model.
backend:
	docker compose up -d postgres redis openfga-init
	cd $(BACKEND_DIR) && APP_OPENFGA_API_URL=http://localhost:8082 go run $(MAIN_FILE)

## Run the Flutter frontend app
frontend:
	cd $(FRONTEND_DIR) && flutter run

## Build the Go backend binary
backend-build:
	cd $(BACKEND_DIR) && mkdir -p bin && go build -o bin/$(APP_NAME) $(MAIN_FILE)

## Run Go backend unit tests with race detection
backend-test:
	cd $(BACKEND_DIR) && go test -v -race ./...

## Run Go backend unit tests with HTML coverage report
backend-test-coverage:
	cd $(BACKEND_DIR) && go test -v -race -coverprofile=coverage.out ./...
	cd $(BACKEND_DIR) && go tool cover -html=coverage.out -o coverage.html

## Lint Go backend source code (requires golangci-lint)
backend-lint:
	cd $(BACKEND_DIR) && golangci-lint run ./...

## Download dependencies and prune backend go.mod
tidy:
	cd $(BACKEND_DIR) && go mod tidy

# ==============================================================================
# Containerised Go toolchain -- everything below needs Docker, not Go
# ==============================================================================

## Build the backend binary in a container
docker-backend-build:
	$(DOCKER_GO) go build -o bin/$(APP_NAME) $(MAIN_FILE)

## Run the unit tests in a container
##
## No -race: the detector needs cgo and a C compiler, which the alpine image
## does not carry. `make backend-test` runs it with the race detector when a
## host toolchain is available.
docker-backend-test:
	$(DOCKER_GO) go test ./...

## Run the tests that need live Postgres and OpenFGA (build tag: integration)
docker-backend-test-integration: openfga
	docker compose up -d postgres
	$(DOCKER_GO_NET) go test -tags integration ./...

## gofmt + go vet in a container (golangci-lint is not installed there)
docker-backend-lint:
	$(DOCKER_GO) sh -c 'test -z "$$(gofmt -l .)" || { echo "gofmt wants changes in:"; gofmt -l .; exit 1; }'
	$(DOCKER_GO) go vet ./...

## Regenerate the Go protobuf stubs and db/sqlc in a container
##
## The Go half of `make generate` only: the Dart stubs and the OpenAPI client
## need protoc-gen-dart, dart and openapi-generator on the host.
docker-generate:
	docker run --rm -v "$(CURDIR):/work" -v $(GO_MOD_VOLUME):/go/pkg/mod \
		-v $(GO_BUILD_CACHE):/root/.cache/go-build -w /work $(GO_IMAGE) sh -c '\
		go install github.com/bufbuild/buf/cmd/buf@v1.47.2 && \
		go install google.golang.org/protobuf/cmd/protoc-gen-go@v1.36.11 && \
		go install google.golang.org/grpc/cmd/protoc-gen-go-grpc@v1.5.1 && \
		go install github.com/grpc-ecosystem/grpc-gateway/v2/protoc-gen-grpc-gateway@v2.30.0 && \
		go install github.com/sqlc-dev/sqlc/cmd/sqlc@v1.30.0 && \
		export PATH=$$PATH:/go/bin && \
		printf "version: v2\\nplugins:\\n  - local: protoc-gen-go\\n    out: backend/gen/go\\n  - local: protoc-gen-go-grpc\\n    out: backend/gen/go\\n  - local: protoc-gen-grpc-gateway\\n    out: backend/gen/go\\n    opt:\\n      - generate_unbound_methods=true\\n" > /tmp/buf.gen.go.yaml && \
		buf generate --template /tmp/buf.gen.go.yaml && \
		cd backend && sqlc generate'

# ==============================================================================
# OpenFGA
# ==============================================================================

## Start the OpenFGA server, its database, and the one-shot store/model import
openfga:
	docker compose up -d openfga-init

## Validate authz/model.fga locally.
##
## NECESSARY, NOT SUFFICIENT: it does not catch the server's 512-byte cap on a
## condition expression. `make fga-model` is the real check.
fga-validate:
	docker run --rm -v "$(CURDIR)/authz:/authz" openfga/cli:latest model validate --file /authz/model.fga

## Push authz/model.fga into the running store
fga-model: openfga
	docker run --rm --network music-room_default -v "$(CURDIR)/authz:/authz" \
		openfga/cli:latest --api-url http://openfga:8080 \
		model write --store-id $(FGA_STORE_ID) --file /authz/model.fga

## Tail the most recent activity_logs rows (V.6, docs/authz-enforcement.md
## §Activity logging). N overrides the row count: make activity-logs N=50
##
## resource_type/resource_id are the object a Requirement resolved (never
## the raw request body -- see the doc for why). platform_snapshot/
## app_version_snapshot, not selected here, stay NULL: they are derived
## from device_id, which the interceptor never resolves; metadata carries
## the raw x-platform/x-device-model/x-app-version headers instead.
N ?= 20
activity-logs:
	docker compose exec postgres psql -U postgres -d music_room -c \
		"SELECT created_at, action, user_id, resource_type, resource_id, result_code, metadata FROM activity_logs ORDER BY created_at DESC LIMIT $(N);"

# ==============================================================================
# Demo data (backend/cmd/seed) -- docs/init_script_doc.md lists what it creates
# ==============================================================================

# DOCKER_GO_NET plus the image volume the backend serves /media from, so the
# seeded avatars and covers land where the backend container reads them.
DOCKER_GO_SEED = docker run --rm \
	--network music-room_default \
	-v "$(CURDIR):/work" \
	-v $(GO_MOD_VOLUME):/go/pkg/mod \
	-v $(GO_BUILD_CACHE):/root/.cache/go-build \
	-v music-room_image_data:/data/images \
	-e APP_DATABASE_URL=postgres://postgres:secret@postgres:5432/music_room?sslmode=disable \
	-e APP_OPENFGA_API_URL=http://openfga:8080 \
	-e APP_IMAGE_STORAGE_DIR=/data/images \
	-w /work/$(BACKEND_DIR) $(GO_IMAGE)

## Fill the database, OpenFGA and the image volume with the demo world.
## Refuses if it is already there. SEED_ARGS=-offline skips Deezer.
seed: openfga
	docker compose up -d --wait postgres
	$(DOCKER_GO_SEED) go run ./cmd/seed $(SEED_ARGS)

## DESTRUCTIVE: empty every table, every OpenFGA tuple and the image folders,
## then seed again. Accounts made by hand go too.
seed-reset: openfga
	docker compose up -d --wait postgres
	$(DOCKER_GO_SEED) go run ./cmd/seed -reset $(SEED_ARGS)

## The same as `seed`, for a backend run on the host with `make backend`
## (localhost URLs, images in backend/data/images). Add SEED_ARGS=-reset to wipe.
seed-local:
	docker compose up -d --wait postgres
	docker compose up -d openfga-init
	cd $(BACKEND_DIR) && APP_OPENFGA_API_URL=http://localhost:8082 go run ./cmd/seed $(SEED_ARGS)

## Rewrite docs/init_script_doc.md from the seeder (no database needed)
seed-doc:
	$(DOCKER_GO) go run ./cmd/seed -doc ../docs/init_script_doc.md

# ==============================================================================
# Python API integration tests (tests/) -- black-box, over the REST gateway
# ==============================================================================

## Start postgres/redis/backend for the Python API test suite
api-test-up:
	docker compose up --build -d postgres redis backend

## Stop the containers started for the Python API test suite
api-test-down:
	docker compose stop postgres redis backend

## Create/refresh the virtualenv used by the API test suite
api-test-deps:
	python3 -m venv $(API_TESTS_VENV)
	$(API_TESTS_VENV)/bin/pip install -q -r $(API_TESTS_DIR)/requirements.txt

## Start the stack, install deps and run the Python API test suite
api-test: api-test-up api-test-deps
	$(API_TESTS_VENV)/bin/pytest $(API_TESTS_DIR) -v

# ==============================================================================
# Docker Management & Cleanup
# ==============================================================================

## Stop and remove containers and build artifacts
clean:
	docker compose down
	rm -rf $(BUILD_DIR) $(BACKEND_DIR)/coverage.out $(BACKEND_DIR)/coverage.html

## Full cleanup: remove containers, volumes, local images, orphans, and generated code
fclean: clean buf-clean sqlc-clean
	docker compose down -v --rmi local --remove-orphans
	rm -rf $(OPENAPI_OUT)

## Clean everything and restart Docker containers
re: fclean all

# ==============================================================================
# Protobuf / Buf Tooling
# ==============================================================================

## Update Buf dependencies
buf-dep:
	buf dep update

## Lint protocol buffer files
buf-lint:
	buf lint

## Format protocol buffer files
buf-format:
	buf format -w

## Generate code from proto using buf (Go backend, Dart stubs, OpenAPI spec)
buf-generate:
	buf generate

## Check for breaking changes against git main branch
buf-breaking:
	buf breaking --against '.git#branch=main'

## Clean generated code and artifacts from buf-generate
buf-clean:
	rm -rf $(BACKEND_DIR)/gen $(FRONTEND_DIR)/lib/gen

## Clean and regenerate code from proto in one step
buf-rebuild: buf-clean buf-generate

# ==============================================================================
# SQLC Code Generation
# ==============================================================================

## Generate Go code from SQL queries using sqlc
sqlc-generate:
	cd $(BACKEND_DIR) && sqlc generate

## Clean generated Go code from SQL queries
sqlc-clean:
	rm -rf $(BACKEND_DIR)/db/sqlc

### Clean and regenerate Go code from SQL queries in one step
sqlc-rebuild: sqlc-clean sqlc-generate

# ==============================================================================
# Frontend & OpenAPI Code Generation
# ==============================================================================

## Generate Dart client using openapi-generator
generate-openapi:
	openapi-generator generate \
		-i $(SWAGGER_PATH) \
		-g dart \
		-o $(OPENAPI_OUT) \
		--additional-properties=pubName=$(PUB_NAME) \
		--additional-properties=nullableFields=false,legacyDiscriminatorBehavior=false

## Generate code using build_runner in the frontend app directory
build-runner:
	cd $(FRONTEND_DIR) && dart run build_runner build --delete-conflicting-outputs

## Clean the build_runner cache
build-runner-clean:
	cd $(FRONTEND_DIR) && dart run build_runner clean

## Clean cache and regenerate Flutter code in one step
rebuild-runner: build-runner-clean build-runner

## Run all code generation pipelines sequentially
generate: buf-generate generate-openapi build-runner

# ----------------------------------------------------------------------
# Apple config
# ----------------------------------------------------------------------

# ----------------------------------------------------------------------
# 1. Config Setup (Run once when setting up the repository)
# ----------------------------------------------------------------------
setup-local-configs:
	@if [ ! -f $(MACOS_LOCAL_CONFIG) ]; then \
		echo "Creating $(MACOS_LOCAL_CONFIG)..."; \
		if [ -f $(MACOS_DIR)/Runner/Configs/Local.xcconfig.template ]; then \
			cp $(MACOS_DIR)/Runner/Configs/Local.xcconfig.template $(MACOS_LOCAL_CONFIG); \
		else \
			printf "DEVELOPMENT_TEAM = \nPRODUCT_BUNDLE_IDENTIFIER = com.echoroom.musicroom.local\nCODE_SIGN_STYLE = Automatic\n" > $(MACOS_LOCAL_CONFIG); \
		fi; \
	else \
		echo "$(MACOS_LOCAL_CONFIG) already exists."; \
	fi
	@if [ ! -f $(IOS_LOCAL_CONFIG) ]; then \
		echo "Creating $(IOS_LOCAL_CONFIG)..."; \
		if [ -f $(IOS_DIR)/Flutter/Local.xcconfig.template ]; then \
			cp $(IOS_DIR)/Flutter/Local.xcconfig.template $(IOS_LOCAL_CONFIG); \
		else \
			printf "DEVELOPMENT_TEAM = \nPRODUCT_BUNDLE_IDENTIFIER = com.echoroom.musicroom.local\nCODE_SIGN_STYLE = Automatic\n" > $(IOS_LOCAL_CONFIG); \
		fi; \
	else \
		echo "$(IOS_LOCAL_CONFIG) already exists."; \
	fi
	@echo "⚠️  Please open and update your DEVELOPMENT_TEAM and PRODUCT_BUNDLE_IDENTIFIER in:"
	@echo "   - $(MACOS_LOCAL_CONFIG)"
	@echo "   - $(IOS_LOCAL_CONFIG)"

