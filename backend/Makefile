# ==============================================================================
# Variables
# ==============================================================================
APP_NAME     ?= app-backend
BUILD_DIR    ?= ./bin
MAIN_FILE    ?= ./cmd/main.go
GO           ?= go
BUF          ?= buf

# ==============================================================================
# Targets
# ==============================================================================

.PHONY: all help buf-lint buf-format buf-generate buf-breaking generate build run test test-coverage lint clean tidy

all: generate build

## Help target to display available commands
help:
	@echo "Usage: make [target]"
	@echo ""
	@echo "Available targets:"
	@echo "  buf-lint       Run buf linter on proto files"
	@echo "  buf-format     Format proto files with buf"
	@echo "  buf-generate   Generate Go code from proto using buf"
	@echo "  buf-breaking   Check for breaking changes against main branch"
	@echo "  generate       Run all code generation tasks (buf)"
	@echo "  build          Build the Go server binary"
	@echo "  run            Run the Go backend server"
	@echo "  test           Run Go unit tests"
	@echo "  test-coverage  Run Go unit tests with coverage report"
	@echo "  lint           Run golangci-lint on Go code"
	@echo "  tidy           Download dependencies and clean go.mod"
	@echo "  clean          Remove built binaries and test artifacts"

## Lint protocol buffer files
buf-lint:
	$(BUF) lint

## Format protocol buffer files
buf-format:
	$(BUF) format -w

## Generate Go code from proto using buf
buf-generate:
	$(BUF) generate

## Check for breaking changes against git main branch
buf-breaking:
	$(BUF) breaking --against '.git#branch=main'

## Run code generation pipelines
generate: buf-generate

## Download dependencies and prune go.mod
tidy:
	$(GO) mod tidy

## Build the binary
build:
	mkdir -p $(BUILD_DIR)
	$(GO) build -o $(BUILD_DIR)/$(APP_NAME) $(MAIN_FILE)

## Run the server locally
run:
	$(GO) run $(MAIN_FILE)

## Run tests
test:
	$(GO) test -v -race ./...

## Run tests with coverage
test-coverage:
	$(GO) test -v -race -coverprofile=coverage.out ./...
	$(GO) tool cover -html=coverage.out -o coverage.html

## Lint Go source code (requires golangci-lint)
lint:
	golangci-lint run ./...

## Clean built artifacts and generated outputs
clean:
	rm -rf $(BUILD_DIR) coverage.out coverage.html