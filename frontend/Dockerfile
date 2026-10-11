# The Flutter app, generated and built with Docker alone -- for the evaluation
# machines, which have Docker and nothing else (no Flutter, no Android SDK, no
# protoc plugins).
#
# Build context: the repository root, not frontend/ -- the protos and the buf
# config live up there. frontend/Dockerfile.dockerignore keeps the context to
# what this file copies. Build for linux/amd64 (the Makefile passes it): the
# Android SDK's aapt2 has no linux-arm64 build, so on an Apple Silicon Mac this
# runs emulated -- slowly, but it runs.
#
# Targets (`docker build --target <t> --output <dir>`):
#   gen      lib/gen/ alone: the Dart stubs, the merged spec and the OpenAPI
#            client, what `make generate` puts there on a host with the tools
#   apk-out  music-room.apk alone, release mode, x86_64 (the emulator's ABI)
#
# lib/gen is gitignored, so like backend/Dockerfile this generates it rather
# than expecting it from the host.

ARG FLUTTER_IMAGE=ghcr.io/cirruslabs/flutter:3.44.0

# --- Go-built code generation tools ------------------------------------------
# On the build machine's own platform, cross-compiled to the target's: under
# emulation a Go build takes minutes, natively seconds.
FROM --platform=$BUILDPLATFORM golang:1.25-alpine AS tools
ARG TARGETARCH
# Same versions as the Makefile's `tools` target.
ARG BUF_VERSION=v1.47.2
ARG GRPC_GATEWAY_VERSION=v2.30.0
RUN CGO_ENABLED=0 GOOS=linux GOARCH=$TARGETARCH go install github.com/bufbuild/buf/cmd/buf@${BUF_VERSION} && \
    CGO_ENABLED=0 GOOS=linux GOARCH=$TARGETARCH go install github.com/grpc-ecosystem/grpc-gateway/v2/protoc-gen-openapiv2@${GRPC_GATEWAY_VERSION} && \
    mkdir /out && \
    # go install puts cross-compiled binaries under bin/linux_<arch>/, native ones in bin/.
    if [ -d /go/bin/linux_$TARGETARCH ]; then cp /go/bin/linux_$TARGETARCH/* /out/; \
    else cp /go/bin/buf /go/bin/protoc-gen-openapiv2 /out/; fi

# --- Dart stubs + merged OpenAPI spec -----------------------------------------
FROM ${FLUTTER_IMAGE} AS dart-gen
ARG PROTOC_PLUGIN_VERSION=25.0.0
RUN dart pub global activate protoc_plugin ${PROTOC_PLUGIN_VERSION}
ENV PATH=$PATH:/root/.pub-cache/bin
COPY --from=tools /out/ /usr/local/bin/
WORKDIR /src
COPY buf.yaml buf.lock buf.gen.frontend.yaml ./
COPY proto proto
# buf fetches the googleapis/grpc-gateway deps pinned in buf.lock: needs network.
RUN buf generate --template buf.gen.frontend.yaml

# --- OpenAPI Dart client + the api.dart barrel ----------------------------------
# Same arguments as the Makefile's generate-openapi.
FROM openapitools/openapi-generator-cli:v7.25.0 AS openapi
COPY --from=dart-gen /src/frontend/app/lib/gen/ /work/gen/
RUN java -jar /opt/openapi-generator/modules/openapi-generator-cli/target/openapi-generator-cli.jar generate \
        -i /work/gen/api_spec.swagger.json \
        -g dart \
        -o /work/gen/openapi_client \
        --additional-properties=pubName=openapi_client \
        --additional-properties=nullableFields=false,legacyDiscriminatorBehavior=false \
        --global-property=apiTests=false,modelTests=false,apiDocs=false,modelDocs=false
COPY frontend/app/tool/write_api_barrel.sh /usr/local/bin/
RUN write_api_barrel.sh /work/gen

FROM scratch AS gen
COPY --from=openapi /work/gen/ /

# --- The APK -------------------------------------------------------------------
FROM ${FLUTTER_IMAGE} AS apk

# frontend/app/android/gradle.properties asks for an 8 GB heap, sized for a
# developer machine; on an evaluation machine that also runs the stack and an
# emulator it is the build that gets killed. The user-home gradle.properties
# wins over the project's, so the repo file stays as it is.
# File watching is for incremental IDE builds; under emulation (an Apple
# Silicon Mac building amd64) its inotify poll throws on every build.
RUN mkdir -p /root/.gradle && printf '%s\n' \
    'org.gradle.jvmargs=-Xmx3g -XX:MaxMetaspaceSize=1g -XX:+HeapDumpOnOutOfMemoryError' \
    'org.gradle.daemon=false' \
    'org.gradle.vfs.watch=false' > /root/.gradle/gradle.properties

# Every SDK package the Gradle build asks for, installed here rather than by AGP
# on demand. When AGP 8.13 installs a package in the middle of a build, it
# then fails to find API 37 ("Failed to find target with hash string
# 'android-37'"), the package it compiles against (android/app/build.gradle.kts,
# flutter_secure_storage) and which the SDK now ships as
# "platforms;android-37.0". With everything present up front it is found.
# Keep the list in step with what the build reports installing ("Installing
# ... in /opt/android-sdk-linux/...") after a Flutter or plugin upgrade.
ARG NDK_VERSION=28.2.13676358
RUN yes | sdkmanager "platforms;android-37.0" "platforms;android-35" "build-tools;35.0.0" \
        "ndk;${NDK_VERSION}" "cmake;3.22.1" >/dev/null

WORKDIR /src/frontend/app
# Dependencies first: this layer stays cached until pubspec.lock changes.
COPY frontend/app/pubspec.yaml frontend/app/pubspec.lock ./
RUN flutter pub get
COPY frontend/app ./
COPY --from=gen / lib/gen/

# Baked in at compile time (lib/globals/app_constants.dart reads
# String.fromEnvironment). The default is the backend's fixed address on the
# compose network (docker-compose.yaml), which is how the emulator containers
# reach it.
ARG BACKEND_HOST=172.30.0.10
ARG BACKEND_PORT=50051
ARG BACKEND_HTTP_PORT=8081

# The caches hold what Gradle downloads on a first build (its distribution,
# the Maven artifacts), so a rebuild after a code change does not fetch them
# again. Not the SDK: that is installed above, in the image.
RUN --mount=type=cache,target=/root/.gradle/caches \
    --mount=type=cache,target=/root/.gradle/wrapper \
    flutter build apk --release --target-platform android-x64 \
        --dart-define=BACKEND_HOST=${BACKEND_HOST} \
        --dart-define=BACKEND_PORT=${BACKEND_PORT} \
        --dart-define=BACKEND_HTTP_PORT=${BACKEND_HTTP_PORT}

FROM scratch AS apk-out
COPY --from=apk /src/frontend/app/build/app/outputs/flutter-apk/app-release.apk /music-room.apk
