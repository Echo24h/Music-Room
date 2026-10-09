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

MIN_COMPOSE_VERSION := 2.24.0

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

.PHONY: all help check-docker clean fclean re backend frontend \
        backend-build backend-test backend-test-coverage backend-lint tidy \
	proto-generate proto-clean proto-rebuild dobermann-generate \
	buf-dep buf-lint buf-format buf-generate buf-breaking buf-clean buf-rebuild \
	sqlc-generate sqlc-clean sqlc-rebuild \
        build-runner build-runner-clean rebuild-runner generate \
		setup-local-configs provision-macos provision-ios provision-all run-macos run-ios \
		api-test-up api-test-down api-test-deps api-test \
		docker-backend-build docker-backend-test docker-backend-test-integration \
		docker-backend-lint docker-generate openfga fga-validate fga-model

## Default target: Build and start Docker containers in detached mode
all: check-docker proto-rebuild sqlc-rebuild
	docker compose up --build -d

## Help target to display available commands
help:
	@echo "Usage: make [target]"
	@echo ""
	@echo "Available targets:"
	@echo "  all                   Build and start Docker containers (default)"
	@echo "  backend               Start postgres/redis containers and run Go backend"
	@echo "  check-docker          Verify Docker Compose version (>= $(MIN_COMPOSE_VERSION))"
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
	@echo "  clean                 Stop Docker containers and remove build/test artifacts"
	@echo "  fclean                Full Docker clean (containers, volumes, images, generated code)"
	@echo "  re                    Rebuild and restart the Docker environment"
	@echo "  buf-dep               Update Buf dependencies"
	@echo "  buf-lint              Run buf linter on proto files"
	@echo "  buf-format            Format proto files with buf"
	@echo "  buf-generate          Generate code from proto using buf"
	@echo "  buf-breaking          Check for breaking changes against main branch"
	@echo "  build-runner          Generate Flutter code using build_runner"
	@echo "  build-runner-clean    Clean the build_runner cache"
	@echo "  rebuild-runner        Clean cache and regenerate Flutter code in one step"
	@echo "  generate              Run all code generation pipelines (buf + build-runner)"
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

## Verify that Docker Compose meets the minimum version requirement
check-docker:
	@version=$$(docker compose version --short 2>/dev/null || echo "0.0.0"); \
	if [ "$$(printf '%s\n' "$(MIN_COMPOSE_VERSION)" "$$version" | sort -V | head -n1)" != "$(MIN_COMPOSE_VERSION)" ]; then \
		echo ""; \
		echo "❌ Docker Compose version $$version is too old!"; \
		echo "👉 This project requires Docker Compose >= $(MIN_COMPOSE_VERSION) (for optional env_file support)."; \
		echo "👉 Update Docker Desktop or run: brew upgrade --cask docker"; \
		echo ""; \
		exit 1; \
	fi

# ==============================================================================
# Application Execution & Backend Tooling
# ==============================================================================

## Start Postgres, Redis & OpenFGA containers then run the Go backend server
## OpenFGA is not optional here: the backend refuses to boot without a reachable
## store holding an authorization model.
backend: check-docker
	docker compose up -d postgres redis openfga-init rustfs gateway
	cd $(BACKEND_DIR) && APP_OPENFGA_API_URL=http://localhost:8082 go run $(MAIN_FILE)

## Start a second stateless server node (Node 2) on HTTP :8091 and gRPC :50052
backend-node2:
	cd $(BACKEND_DIR) && \
	APP_SERVER_ID=music-room-node-2 \
	APP_HTTP_ADDR=:8091 \
	APP_GRPC_ADDR=:50052 \
	APP_OPENFGA_API_URL=http://localhost:8082 \
	go run $(MAIN_FILE)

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

## Run Go backend integration tests against live Docker services
backend-test-integration:
	cd $(BACKEND_DIR) && go test -v -tags integration ./...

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
docker-backend-test-integration: check-docker openfga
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
		-v $(GO_BUILD_CACHE):/root/.cache/go-build -w /work $(GO_IMAGE) sh -c '\ 		go install github.com/bufbuild/buf/cmd/buf@v1.47.2 && \ 		go install google.golang.org/protobuf/cmd/protoc-gen-go@v1.36.11 && \ 		go install google.golang.org/grpc/cmd/protoc-gen-go-grpc@v1.5.1 && \ 		go install github.com/grpc-ecosystem/grpc-gateway/v2/protoc-gen-grpc-gateway@v2.30.0 && \ 		go install github.com/sqlc-dev/sqlc/cmd/sqlc@v1.30.0 && \ 		export PATH=$$PATH:/go/bin && \
		printf "version: v2\\nplugins:\\n  - local: protoc-gen-go\\n    out: backend/gen/go\\n  - local: protoc-gen-go-grpc\\n    out: backend/gen/go\\n  - local: protoc-gen-grpc-gateway\\n    out: backend/gen/go\\n    opt:\\n      - generate_unbound_methods=true\\n" > /tmp/buf.gen.go.yaml && \
		buf generate --template /tmp/buf.gen.go.yaml && \
		cd backend && sqlc generate'

# ==============================================================================
# OpenFGA
# ==============================================================================

