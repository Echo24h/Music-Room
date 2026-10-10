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

.PHONY: all help check-docker clean fclean re backend backend-node2 frontend frontend-second frontend-linux emulator-setup tools doctor \
        backend-build backend-test backend-test-coverage backend-lint tidy \
	proto-generate proto-clean proto-rebuild dobermann-generate \
	buf-dep buf-lint buf-format buf-generate buf-breaking buf-clean buf-rebuild \
	sqlc-generate sqlc-clean sqlc-rebuild \
        build-runner build-runner-clean rebuild-runner generate \
		setup-local-configs provision-macos provision-ios provision-all run-macos run-ios \
		api-test-up api-test-down api-test-deps api-test \
		seed seed-reset seed-local seed-doc \
		docker-backend-build docker-backend-test docker-backend-test-integration \
		docker-backend-lint docker-generate openfga fga-validate fga-model \
		activity-logs

## Tools the host-side generation (buf-rebuild, sqlc-rebuild) runs.
CODEGEN_TOOLS := buf sqlc protoc-gen-go protoc-gen-go-grpc protoc-gen-grpc-gateway \
	protoc-gen-openapiv2 protoc-gen-dart

## Default target: generate the code on the host, then build and start the
## Docker containers. The backend image generates its own code
## (backend/Dockerfile), so without the tools the stack still comes up; only
## the host copy (IDE, Flutter stubs, make backend) is skipped, loudly.
all: check-docker
	@missing=""; for t in $(CODEGEN_TOOLS); do command -v $$t >/dev/null || missing="$$missing $$t"; done; \
	if [ -z "$$missing" ]; then \
		$(MAKE) buf-rebuild sqlc-rebuild || exit 1; \
	else \
		echo ""; \
		echo "WARNING: host code generation skipped, missing:$$missing"; \
		echo "  The Docker stack still builds, but VS Code will show errors and the"; \
		echo "  Flutter app will not compile. Install them with 'make tools' (see 'make doctor')."; \
		echo ""; \
	fi
	docker compose up --build -d

## Help target to display available commands
help:
	@echo "Usage: make [target]"
	@echo ""
	@echo "Available targets:"
	@echo "  doctor                Check that every tool the install needs is reachable"
	@echo "  tools                 Install the code generation tools (buf, sqlc, protoc plugins)"
	@echo "  all                   Build and start Docker containers (default)"
	@echo "  backend               Start postgres/redis containers and run Go backend"
	@echo "  check-docker          Verify Docker Compose version (>= $(MIN_COMPOSE_VERSION))"
	@echo "  frontend              Run the Flutter app on an Android emulator (boots one if needed)"
	@echo "  frontend-second       Same on a second emulator, to test two accounts at once"
	@echo "  frontend-linux        Run the Flutter app as a Linux desktop window"
	@echo "  emulator-setup        Create an Android emulator (AVD) if none exists"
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

## Run the Flutter app on an Android emulator (AVD), creating and booting it
## first when needed. Inside the emulator localhost is the emulator itself;
## 10.0.2.2 is the host machine, where docker compose publishes the backend.
##
## EMULATOR picks the AVD: the machine's first one other than SECOND_EMULATOR
## (the list is alphabetical, so that one could come first and both targets
## would share it), or AVD_NAME when there is none. The system image must match
## the host CPU: an x86_64 image on an ARM host does not boot.
AVD_NAME      ?= Music_Room_Pixel
AVD_DEVICE    ?= pixel_4a
SECOND_EMULATOR ?= Music_Room_Pixel_2
EMULATOR      ?= $(or $(shell emulator -list-avds 2>/dev/null | grep -vx '$(SECOND_EMULATOR)' | head -n 1),$(AVD_NAME))
ANDROID_ABI   ?= $(if $(filter aarch64 arm64,$(shell uname -m)),arm64-v8a,x86_64)
ANDROID_IMAGE ?= system-images;android-36;google_apis;$(ANDROID_ABI)
ANDROID_BACKEND_HOST ?= 10.0.2.2

## adb serial (emulator-5554...) of the running instance of $(EMULATOR), if any.
EMULATOR_SERIAL = for s in $$(adb devices | awk '/^emulator-.*device$$/ {print $$1}'); do \
	[ "$$(adb -s $$s emu avd name 2>/dev/null | head -n 1 | tr -d '\r')" = "$(EMULATOR)" ] \
	&& echo $$s && break; done

ANDROID_SDK   ?= $(or $(ANDROID_HOME),$(ANDROID_SDK_ROOT),$(HOME)/Android/Sdk)

