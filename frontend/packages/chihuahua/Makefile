.PHONY: all deps generate clean test check

BUF_DIR := ./
BUF_GEN_CONFIG := ./buf.gen.yaml
GENERATED_DIR := lib/src/generated

all: clean deps generate

# Pass BUF_DIR directly as the target directory argument
deps:
	dart pub get
	buf dep update $(BUF_DIR)

# Pass BUF_DIR as the target directory and BUF_GEN_CONFIG to --template
generate:
	rm -rf $(GENERATED_DIR)
	buf generate --template $(BUF_GEN_CONFIG) $(BUF_DIR)

test:
	dart test

check:
	dart analyze
	dart format --output=none --set-exit-if-changed .

clean:
	rm -rf $(GENERATED_DIR)