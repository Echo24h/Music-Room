FROM golang:1.26-alpine AS builder
WORKDIR /app

RUN apk add --no-cache git ca-certificates
RUN update-ca-certificates

COPY packages/dobermann /app/packages/dobermann
COPY backend/go.mod backend/go.sum ./backend/
WORKDIR /app/backend
RUN go mod download

COPY backend/ ./
RUN CGO_ENABLED=0 GOOS=linux go build -o /music-room-backend ./cmd

FROM gcr.io/distroless/static-debian12
WORKDIR /
COPY --from=builder /music-room-backend /music-room-backend
EXPOSE 50051
ENTRYPOINT ["/music-room-backend"]