## Start the OpenFGA server, its database, and the one-shot store/model import
openfga: check-docker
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

# ==============================================================================
# Python API integration tests (tests/) -- black-box, over the REST gateway
# ==============================================================================

## Start postgres/redis/backend for the Python API test suite
api-test-up: check-docker
	docker compose up --build -d postgres redis backend

## Stop the containers started for the Python API test suite
api-test-down: check-docker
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
clean: check-docker
	docker compose down
	rm -rf $(BUILD_DIR) $(BACKEND_DIR)/coverage.out $(BACKEND_DIR)/coverage.html

## Full cleanup: remove containers, volumes, local images, orphans, and generated code
fclean: check-docker clean buf-clean sqlc-clean
	docker compose down -v --rmi local --remove-orphans

## Clean everything and restart Docker containers
re: fclean all

# ==============================================================================
# Protobuf Tooling (protoc)
# ==============================================================================
# Protocol Buffers & Dobermann Code Generation
# ==============================================================================
PROTOC            ?= protoc
PROTO_INCLUDES    := -I proto -I third_party/googleapis -I packages/dobermann/submodules/gooddogs/annotations -I packages/dobermann/submodules/gooddogs/proto
PROTO_FILES       := $(shell find proto -name "*.proto")
SERVICE_PROTOS    := $(shell find proto -name "*_service.proto")
DOBERMANN_PLUGIN  := packages/dobermann/plugin/generate_handlers.py
DOBERMANN_GEN_DIR := $(BACKEND_DIR)/gen/dobermann_gen

## Generate code from proto using protoc (Go backend, Dart stubs, and Dobermann adapters)
proto-generate:
	@mkdir -p $(BACKEND_DIR)/gen/go $(FRONTEND_DIR)/lib/gen
	$(PROTOC) $(PROTO_INCLUDES) \
		--go_out=$(BACKEND_DIR)/gen/go \
		--go-grpc_out=$(BACKEND_DIR)/gen/go \
		--grpc-gateway_out=$(BACKEND_DIR)/gen/go \
		--grpc-gateway_opt=generate_unbound_methods=true \
		--dart_out=grpc:$(FRONTEND_DIR)/lib/gen \
		$(PROTO_FILES)
	@$(MAKE) dobermann-generate

## Generate Dobermann transport adapters for all services
dobermann-generate:
	@mkdir -p $(DOBERMANN_GEN_DIR)
	@echo "Generating Dobermann transport adapters..."
	DOBERMANN_GEN_PACKAGE=dobermann_gen \
	DOBERMANN_PB_IMPORT_PATH=example.com/music-app/gen/go/music_room/v1 \
	DOBERMANN_PB_ALIAS=pb \
	DOBERMANN_IMPORT_PATH=github.com/TomWeimer/Dobermann \
	DOBERMANN_OUTPUT_DIR=$(DOBERMANN_GEN_DIR) \
	$(PROTOC) $(PROTO_INCLUDES) \
		--plugin=protoc-gen-dobermann=$(DOBERMANN_PLUGIN) \
		--dobermann_out=. \
		$(SERVICE_PROTOS)
	@gofmt -w $(DOBERMANN_GEN_DIR)/*.go

## Clean generated code and artifacts from proto-generate and dobermann
proto-clean:
	rm -rf $(BACKEND_DIR)/gen $(FRONTEND_DIR)/lib/gen

## Clean and regenerate code from proto in one step
proto-rebuild: proto-clean proto-generate

## Compatibility aliases
buf-generate: proto-generate
buf-clean: proto-clean
buf-rebuild: proto-rebuild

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
# Frontend Code Generation
# ==============================================================================

## Generate code using build_runner in the frontend app directory
build-runner:
	cd $(FRONTEND_DIR) && dart run build_runner build --delete-conflicting-outputs

## Clean the build_runner cache
build-runner-clean:
	cd $(FRONTEND_DIR) && dart run build_runner clean

## Clean cache and regenerate Flutter code in one step
rebuild-runner: build-runner-clean build-runner

## Run all code generation pipelines sequentially
generate: proto-generate build-runner

# ----------------------------------------------------------------------
# Apple config
# ----------------------------------------------------------------------

## Fetch macOS provisioning profile using Local.xcconfig and -allowProvisioningUpdates
# 2. Provisioning targets
provision-macos:
	@echo "Fetching macOS provisioning profile via CLI..."
	cd $(MACOS_DIR) && xcodebuild \
		-project Runner.xcodeproj \
		-scheme Runner \
		-configuration Debug \
		-allowProvisioningUpdates \
		clean build-for-testing CODE_SIGNING_ALLOWED=YES

provision-ios:
	@echo "Fetching iOS provisioning profile via CLI..."
	cd $(IOS_DIR) && xcodebuild \
		-project Runner.xcodeproj \
		-scheme Runner \
		-destination 'generic/platform=iOS' \
		-configuration Debug \
		-allowProvisioningUpdates \
		clean build-for-testing CODE_SIGNING_ALLOWED=YES

provision-all: provision-macos provision-ios

# 3. Execution targets
run-macos:
	cd $(FRONTEND_DIR) && flutter run -d macos

run-ios:
	cd $(FRONTEND_DIR) && flutter run -d ios
		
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