## Create the $(EMULATOR) AVD if it does not exist. Needs the Android SDK
## command-line tools (sdkmanager, avdmanager); the SDK itself is not installed
## here -- Android Studio's SDK Manager does that.
##
## sdkmanager only gets the packages that are missing: given one already
## installed it upgrades it, swapping the emulator and adb binaries out from
## under a running emulator, which then dies.
emulator-setup:
	@if emulator -list-avds 2>/dev/null | grep -qx "$(EMULATOR)"; then \
		echo "Android emulator present: $(EMULATOR)"; \
	else \
		command -v sdkmanager >/dev/null && command -v avdmanager >/dev/null || { \
			echo "sdkmanager/avdmanager not found: install the Android SDK command-line tools (Android Studio > SDK Manager)"; exit 1; }; \
		echo "Creating Android emulator $(EMULATOR) ($(ANDROID_IMAGE))..."; \
		yes | sdkmanager --licenses >/dev/null; \
		pkgs=""; \
		[ -x "$(ANDROID_SDK)/platform-tools/adb" ] || pkgs="$$pkgs platform-tools"; \
		[ -x "$(ANDROID_SDK)/emulator/emulator" ] || pkgs="$$pkgs emulator"; \
		[ -d "$(ANDROID_SDK)/$(subst ;,/,$(ANDROID_IMAGE))" ] || pkgs="$$pkgs $(ANDROID_IMAGE)"; \
		[ -z "$$pkgs" ] || sdkmanager $$pkgs || exit 1; \
		echo no | avdmanager create avd -n "$(EMULATOR)" -k "$(ANDROID_IMAGE)" -d $(AVD_DEVICE) || exit 1; \
		echo "hw.keyboard=yes" >> "$$HOME/.android/avd/$(EMULATOR).avd/config.ini"; \
	fi

frontend: emulator-setup $(OPENAPI_OUT)
	cd $(FRONTEND_DIR) && flutter pub get
	@# frontend/app/.env (DEV_SESSION_TOKEN, OAuth ids...) with BACKEND_HOST
	@# swapped for the emulator's view of the host.
	cd $(FRONTEND_DIR) && { [ -f .env ] && grep -v '^BACKEND_HOST=' .env; \
		echo "BACKEND_HOST=$(ANDROID_BACKEND_HOST)"; } > .dart_tool/env.android
	@serial=$$($(EMULATOR_SERIAL)); \
	if [ -z "$$serial" ]; then \
		echo "Starting Android emulator $(EMULATOR)..."; \
		flutter emulators --launch "$(EMULATOR)" || exit 1; \
		until serial=$$($(EMULATOR_SERIAL)); [ -n "$$serial" ]; do sleep 2; done; \
		until [ "$$(adb -s $$serial shell getprop sys.boot_completed 2>/dev/null | tr -d '\r')" = "1" ]; do sleep 2; done; \
	fi; \
	cd $(FRONTEND_DIR) && flutter run -d $$serial --dart-define-from-file=.dart_tool/env.android

## A second emulator next to the first, e.g. to test with two accounts at once.
## Run it in another terminal once `make frontend` has finished building.
frontend-second:
	$(MAKE) frontend EMULATOR=$(SECOND_EMULATOR)

## Run the Flutter app as a Linux desktop window (backend on localhost)
frontend-linux: $(OPENAPI_OUT)
	cd $(FRONTEND_DIR) && flutter pub get && flutter run -d linux \
		$$([ -f .env ] && echo --dart-define-from-file=.env)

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

# ==============================================================================
# Host toolchain -- what `make` (code generation) and the frontend need
# ==============================================================================

## Code generation tool versions, shared by `tools` and `docker-generate`.
BUF_VERSION                ?= v1.47.2
PROTOC_GEN_GO_VERSION      ?= v1.36.11
PROTOC_GEN_GO_GRPC_VERSION ?= v1.5.1
GRPC_GATEWAY_VERSION       ?= v2.30.0
SQLC_VERSION               ?= v1.30.0
PROTOC_PLUGIN_VERSION      ?= 25.0.0

## Install the code generation tools on the host (needs Go and Dart/Flutter).
## They land in $(go env GOPATH)/bin and ~/.pub-cache/bin, which must be on PATH.
tools:
	go install github.com/bufbuild/buf/cmd/buf@$(BUF_VERSION)
	go install google.golang.org/protobuf/cmd/protoc-gen-go@$(PROTOC_GEN_GO_VERSION)
	go install google.golang.org/grpc/cmd/protoc-gen-go-grpc@$(PROTOC_GEN_GO_GRPC_VERSION)
	go install github.com/grpc-ecosystem/grpc-gateway/v2/protoc-gen-grpc-gateway@$(GRPC_GATEWAY_VERSION)
	go install github.com/grpc-ecosystem/grpc-gateway/v2/protoc-gen-openapiv2@$(GRPC_GATEWAY_VERSION)
	go install github.com/sqlc-dev/sqlc/cmd/sqlc@$(SQLC_VERSION)
	dart pub global activate protoc_plugin $(PROTOC_PLUGIN_VERSION)
	@echo ""
	@echo "Done. If 'make doctor' still reports them missing, add to ~/.bashrc:"
	@echo '  export PATH="$$PATH:$$(go env GOPATH)/bin:$$HOME/.pub-cache/bin"'

