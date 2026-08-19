# ==============================================================================
# Variables
# ==============================================================================
BACKEND_DIR  ?= backend
FRONTEND_DIR ?= frontend/app
BUILD_DIR    ?= $(BACKEND_DIR)/bin
APP_NAME     ?= app-backend
MAIN_FILE    ?= cmd/main.go

SWAGGER_PATH ?= $(FRONTEND_DIR)/lib/gen/api_spec.swagger.json
OPENAPI_OUT  ?= $(FRONTEND_DIR)/lib/gen/openapi_client
PUB_NAME     ?= openapi_client

# ==============================================================================
# Targets
# ==============================================================================

.PHONY: all help clean fclean re backend frontend \
        backend-build backend-test backend-test-coverage backend-lint tidy \
        buf-dep buf-lint buf-format buf-generate buf-breaking \
        generate-openapi build-runner build-runner-clean rebuild-runner generate \
        openfga fga-validate fga-model sqlc-generate \
        docker-backend-build docker-backend-test docker-backend-test-integration \
        docker-backend-lint

## Default target: Build and start Docker containers in detached mode
all:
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

# ------------------------------------------------------------------------------
# Containerised Go toolchain
#
# For machines with no local Go install. The REPO ROOT is mounted, not
# backend/, because internal/authz's tests read authz/model.fga -- they assert
# the relation constants still match the real model, which only works if the
# model is visible. A named volume keeps the module cache between runs.
# ------------------------------------------------------------------------------
# Debian rather than alpine: -race needs cgo, and this image already has gcc.
GO_IMAGE   ?= golang:1.25
GO_CACHE   ?= music-room-gomod
GO_IN_DOCKER = docker run --rm -v "$(CURDIR)":/src -v $(GO_CACHE):/go/pkg/mod \
               -w /src/$(BACKEND_DIR) $(GO_IMAGE)
# Integration tests dial the services on published host ports, so they need the
# host's network rather than the container's.
GO_IN_DOCKER_NET = docker run --rm --network host -v "$(CURDIR)":/src \
                   -v $(GO_CACHE):/go/pkg/mod -w /src/$(BACKEND_DIR) $(GO_IMAGE)

## Build the backend in a container
docker-backend-build:
	$(GO_IN_DOCKER) go build ./...

## Run backend unit tests in a container (excludes the ones needing live services)
docker-backend-test:
	$(GO_IN_DOCKER) go test -race ./...

## Run every test including those that need Postgres and OpenFGA running
docker-backend-test-integration:
	docker compose up -d postgres openfga-init
	$(GO_IN_DOCKER_NET) go test -tags=integration ./...

## gofmt + vet in a container
docker-backend-lint:
	$(GO_IN_DOCKER) sh -c 'gofmt -l . && go vet ./...'

## Regenerate db/sqlc from db/schema + db/query in a container
sqlc-generate:
	docker run --rm -v "$(CURDIR)/$(BACKEND_DIR)":/src -w /src sqlc/sqlc:latest generate

# ==============================================================================
# OpenFGA
# ==============================================================================

## Start the OpenFGA server, its database, and push the model
openfga:
	docker compose up -d openfga-init

## Validate the authorization model locally — NOTE: this does not catch the server-side
## 512-byte cap on condition expressions, so `fga-model` is the real check
fga-validate:
	fga model validate --file authz/model.fga

## Push authz/model.fga into the running store (appends a new immutable model version)
fga-model:
	docker compose run --rm openfga-init

# ==============================================================================
# Docker Management & Cleanup
# ==============================================================================

## Stop and remove containers and build artifacts
clean:
	docker compose down
	rm -rf $(BUILD_DIR) $(BACKEND_DIR)/coverage.out $(BACKEND_DIR)/coverage.html

## Full cleanup: remove containers, volumes, local images, orphans, and generated clients
fclean: clean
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