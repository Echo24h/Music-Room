FROM golang:alpine AS builder
WORKDIR /src

ENV GOTOOLCHAIN=auto

RUN apk add --no-cache git ca-certificates
RUN update-ca-certificates

COPY packages/dobermann packages/dobermann
COPY backend/go.mod backend/go.sum backend/
RUN cd backend && go mod download

COPY backend backend

RUN cd backend && CGO_ENABLED=0 GOOS=linux go build -o /music-room-backend ./cmd

FROM gcr.io/distroless/static-debian12
WORKDIR /
COPY --from=builder /music-room-backend /music-room-backend
EXPOSE 50051
ENTRYPOINT ["/music-room-backend"]
