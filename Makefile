# ==============================================================================
# Variables & Configuration
# ==============================================================================
BACKEND_DIR         ?= backend
FRONTEND_DIR        ?= frontend/app
MACOS_DIR           := $(FRONTEND_DIR)/macos
IOS_DIR             := $(FRONTEND_DIR)/ios
MACOS_LOCAL_CONFIG  := $(MACOS_DIR)/Runner/Configs/Local.xcconfig
IOS_LOCAL_CONFIG    := $(IOS_DIR)/Flutter/Local.xcconfig


DRIFT_FOLDER        ?= $(FRONTEND_DIR)/lib/core/database
GEN_DIR             ?= $(FRONTEND_DIR)/lib/gen
DART_PACKAGE_NAME   ?= music_room
DRIFT_DATABASE_FILE ?= database.dart

BUILD_DIR           ?= $(BACKEND_DIR)/bin
APP_NAME            ?= app-backend
MAIN_FILE           ?= cmd/main.go

MIN_COMPOSE_VERSION := 2.24.0

API_TESTS_DIR       ?= tests
API_TESTS_VENV      ?= $(API_TESTS_DIR)/.venv

# Containerised Go toolchain
GO_IMAGE            ?= golang:1.25-alpine
GO_MOD_VOLUME       ?= music-room-gomod
GO_BUILD_CACHE      ?= music-room-gobuild
DOCKER_GO           = docker run --rm \
	-v "$(CURDIR):/work" \
	-v $(GO_MOD_VOLUME):/go/pkg/mod \
	-v $(GO_BUILD_CACHE):/root/.cache/go-build \
	-w /work/$(BACKEND_DIR) $(GO_IMAGE)

DOCKER_GO_NET       = docker run --rm \
	--network music-room_default \
	-v "$(CURDIR):/work" \
	-v $(GO_MOD_VOLUME):/go/pkg/mod \
	-v $(GO_BUILD_CACHE):/root/.cache/go-build \
	-e APP_DATABASE_URL=postgres://postgres:secret@postgres:5432/music_room?sslmode=disable \
	-e APP_OPENFGA_API_URL=http://openfga:8080 \
	-w /work/$(BACKEND_DIR) $(GO_IMAGE)

FGA_STORE_ID        ?= 01MRAVTHZ00000000000000000

# Android SDK auto-discovery
UNAME_S             := $(shell uname -s)
ifeq ($(UNAME_S),Darwin)
  DEFAULT_ANDROID_SDK := $(wildcard $(HOME)/Library/Android/sdk)
else
  DEFAULT_ANDROID_SDK := $(wildcard $(HOME)/Android/Sdk)
endif
ANDROID_SDK         ?= $(or $(ANDROID_HOME),$(ANDROID_SDK_ROOT),$(DEFAULT_ANDROID_SDK),$(HOME)/Library/Android/sdk,$(HOME)/Android/Sdk)