## Check that every tool the install guide (INSTALLATION.md) needs is reachable.
doctor:
	@ok=1; \
	check() { if command -v "$$1" >/dev/null 2>&1; then printf '  ok       %s\n' "$$1"; \
		else printf '  MISSING  %-26s -> %s\n' "$$1" "$$2"; ok=0; fi; }; \
	echo "Backend:"; \
	check docker "https://docs.docker.com/engine/install/"; \
	if docker info >/dev/null 2>&1; then echo "  ok       docker daemon reachable"; \
		else echo "  FAIL     docker daemon not reachable (started? user in the docker group?)"; ok=0; fi; \
	check go "https://go.dev/doc/install (only needed for make tools)"; \
	for t in buf sqlc protoc-gen-go protoc-gen-go-grpc protoc-gen-grpc-gateway protoc-gen-openapiv2 protoc-gen-dart; do \
		check $$t "make tools"; done; \
	echo "Frontend:"; \
	check flutter "https://docs.flutter.dev/get-started/install/linux"; \
	check adb "Android Studio > SDK Manager > Android SDK Platform-Tools"; \
	check emulator "Android Studio > SDK Manager > Android Emulator"; \
	check sdkmanager "Android Studio > SDK Manager > Android SDK Command-line Tools"; \
	check avdmanager "Android Studio > SDK Manager > Android SDK Command-line Tools"; \
	if [ -w /dev/kvm ]; then echo "  ok       /dev/kvm (emulator acceleration)"; \
		else echo "  WARN     /dev/kvm not writable: the emulator will be very slow (sudo usermod -aG kvm \$$USER)"; fi; \
	[ $$ok = 1 ] && echo "All good." || { echo "Some tools are missing, see INSTALLATION.md."; exit 1; }

## Regenerate the Go protobuf stubs, the served OpenAPI spec and db/sqlc in a
## container
##
## The backend half of `make generate` only (buf.gen.backend.yaml, the same
## template the backend image runs): the Dart stubs and the OpenAPI client
## need protoc-gen-dart, dart and openapi-generator on the host. The spec is
## not optional here: internal/apidocs go:embeds it, so go build fails without.
docker-generate:
	docker run --rm -v "$(CURDIR):/work" -v $(GO_MOD_VOLUME):/go/pkg/mod \
		-v $(GO_BUILD_CACHE):/root/.cache/go-build -w /work $(GO_IMAGE) sh -c '\
		go install github.com/bufbuild/buf/cmd/buf@$(BUF_VERSION) && \
		go install google.golang.org/protobuf/cmd/protoc-gen-go@$(PROTOC_GEN_GO_VERSION) && \
		go install google.golang.org/grpc/cmd/protoc-gen-go-grpc@$(PROTOC_GEN_GO_GRPC_VERSION) && \
		go install github.com/grpc-ecosystem/grpc-gateway/v2/protoc-gen-grpc-gateway@$(GRPC_GATEWAY_VERSION) && \
		go install github.com/grpc-ecosystem/grpc-gateway/v2/protoc-gen-openapiv2@$(GRPC_GATEWAY_VERSION) && \
		go install github.com/sqlc-dev/sqlc/cmd/sqlc@$(SQLC_VERSION) && \
		export PATH=$$PATH:/go/bin && \
		buf generate --template buf.gen.backend.yaml && \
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
PROTO_INCLUDES    := -I proto -I third_party -I third_party/googleapis -I packages/dobermann/submodules/gooddogs/annotations -I packages/dobermann/submodules/gooddogs/proto
PROTO_FILES       := $(shell find proto -name "*.proto")
SERVICE_PROTOS    := $(shell find proto -name "*_service.proto")
DOBERMANN_PLUGIN  := packages/dobermann/plugin/generate_handlers.py
DOBERMANN_GEN_DIR := $(BACKEND_DIR)/gen/dobermann_gen

