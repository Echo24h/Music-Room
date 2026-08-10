# ==============================================================================
# Variables
# ==============================================================================
SWAGGER_PATH ?= ./lib/generated/api_spec.swagger.json
OPENAPI_OUT  ?= ./lib/generated/openapi_client
PUB_NAME     ?= openapi_client

# ==============================================================================
# Targets
# ==============================================================================

.PHONY: all help buf-lint buf-format buf-generate buf-breaking generate-openapi generate clean build-runner build-runner-clean rebuild-runner



## Help target to display available commands
help:
	@echo "Usage: make [target]"
	@echo ""
	@echo "Available targets:"
	@echo "  buf-lint          Run buf linter on proto files"
	@echo "  buf-format        Format proto files with buf"
	@echo "  buf-generate      Generate code from proto using buf"
	@echo "  buf-breaking      Check for breaking changes against main branch"
	@echo "  generate-openapi  Generate Dart client from Swagger/OpenAPI spec"
	@echo "  build-runner      Generate code using build_runner"
	@echo "  build-runner-clean Clean the build_runner cache"
	@echo "  rebuild-runner    Clean cache and regenerate code in one step"
	@echo "  generate          Run all code generation tasks (buf + openapi + build-runner)"
	@echo "  clean             Remove generated OpenAPI files"

## Lint protocol buffer files
buf-lint:
	buf lint

## Format protocol buffer files
buf-format:
	buf format -w

## Generate code from proto using buf
buf-generate:
	buf generate

## Check for breaking changes against git main branch
buf-breaking:
	buf breaking --against '.git#branch=main'
	

## Generate Dart client using openapi-generator
generate-openapi:
	openapi-generator generate \
		-i $(SWAGGER_PATH) \
		-g dart \
		-o $(OPENAPI_OUT) \
		--additional-properties=pubName=$(PUB_NAME) \
		--additional-properties=nullableFields=false,legacyDiscriminatorBehavior=false

## Run all code generation pipelines
generate: buf-generate generate-openapi

# Generate code using build_runner
build-runner:
	dart run build_runner build --delete-conflicting-outputs

# Clean the build_runner cache
build-runner-clean:
	dart run build_runner clean

# Clean cache and regenerate code in one step
rebuild-runner: build-runner-clean build-runner

## Clean generated OpenAPI directory
clean:
	rm -rf $(OPENAPI_OUT)