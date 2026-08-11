# ==============================================================================
# Variables
# ==============================================================================
BIN_NAME      = protoc-gen-dart-custom
SRC_ENTRY     = bin/protoc_gen_dart_custom.dart
BUILD_DIR     = build
EXECUTABLE    = $(BUILD_DIR)/$(BIN_NAME)
GEN_OUT_DIR   = ../../lib/src/generated

.PHONY: all deps test build generate clean lint

# Default target runs dependencies, tests, and builds the executable
all: deps test build

# ------------------------------------------------------------------------------
# Dependencies & Linting
# ------------------------------------------------------------------------------

## Install Dart package dependencies
deps:
	@echo "==> Installing Dart dependencies..."
	dart pub get

## Analyze Dart source code for potential errors and styling
lint:
	@echo "==> Running Dart analyzer..."
	dart analyze

# ------------------------------------------------------------------------------
# Testing
# ------------------------------------------------------------------------------

## Run unit tests
test:
	@echo "==> Running plugin unit tests..."
	dart test

# ------------------------------------------------------------------------------
# Build
# ------------------------------------------------------------------------------

## Compile Dart script into a native executable binary for Buf/protoc
build:
	@echo "==> Compiling native plugin binary..."
	@mkdir -p $(BUILD_DIR)
	dart compile exe $(SRC_ENTRY) -o $(EXECUTABLE)
	@chmod +x $(EXECUTABLE)
	@echo "==> Compiled binary available at: $(EXECUTABLE)"

# ------------------------------------------------------------------------------
# Buf Code Generation
# ------------------------------------------------------------------------------

## Compile plugin and execute buf generate
generate: build
	@echo "==> Running Buf code generation..."
	buf generate

# ------------------------------------------------------------------------------
# Cleanup
# ------------------------------------------------------------------------------

## Remove compiled binaries and build artifacts
clean:
	@echo "==> Cleaning build directory..."
	@rm -rf $(BUILD_DIR)
	@rm -rf $(GEN_OUT_DIR)/*
	@echo "==> Clean complete."