## Generate code from proto using protoc (Go backend, Dart stubs, and Dobermann adapters)
proto-generate:
	@mkdir -p $(BACKEND_DIR)/gen/go $(FRONTEND_DIR)/lib/gen $(BACKEND_DIR)/internal/apidocs
	$(PROTOC) $(PROTO_INCLUDES) \
		--go_out=$(BACKEND_DIR)/gen/go \
		--go-grpc_out=$(BACKEND_DIR)/gen/go \
		--grpc-gateway_out=$(BACKEND_DIR)/gen/go \
		--grpc-gateway_opt=generate_unbound_methods=true \
		--dart_out=grpc:$(FRONTEND_DIR)/lib/gen \
		--openapiv2_out=$(FRONTEND_DIR)/lib/gen \
		--openapiv2_opt=allow_merge=true,merge_file_name=api_spec,json_names_for_fields=false \
		--openapiv2_out=$(BACKEND_DIR)/internal/apidocs \
		--openapiv2_opt=allow_merge=true,merge_file_name=api_spec,json_names_for_fields=false \
		$(PROTO_FILES)
	@$(MAKE) dobermann-generate
	@$(MAKE) chihuahua-generate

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

## Generate Chihuahua domain models, commands, mappers, and registry
chihuahua-generate:
	@mkdir -p $(FRONTEND_DIR)/lib/gen
	@echo "Generating Chihuahua domain models, commands, mappers, and registry..."
	@TMP_FILE=$$(mktemp /tmp/drift_commands.XXXXXX.json); \
	FGA_TMP_FILE=$$(mktemp /tmp/fga_rules.XXXXXX.json); \
	trap 'rm -f "$$TMP_FILE" "$$FGA_TMP_FILE"' EXIT; \
	packages/chihuahua/.venv/bin/python packages/chihuahua/plugin/obtain_sql_commands.py $(FRONTEND_DIR)/lib/core/database/sql -o "$$TMP_FILE"; \
	packages/chihuahua/.venv/bin/python packages/chihuahua/plugin/obtain_fga_permissions.py authz/model.fga -o "$$FGA_TMP_FILE"; \
	DRIFT_COMMANDS_PATH="$$TMP_FILE" \
	FGA_RULES_PATH="$$FGA_TMP_FILE" \
	DRIFT_FOLDER="$(FRONTEND_DIR)/lib/core/database/sql" \
	FGA_MODEL_FILE="authz/model.fga" \
	$(PROTOC) $(PROTO_INCLUDES) \
		--plugin=protoc-gen-dart_model=packages/chihuahua/plugin/protoc-gen-dart_model.sh \
		--dart_model_out=$(FRONTEND_DIR)/lib/gen \
		--plugin=protoc-gen-dart_commands=packages/chihuahua/plugin/protoc-gen-dart_commands.sh \
		--dart_commands_out=$(FRONTEND_DIR)/lib/gen \
		--plugin=protoc-gen-dart_mappers=packages/chihuahua/plugin/protoc-gen-dart_mappers.sh \
		--dart_mappers_out=$(FRONTEND_DIR)/lib/gen \
		--plugin=protoc-gen-dart_registry=packages/chihuahua/plugin/protoc-gen-dart_registry.sh \
		--dart_registry_out=$(FRONTEND_DIR)/lib/gen \
		$(PROTO_FILES); \
	dart format $(FRONTEND_DIR)/lib/gen 2>/dev/null || true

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

SWAGGER_PATH      ?= $(FRONTEND_DIR)/lib/gen/api_spec.swagger.json
OPENAPI_OUT       ?= $(FRONTEND_DIR)/lib/gen/openapi_client
PUB_NAME          ?= openapi_client

## openapi-generator from the host if installed, otherwise its Docker image
## (run as the current user so the generated files are not root-owned).
OPENAPI_GENERATOR ?= $(if $(shell command -v openapi-generator),openapi-generator,\
	docker run --rm -u $(shell id -u):$(shell id -g) -v "$(CURDIR):/work" -w /work \
	openapitools/openapi-generator-cli:v7.25.0)

## Generate Dart client using openapi-generator
generate-openapi:
	$(OPENAPI_GENERATOR) generate \
		-i $(SWAGGER_PATH) \
		-g dart \
		-o $(OPENAPI_OUT) \
		--additional-properties=pubName=$(PUB_NAME) \
		--additional-properties=nullableFields=false,legacyDiscriminatorBehavior=false \
		--global-property=apiTests=false,modelTests=false,apiDocs=false,modelDocs=false

## The app imports the generated client, so frontend targets need it; `make`
## wipes lib/gen (buf-clean) and only regenerates the proto stubs.
$(SWAGGER_PATH):
	$(MAKE) buf-generate

$(OPENAPI_OUT): $(SWAGGER_PATH)
	$(MAKE) generate-openapi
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