# Prepend Go, Pub, and Android SDK tools to PATH for all make recipes
GOPATH_BIN          := $(shell go env GOPATH 2>/dev/null)/bin
PUB_CACHE_BIN       := $(HOME)/.pub-cache/bin
ANDROID_SDK_BINS    := $(wildcard $(ANDROID_SDK)/cmdline-tools/*/bin) $(ANDROID_SDK)/platform-tools $(ANDROID_SDK)/emulator

export PATH := $(PATH):$(GOPATH_BIN):$(PUB_CACHE_BIN):$(subst $(eval ) ,:,$(ANDROID_SDK_BINS))

# Android emulator defaults
AVD_NAME            ?= Music_Room_Pixel
AVD_DEVICE          ?= pixel_4a
SECOND_EMULATOR     ?= Music_Room_Pixel_2
EMULATOR            ?= $(or $(shell $(ANDROID_SDK)/emulator/emulator -list-avds 2>/dev/null | grep -vx '$(SECOND_EMULATOR)' | head -n 1),$(shell emulator -list-avds 2>/dev/null | grep -vx '$(SECOND_EMULATOR)' | head -n 1),$(AVD_NAME))
ANDROID_ABI         ?= $(if $(filter aarch64 arm64,$(shell uname -m)),arm64-v8a,x86_64)
ANDROID_IMAGE       ?= system-images;android-36;google_apis;$(ANDROID_ABI)
ANDROID_BACKEND_HOST ?= 10.0.2.2

EMULATOR_SERIAL     = for s in $$(adb devices | awk '/^emulator-.*device$$/ {print $$1}'); do \
	[ "$$(adb -s $$s emu avd name 2>/dev/null | head -n 1 | tr -d '\r')" = "$(EMULATOR)" ] \
	&& echo $$s && break; done

# Code generation tool versions
PROTOC_GEN_GO_VERSION      ?= v1.36.11
PROTOC_GEN_GO_GRPC_VERSION ?= v1.5.1
GRPC_GATEWAY_VERSION       ?= v2.30.0
SQLC_VERSION               ?= v1.30.0
PROTOC_PLUGIN_VERSION      ?= 25.0.0

CODEGEN_TOOLS := protoc sqlc protoc-gen-go protoc-gen-go-grpc protoc-gen-grpc-gateway \
	protoc-gen-openapiv2 protoc-gen-dart

# Protobuf & plugins
PROTOC              ?= protoc
PROTO_INCLUDES      := -I proto -I third_party -I third_party/googleapis -I packages/dobermann/submodules/gooddogs/annotations -I packages/dobermann/submodules/gooddogs/proto
PROTO_FILES         := $(shell find proto -name "*.proto")
SERVICE_PROTOS      := $(shell find proto -name "*_service.proto")
DOBERMANN_PLUGIN    := packages/dobermann/plugin/generate_handlers.py
DOBERMANN_GEN_DIR   := $(BACKEND_DIR)/gen/dobermann_gen

SWAGGER_PATH        ?= $(FRONTEND_DIR)/lib/gen/api_spec.swagger.json
OPENAPI_OUT         ?= $(FRONTEND_DIR)/lib/gen/openapi_client
PUB_NAME            ?= openapi_client

OPENAPI_GENERATOR   ?= $(if $(shell command -v openapi-generator),openapi-generator,\
	docker run --rm -u $(shell id -u):$(shell id -g) -v "$(CURDIR):/work" -w /work \
	openapitools/openapi-generator-cli:v7.25.0)

# Verbosity & step execution control (default V=0 is quiet; use make V=1 for full output)
V                   ?= 0
ifeq ($(VERBOSE),1)
  V                 := 1
endif
export V
export GOAL         := $(firstword $(MAKECMDGOALS) all)
STEP                := ./scripts/step.sh

# ==============================================================================
# Phony Targets
# ==============================================================================
.PHONY: all build rebuild clean fclean re reset-local-db help check-deps \
	backend backend-node2 frontend frontend-clean frontend-second frontend-linux run-macos run-ios emulator-setup \
	setup-local-configs provision-macos provision-ios provision-all \
	generate regenerate proto-generate proto-clean proto-rebuild \
	dobermann-generate chihuahua-generate sqlc-generate sqlc-clean sqlc-rebuild \
	generate-openapi build-runner build-runner-clean rebuild-runner docker-generate \
	backend-build backend-test backend-test-coverage backend-test-integration backend-lint tidy \
	docker-backend-build docker-backend-test docker-backend-test-integration docker-backend-lint \
	openfga fga-validate fga-model \
	seed seed-reset seed-local seed-doc activity-logs \
	api-test api-test-up api-test-down api-test-deps \
	check-docker tools doctor

# ==============================================================================
# 1. Project Lifecycle & Help
# ==============================================================================

all: check-deps build ## @core Build entire project: generate code, start backend containers, and run frontend
	$(MAKE) frontend

build: check-docker ## @core Generate all code and start backend Docker containers
	@missing=""; for t in $(CODEGEN_TOOLS); do command -v $$t >/dev/null || missing="$$missing $$t"; done; \
	if [ -z "$$missing" ]; then \
		$(MAKE) generate || exit 1; \
	else \
		echo ""; \
		echo "WARNING: host code generation skipped, missing:$$missing"; \
		echo "  The Docker stack still builds, but frontend may fail. Install with 'make tools'."; \
		echo ""; \
	fi
	@$(STEP) "Starting backend Docker containers" docker compose up --build -d

clean: check-docker reset-local-db proto-clean sqlc-clean build-runner-clean ## @core Stop containers, remove build/test artifacts, caches and the app's local database
	@$(STEP) "Stopping backend Docker containers" docker compose down -t 2
	@$(STEP) "Removing build artifacts and caches" sh -c '\
		rm -rf $(BUILD_DIR) $(BACKEND_DIR)/coverage.out $(BACKEND_DIR)/coverage.html $(BACKEND_DIR)/main $(BACKEND_DIR)/seed && \
		rm -rf $(FRONTEND_DIR)/build $(FRONTEND_DIR)/.dart_tool $(FRONTEND_DIR)/.flutter-plugins* && \
		rm -rf $(API_TESTS_VENV) .pytest_cache tests/.pytest_cache && \
		find . -type d -name "__pycache__" -exec rm -rf {} + 2>/dev/null || true'

fclean: check-docker clean ## @core Full clean: remove containers, volumes, generated code, sqlite databases and ignored files
	@$(STEP) "Tearing down Docker containers & volumes" docker compose down -v --rmi local --remove-orphans -t 2
	@$(STEP) "Removing generated code & SQLite databases" sh -c '\
		rm -rf $(BACKEND_DIR)/gen $(FRONTEND_DIR)/lib/gen $(FRONTEND_DIR)/gen $(BACKEND_DIR)/db/sqlc && \
		rm -rf $(BACKEND_DIR)/internal/apidocs/api_spec.swagger.json && \
		find . -type f \( -name "*.sqlite" -o -name "*.sqlite-journal" -o -name "*.sqlite-wal" -o -name "*.sqlite-shm" -o -name "patches_db*" \) ! -path "*/.git/*" -delete 2>/dev/null && \
		git clean -fdX -e .env -e .env.* -e .env.example 2>/dev/null || true'

# The app's SQLite database (patches_db) lives outside the repo, so schema changes
# (no migrations yet) require wiping it on every device the app ran on.
reset-local-db: ## @core Wipe the app's local SQLite database (Android, iOS simulators, macOS, Linux)
	@$(STEP) "Resetting local app database (all platforms)" sh -c '\
		if command -v adb >/dev/null 2>&1; then \
			for s in $$(adb devices | awk "/\tdevice$$/ {print \$$1}"); do \
				adb -s $$s shell pm clear com.example.app >/dev/null 2>&1 || true; \
			done; \
		fi; \
		find "$$HOME"/Library/Containers/*/Data/Documents "$$HOME/Library/Application Support" \
			-maxdepth 3 -name "patches_db*" -delete 2>/dev/null || true; \
		find "$$HOME/Library/Developer/CoreSimulator/Devices" \
			-maxdepth 8 -path "*/Containers/Data/Application/*" -name "patches_db*" -delete 2>/dev/null || true; \
		find "$$HOME/Documents" "$$HOME/.local/share" \
			-maxdepth 3 -name "patches_db*" -delete 2>/dev/null || true'

rebuild: fclean build ## @core Erase all artifacts, containers, volumes, databases, then build anew

re: rebuild

help: ## Display this help message
	@echo "Usage: make [target]"
	@echo ""
	@echo "\033[1mCore Lifecycle Targets:\033[0m"
	@awk 'BEGIN {FS = ":.*?## @core "} /^[a-zA-Z_-]+:.*?## @core / {printf "  \033[36m%-24s\033[0m %s\n", $$1, $$2}' $(MAKEFILE_LIST)
	@echo ""
	@echo "\033[1mDevelopment & Run Targets:\033[0m"
	@awk 'BEGIN {FS = ":.*?## @dev "} /^[a-zA-Z_-]+:.*?## @dev / {printf "  \033[36m%-24s\033[0m %s\n", $$1, $$2}' $(MAKEFILE_LIST)
	@echo ""
	@echo "\033[1mCode Generation Targets:\033[0m"
	@awk 'BEGIN {FS = ":.*?## @gen "} /^[a-zA-Z_-]+:.*?## @gen / {printf "  \033[36m%-24s\033[0m %s\n", $$1, $$2}' $(MAKEFILE_LIST)
	@echo ""
	@echo "\033[1mTesting & Quality Targets:\033[0m"
	@awk 'BEGIN {FS = ":.*?## @test "} /^[a-zA-Z_-]+:.*?## @test / {printf "  \033[36m%-24s\033[0m %s\n", $$1, $$2}' $(MAKEFILE_LIST)
	@echo ""
	@echo "\033[1mDatabase & Demo Seed Targets:\033[0m"
	@awk 'BEGIN {FS = ":.*?## @db "} /^[a-zA-Z_-]+:.*?## @db / {printf "  \033[36m%-24s\033[0m %s\n", $$1, $$2}' $(MAKEFILE_LIST)
	@echo ""
	@echo "\033[1mSetup & Environment Targets:\033[0m"
	@awk 'BEGIN {FS = ":.*?## @env "} /^[a-zA-Z_-]+:.*?## @env / {printf "  \033[36m%-24s\033[0m %s\n", $$1, $$2}' $(MAKEFILE_LIST)

# ==============================================================================
# 2. Development Execution
# ==============================================================================

backend: check-docker ## @dev Start postgres/redis/openfga/rustfs containers and run Go backend on host
	docker compose up -d postgres redis openfga-init rustfs gateway
	cd $(BACKEND_DIR) && APP_OPENFGA_API_URL=http://localhost:8082 go run $(MAIN_FILE)

backend-node2: ## @dev Start a second stateless server node on HTTP :8091 and gRPC :50052
	cd $(BACKEND_DIR) && \
	APP_SERVER_ID=music-room-node-2 \
	APP_HTTP_ADDR=:8091 \
	APP_GRPC_ADDR=:50052 \
	APP_OPENFGA_API_URL=http://localhost:8082 \
	go run $(MAIN_FILE)

frontend: emulator-setup $(OPENAPI_OUT) ## @dev Run Flutter app on Android emulator (boots one if needed)
	@$(STEP) "Resolving Flutter packages" sh -c "cd $(FRONTEND_DIR) && flutter pub get"
	@cd $(FRONTEND_DIR) && { [ -f .env ] && grep -v '^BACKEND_HOST=' .env; \
		echo "BACKEND_HOST=$(ANDROID_BACKEND_HOST)"; } > .dart_tool/env.android
	@serial=$$($(EMULATOR_SERIAL)); \
	if [ -z "$$serial" ]; then \
		echo "Starting Android emulator $(EMULATOR)..."; \
		flutter emulators --launch "$(EMULATOR)" || exit 1; \
		until serial=$$($(EMULATOR_SERIAL)); [ -n "$$serial" ]; do sleep 2; done; \
		until [ "$$(adb -s $$serial shell getprop sys.boot_completed 2>/dev/null | tr -d '\r')" = "1" ]; do sleep 2; done; \
	fi; \
	echo ""; \
	echo "📱 Launching Flutter app on $$serial..."; \
	cd $(FRONTEND_DIR) && flutter run -d $$serial --dart-define-from-file=.dart_tool/env.android

frontend-clean: ## @dev Reset Android emulator app database & cache, then run Flutter
	@if command -v adb >/dev/null 2>&1; then \
		echo "Clearing app database & state on Android emulator..."; \
		adb shell pm clear com.example.app 2>/dev/null || true; \
	fi
	@$(MAKE) frontend

frontend-second: ## @dev Run Flutter app on a second Android emulator (to test two accounts)
	$(MAKE) frontend EMULATOR=$(SECOND_EMULATOR)

run-macos: $(OPENAPI_OUT) ## @dev Launch Flutter macOS desktop application
	cd $(FRONTEND_DIR) && flutter run -d macos

run-ios: $(OPENAPI_OUT) ## @dev Launch Flutter iOS application
	cd $(FRONTEND_DIR) && flutter run -d ios

frontend-linux: $(OPENAPI_OUT) ## @dev Run Flutter app as a Linux desktop window
	cd $(FRONTEND_DIR) && flutter pub get && flutter run -d linux \
		$$([ -f .env ] && echo --dart-define-from-file=.env)

emulator-setup:
	@if emulator -list-avds 2>/dev/null | grep -qx "$(EMULATOR)"; then \
		echo "Android emulator present: $(EMULATOR)"; \
	else \
		command -v sdkmanager >/dev/null && command -v avdmanager >/dev/null || { \
			echo ""; \
			echo "\033[1;31m❌ sdkmanager / avdmanager not found!\033[0m"; \
			echo "   Required to create emulator '$(EMULATOR)'"; \
			echo "   Install via: \033[1mAndroid Studio > Settings > Languages & Frameworks > Android SDK > SDK Tools\033[0m"; \
			echo "   Check: \033[36m'Android SDK Command-line Tools (latest)'\033[0m"; \
			echo ""; \
			echo "   💡 On macOS, you can also run desktop without Android: \033[36mmake run-macos\033[0m"; \
			echo ""; \
			exit 1; \
		}; \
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

# ==============================================================================
# 3. Apple Config & Provisioning
# ==============================================================================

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

# ==============================================================================
# 4. Code Generation
# ==============================================================================

generate: ## @gen Generate all code (Protoc, Dobermann, Chihuahua, SQLC, OpenAPI, Drift)
	@$(STEP) "Compiling Protobuf & gRPC stubs" $(MAKE) proto-generate
	@$(STEP) "Generating Dobermann transport adapters" $(MAKE) dobermann-generate
	@$(STEP) "Generating Chihuahua models & commands" $(MAKE) chihuahua-generate
	@$(STEP) "Generating SQLC database models & queries" $(MAKE) sqlc-generate
	@$(MAKE) generate-openapi
	@$(STEP) "Building Drift database schemas" $(MAKE) build-runner

regenerate: proto-clean sqlc-clean build-runner-clean ## @gen Wipe all generated code and regenerate everything fresh
	@$(MAKE) generate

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

chihuahua-generate:
	@mkdir -p $(FRONTEND_DIR)/lib/gen
	@echo "Generating Chihuahua domain models, commands, mappers, and registry..."
	@TMP_FILE=$$(mktemp /tmp/drift_commands.XXXXXX.json); \
	FGA_TMP_FILE=$$(mktemp /tmp/fga_rules.XXXXXX.json); \
	trap 'rm -f "$$TMP_FILE" "$$FGA_TMP_FILE"' EXIT; \
	packages/chihuahua/.venv/bin/python packages/chihuahua/plugin/obtain_sql_commands.py $(FRONTEND_DIR)/lib/core/database/sql -o "$$TMP_FILE"; \
	packages/chihuahua/.venv/bin/python packages/chihuahua/plugin/obtain_fga_permissions.py authz/model.fga -o "$$FGA_TMP_FILE"; \
	export DRIFT_COMMANDS_PATH="$$TMP_FILE"; \
	export FGA_RULES_PATH="$$FGA_TMP_FILE"; \
	export DRIFT_FOLDER="$(DRIFT_FOLDER)"; \
	export DRIFT_DATABASE_FILE="$(DRIFT_DATABASE_FILE)"; \
	export GEN_DIR="$(GEN_DIR)"; \
	export DART_PACKAGE_NAME="$(DART_PACKAGE_NAME)"; \
	export FGA_MODEL_FILE="authz/model.fga"; \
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

proto-clean:
	rm -rf $(BACKEND_DIR)/gen $(FRONTEND_DIR)/lib/gen $(FRONTEND_DIR)/gen

proto-rebuild: proto-clean proto-generate dobermann-generate chihuahua-generate

sqlc-generate:
	cd $(BACKEND_DIR) && sqlc generate

sqlc-clean:
	rm -rf $(BACKEND_DIR)/db/sqlc

sqlc-rebuild: sqlc-clean sqlc-generate

generate-openapi:
	@$(STEP) "Generating OpenAPI Dart client" sh -c '\
		$(OPENAPI_GENERATOR) generate \
			-i $(SWAGGER_PATH) \
			-g dart \
			-o $(OPENAPI_OUT) \
			--additional-properties=pubName=$(PUB_NAME) \
			--additional-properties=nullableFields=false,legacyDiscriminatorBehavior=false \
			--global-property=apiTests=false,modelTests=false,apiDocs=false,modelDocs=false && \
		touch $(OPENAPI_OUT)'

$(SWAGGER_PATH):
	$(MAKE) proto-generate

$(OPENAPI_OUT): $(SWAGGER_PATH)
	$(MAKE) generate-openapi

build-runner:
	cd $(FRONTEND_DIR) && dart run build_runner build

build-runner-clean:
	cd $(FRONTEND_DIR) && dart run build_runner clean

rebuild-runner: build-runner-clean build-runner

docker-generate:
	docker run --rm -v "$(CURDIR):/work" -v $(GO_MOD_VOLUME):/go/pkg/mod \
		-v $(GO_BUILD_CACHE):/root/.cache/go-build -w /work $(GO_IMAGE) sh -c '\
		go install github.com/sqlc-dev/sqlc/cmd/sqlc@$(SQLC_VERSION) && \
		cd backend && sqlc generate'

# ==============================================================================
# 5. Backend Testing & Quality
# ==============================================================================

backend-build:
	cd $(BACKEND_DIR) && mkdir -p bin && go build -o bin/$(APP_NAME) $(MAIN_FILE)

backend-test: ## @test Run Go backend unit tests with race detection
	cd $(BACKEND_DIR) && go test -v -race ./...

backend-test-coverage:
	cd $(BACKEND_DIR) && go test -v -race -coverprofile=coverage.out ./...
	cd $(BACKEND_DIR) && go tool cover -html=coverage.out -o coverage.html

backend-test-integration:
	cd $(BACKEND_DIR) && go test -v -tags integration ./...

backend-lint: ## @test Lint Go backend source code (requires golangci-lint)
	cd $(BACKEND_DIR) && golangci-lint run ./...

tidy:
	cd $(BACKEND_DIR) && go mod tidy

docker-backend-build:
	$(DOCKER_GO) go build -o bin/$(APP_NAME) $(MAIN_FILE)

docker-backend-test:
	$(DOCKER_GO) go test ./...

docker-backend-test-integration: check-docker openfga
	docker compose up -d postgres
	$(DOCKER_GO_NET) go test -tags integration ./...

docker-backend-lint:
	$(DOCKER_GO) sh -c 'test -z "$$(gofmt -l .)" || { echo "gofmt wants changes in:"; gofmt -l .; exit 1; }'
	$(DOCKER_GO) go vet ./...

# ==============================================================================
# 6. OpenFGA & Authorization
# ==============================================================================

openfga: check-docker
	docker compose up -d openfga-init

fga-validate:
	docker run --rm -v "$(CURDIR)/authz:/authz" openfga/cli:latest model validate --file /authz/model.fga

fga-model: openfga
	docker run --rm --network music-room_default -v "$(CURDIR)/authz:/authz" \
		openfga/cli:latest --api-url http://openfga:8080 \
		model write --store-id $(FGA_STORE_ID) --file /authz/model.fga

# ==============================================================================
# 7. Demo Data & Seeding
# ==============================================================================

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

seed: openfga ## @db Fill database, OpenFGA, and image volume with demo world data (in Docker)
	docker compose up -d --wait postgres
	$(DOCKER_GO_SEED) go run ./cmd/seed $(SEED_ARGS)

seed-reset: openfga ## @db DESTRUCTIVE: empty database, OpenFGA, and images, then re-seed
	docker compose up -d --wait postgres
	$(DOCKER_GO_SEED) go run ./cmd/seed -reset $(SEED_ARGS)

seed-local: ## @db Fill demo world data for backend running on host
	docker compose up -d --wait postgres
	docker compose up -d openfga-init
	cd $(BACKEND_DIR) && APP_OPENFGA_API_URL=http://localhost:8082 go run ./cmd/seed $(SEED_ARGS)

seed-doc:
	$(DOCKER_GO) go run ./cmd/seed -doc ../docs/init_script_doc.md

N ?= 20
activity-logs: ## @db Tail recent activity logs from Postgres (e.g. make activity-logs N=50)
	docker compose exec postgres psql -U postgres -d music_room -c \
		"SELECT created_at, action, user_id, resource_type, resource_id, result_code, metadata FROM activity_logs ORDER BY created_at DESC LIMIT $(N);"

# ==============================================================================
# 8. Python API Integration Tests
# ==============================================================================

api-test-up: check-docker
	docker compose up --build -d postgres redis backend

api-test-down: check-docker
	docker compose stop -t 2 postgres redis backend

api-test-deps:
	python3 -m venv $(API_TESTS_VENV)
	$(API_TESTS_VENV)/bin/pip install -q -r $(API_TESTS_DIR)/requirements.txt

api-test: api-test-up api-test-deps ## @test Start stack, install deps and run Python API test suite
	$(API_TESTS_VENV)/bin/pytest $(API_TESTS_DIR) -v

# ==============================================================================
# 9. Setup & Environment
# ==============================================================================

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

tools: ## @env Install code generation tools on host (protoc plugins, sqlc)
	go install google.golang.org/protobuf/cmd/protoc-gen-go@$(PROTOC_GEN_GO_VERSION)
	go install google.golang.org/grpc/cmd/protoc-gen-go-grpc@$(PROTOC_GEN_GO_GRPC_VERSION)
	go install github.com/grpc-ecosystem/grpc-gateway/v2/protoc-gen-grpc-gateway@$(GRPC_GATEWAY_VERSION)
	go install github.com/grpc-ecosystem/grpc-gateway/v2/protoc-gen-openapiv2@$(GRPC_GATEWAY_VERSION)
	go install github.com/sqlc-dev/sqlc/cmd/sqlc@$(SQLC_VERSION)
	dart pub global activate protoc_plugin $(PROTOC_PLUGIN_VERSION)
	@echo ""
	@echo "Done. If 'make doctor' still reports them missing, add to ~/.bashrc or ~/.zshrc:"
	@echo '  export PATH="$$PATH:$$(go env GOPATH)/bin:$$HOME/.pub-cache/bin"'

check-deps: ## @env Check all required development tools, SDKs and Docker environment
	@ok=1; \
	fmt_ok="\033[32m[✓]\033[0m"; \
	fmt_miss="\033[31m[✗]\033[0m"; \
	fmt_warn="\033[33m[!]\033[0m"; \
	echo ""; \
	echo "\033[1mChecking Required Dependencies:\033[0m"; \
	echo ""; \
	echo "\033[1mCore & Containers:\033[0m"; \
	if command -v docker >/dev/null 2>&1; then \
		version=$$(docker compose version --short 2>/dev/null || echo "0.0.0"); \
		if [ "$$(printf '%s\n' "$(MIN_COMPOSE_VERSION)" "$$version" | sort -V | head -n1)" = "$(MIN_COMPOSE_VERSION)" ]; then \
			printf "  $$fmt_ok  \033[36m%-24s\033[0m docker & compose ($$version)\n" "docker"; \
		else \
			printf "  $$fmt_miss  \033[1;31m%-24s\033[0m compose $$version < $(MIN_COMPOSE_VERSION) -> brew upgrade --cask docker\n" "docker"; ok=0; \
		fi; \
	else \
		printf "  $$fmt_miss  \033[1;31m%-24s\033[0m MISSING -> Install Docker: https://docs.docker.com/get-docker/\n" "docker"; ok=0; \
	fi; \
	if docker info >/dev/null 2>&1; then \
		printf "  $$fmt_ok  \033[36m%-24s\033[0m docker daemon is running and reachable\n" "docker daemon"; \
	else \
		printf "  $$fmt_miss  \033[1;31m%-24s\033[0m UNREACHABLE -> Start Docker Desktop / systemctl start docker\n" "docker daemon"; ok=0; \
	fi; \
	if command -v go >/dev/null 2>&1; then \
		gover=$$(go version 2>/dev/null | awk '{print $$3}'); \
		printf "  $$fmt_ok  \033[36m%-24s\033[0m Go toolchain ($$gover)\n" "go"; \
	else \
		printf "  $$fmt_miss  \033[1;31m%-24s\033[0m MISSING -> Install Go (v1.23+): https://go.dev/doc/install\n" "go"; ok=0; \
	fi; \
	echo ""; \
	echo "\033[1mCode Generation Tools:\033[0m"; \
	if command -v protoc >/dev/null 2>&1; then \
		pver=$$(protoc --version 2>/dev/null | awk '{print $$2}'); \
		printf "  $$fmt_ok  \033[36m%-24s\033[0m protoc compiler ($$pver)\n" "protoc"; \
	else \
		printf "  $$fmt_miss  \033[1;31m%-24s\033[0m MISSING -> brew install protobuf (macOS) / apt install protobuf-compiler (Linux)\n" "protoc"; ok=0; \
	fi; \
	check_cg() { \
		if command -v "$$1" >/dev/null 2>&1; then \
			printf "  $$fmt_ok  \033[36m%-24s\033[0m %s\n" "$$1" "$$2"; \
		else \
			printf "  $$fmt_miss  \033[1;31m%-24s\033[0m MISSING -> Run 'make tools' to install\n" "$$1"; ok=0; \
		fi; \
	}; \
	check_cg sqlc "SQL compiler for Go"; \
	check_cg protoc-gen-go "Protobuf Go struct generator"; \
	check_cg protoc-gen-go-grpc "gRPC Go service generator"; \
	check_cg protoc-gen-grpc-gateway "gRPC-Gateway reverse proxy generator"; \
	check_cg protoc-gen-openapiv2 "OpenAPI v2 spec generator"; \
	check_cg protoc-gen-dart "Protobuf Dart generator"; \
	echo ""; \
	echo "\033[1mFrontend & Mobile (Android SDK):\033[0m"; \
	if command -v flutter >/dev/null 2>&1; then \
		fver=$$(flutter --version 2>/dev/null | head -n 1 | awk '{print $$2}'); \
		printf "  $$fmt_ok  \033[36m%-24s\033[0m Flutter SDK ($$fver)\n" "flutter"; \
	else \
		printf "  $$fmt_miss  \033[1;31m%-24s\033[0m MISSING -> Install Flutter: https://docs.flutter.dev/get-started/install\n" "flutter"; ok=0; \
	fi; \
	check_sdk() { \
		if command -v "$$1" >/dev/null 2>&1; then \
			printf "  $$fmt_ok  \033[36m%-24s\033[0m %s\n" "$$1" "$$2"; \
		else \
			printf "  $$fmt_miss  \033[1;31m%-24s\033[0m MISSING -> Android Studio > SDK Manager > SDK Tools > %s\n" "$$1" "$$3"; ok=0; \
		fi; \
	}; \
	check_sdk adb "Android Debug Bridge" "Android SDK Platform-Tools"; \
	check_sdk emulator "Android Emulator" "Android Emulator"; \
	check_sdk sdkmanager "Android SDK Manager CLI" "Android SDK Command-line Tools (latest)"; \
	check_sdk avdmanager "Android AVD Manager CLI" "Android SDK Command-line Tools (latest)"; \
	if [ -e /dev/kvm ]; then \
		if [ -w /dev/kvm ]; then \
			printf "  $$fmt_ok  \033[36m%-24s\033[0m /dev/kvm writable (hardware acceleration)\n" "kvm"; \
		else \
			printf "  $$fmt_warn  \033[33m%-24s\033[0m /dev/kvm not writable: sudo usermod -aG kvm \$$USER\n" "kvm"; \
		fi; \
	fi; \
	echo ""; \
	if [ $$ok -eq 1 ]; then \
		echo "\033[32m✔ All required dependencies are satisfied.\033[0m"; \
		echo ""; \
	else \
		echo "\033[1;31m❌ Missing required dependencies!\033[0m"; \
		echo ""; \
		echo "\033[1mHow to install missing dependencies:\033[0m"; \
		echo "  1. \033[36mCode generation tools\033[0m (sqlc, protoc plugins):"; \
		echo "     Run: \033[32mmake tools\033[0m"; \
		echo "  2. \033[36mAndroid SDK tools\033[0m (adb, emulator, sdkmanager, avdmanager):"; \
		echo "     Open \033[1mAndroid Studio > Settings > Languages & Frameworks > Android SDK > SDK Tools\033[0m"; \
		echo "     Select and install:"; \
		echo "       - \033[33mAndroid SDK Command-line Tools (latest)\033[0m"; \
		echo "       - \033[33mAndroid SDK Platform-Tools\033[0m"; \
		echo "       - \033[33mAndroid Emulator\033[0m"; \
		echo "     (If already installed in a custom path, export \033[33mANDROID_HOME=/path/to/sdk\033[0m)"; \
		echo "  3. \033[36mmacOS Desktop Alternative\033[0m (runs without Android SDK):"; \
		echo "     Run: \033[32mmake run-macos\033[0m"; \
		echo ""; \
		exit 1; \
	fi

doctor: check-deps ## @env Check that every tool the development setup needs is reachable