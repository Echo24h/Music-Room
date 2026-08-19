package main

import (
	"context"
	"database/sql"
	"fmt"
	"log"
	"net"
	"time"

	pb "example.com/music-app/gen/go/music_room/v1"
	"github.com/redis/go-redis/v9"
	"google.golang.org/grpc"
	"google.golang.org/grpc/reflection" // For debugging with grpcurl

	"github.com/jackc/pgx/v5/pgxpool"
	_ "github.com/jackc/pgx/v5/stdlib"
	"github.com/pressly/goose/v3"

	// 1. Import your root db package (holds MigrationsFS)
	"example.com/music-app/db"

	// 2. Import your sqlc package under an alias like 'sqlc' instead of 'db'

	"example.com/music-app/internal/config"

	"net/http"

	"example.com/music-app/internal/services"
	"github.com/gorilla/websocket"
	"github.com/grpc-ecosystem/grpc-gateway/v2/runtime"
	"google.golang.org/grpc/credentials/insecure"

	// 3. Import your register package for the AuthServer
	"example.com/music-app/internal/auth/register"
	"example.com/music-app/internal/authz"
	"example.com/music-app/internal/authz/outbox"
	"example.com/music-app/internal/security"
	"example.com/music-app/internal/user"
)

// 2. Helper function to apply migrations on boot
func runMigrations(dbURL string) error {
	stdDb, err := sql.Open("pgx", dbURL)
	if err != nil {
		return fmt.Errorf("failed to open stdlib connection for goose: %w", err)
	}
	defer stdDb.Close()

	// Access MigrationsFS from the root 'db' package
	goose.SetBaseFS(db.MigrationsFS)

	if err := goose.SetDialect("postgres"); err != nil {
		return fmt.Errorf("failed to set goose dialect: %w", err)
	}

	log.Println("Checking for pending database migrations...")
	if err := goose.Up(stdDb, "schema"); err != nil {
		return fmt.Errorf("goose migration failed: %w", err)
	}

	log.Println("Database schema is up to date!")
	return nil
}

var upgrader = websocket.Upgrader{
	ReadBufferSize:  1024,
	WriteBufferSize: 1024,
	CheckOrigin: func(r *http.Request) bool {
		// Allow all origins for development (restrict this in production)
		return true
	},
}

func handleWebSocket(w http.ResponseWriter, r *http.Request) {
	conn, err := upgrader.Upgrade(w, r, nil)
	if err != nil {
		log.Printf("Failed to set websocket upgrade: %v", err)
		return
	}
	defer conn.Close()

	log.Println("Client connected via WebSocket")

	for {
		_, msg, err := conn.ReadMessage()
		if err != nil {
			log.Printf("WebSocket disconnected: %v", err)
			break
		}

		log.Printf("Received message: %s", string(msg))

		// Echo back or push notifications
		err = conn.WriteMessage(websocket.TextMessage, msg)
		if err != nil {
			log.Printf("Error writing message: %v", err)
			break
		}
	}
}

func main() {
	ctx := context.Background()
	dbURL := config.Getenv("APP_DATABASE_URL", "postgres://postgres:secret@localhost:5432/music_room?sslmode=disable")
	grpcAddr := config.Getenv("APP_GRPC_ADDR", ":50051")
	httpAddr := config.Getenv("APP_HTTP_ADDR", ":8080")
	redisAddr := config.Getenv("APP_REDIS_ADDR", "localhost:6379")
	redisDB := config.Getenv("APP_REDIS_DB", 0)

	if err := runMigrations(dbURL); err != nil {
		log.Fatalf("Migration step failed: %v", err)
	}

	pool, err := pgxpool.New(ctx, dbURL)
	if err != nil {
		log.Fatalf("Unable to connect to database: %v\n", err)
	}
	defer pool.Close()

	if err := pool.Ping(ctx); err != nil {
		log.Fatalf("Database ping failed: %v\n", err)
	}

	// OpenFGA. Le boot échoue si le store est injoignable ou vide : une écriture
	// de tuple qui part dans le vide ne se voit pas, et le premier symptôme
	// serait une permission refusée sans raison, longtemps après.
	fgaClient, err := authz.NewClient(authz.Config{
		APIURL:  config.Getenv("APP_OPENFGA_API_URL", "http://localhost:8082"),
		StoreID: config.Getenv("APP_OPENFGA_STORE_ID", "01MRAVTHZ00000000000000000"),
		ModelID: config.Getenv("APP_OPENFGA_MODEL_ID", ""),
	})
	if err != nil {
		log.Fatalf("OpenFGA client: %v", err)
	}
	modelID, err := fgaClient.Ping(ctx)
	if err != nil {
		log.Fatalf("OpenFGA: %v", err)
	}
	log.Printf("OpenFGA ready, authorization model %s", modelID)

	tupleOutbox := outbox.New(fgaClient)
	outbox.LogBacklog(ctx, pool)

	// Assemblage de la chaîne auth : repository -> service -> handler.
	userRepo := user.NewRepository(pool, tupleOutbox)
	hasher := security.NewArgon2Hasher()
	minPasswordLen := config.Getenv("APP_MIN_PASSWORD_LENGTH", register.DefaultMinPasswordLen)
	registerSvc := register.NewService(userRepo, hasher, minPasswordLen)

	redisClient := redis.NewClient(&redis.Options{
		Addr: redisAddr,
		DB:   redisDB,
	})
	defer redisClient.Close()

	if err := pingRedis(ctx, redisClient); err != nil {
		log.Fatalf("Redis ping failed: %v", err)
	}

	// Reprend les changements de tuples dont la tentative synchrone a échoué, et
	// ceux dont le processus est mort avant de la faire. Sans lui, l'outbox
	// garantit qu'aucun changement n'est perdu mais rien ne les rattrape jamais.
	workerCtx, stopWorker := context.WithCancel(ctx)
	defer stopWorker()
	go outbox.NewWorker(tupleOutbox, pool, outbox.WorkerConfig{
		Interval:  time.Duration(config.Getenv("APP_OPENFGA_SYNC_INTERVAL_SECONDS", 15)) * time.Second,
		BatchSize: int32(config.Getenv("APP_OPENFGA_SYNC_BATCH", 20)),
	}).Run(workerCtx)

	lis, err := net.Listen("tcp", grpcAddr)
	if err != nil {
		log.Fatalf("failed to listen: %v", err)
	}

	grpcServer := grpc.NewServer()
	// Register reflection service on gRPC server.
	// This allows debugging tools like grpcurl.
	reflection.Register(grpcServer)

	// Create a DeezerClient instance
	deezerClient := services.NewDeezerClient()
	pb.RegisterMusicServiceServer(grpcServer, services.NewMusicServer(deezerClient))

	// Create an AuthServer instance
	authServer := services.NewAuthServer(registerSvc)
	pb.RegisterAuthServiceServer(grpcServer, authServer)

	go func() {
		log.Printf("gRPC server listening on %s", grpcAddr)
		if err := grpcServer.Serve(lis); err != nil {
			log.Fatalf("failed to serve gRPC: %v", err)
		}
	}()

	// 2. Setup gRPC-Gateway multiplexer
	gwmux := runtime.NewServeMux()
	opts := []grpc.DialOption{grpc.WithTransportCredentials(insecure.NewCredentials())}

	if err := pb.RegisterMusicServiceHandlerFromEndpoint(ctx, gwmux, grpcAddr, opts); err != nil {
		log.Fatalf("Failed to register gRPC-Gateway endpoint: %v", err)
	}

	// 3. Create top-level HTTP router to combine WebSocket and Gateway
	topMux := http.NewServeMux()
	topMux.HandleFunc("/ws", handleWebSocket) // WebSocket endpoint
	topMux.Handle("/", gwmux)                 // gRPC-Gateway REST routes

	log.Printf("HTTP Gateway and WebSocket server listening on %s", httpAddr)
	if err := http.ListenAndServe(httpAddr, topMux); err != nil {
		log.Fatalf("failed to serve HTTP: %v", err)
	}
}

func pingRedis(ctx context.Context, client *redis.Client) error {
	pingCtx, cancel := context.WithTimeout(ctx, 2*time.Second)
	defer cancel()

	if err := client.Ping(pingCtx).Err(); err != nil {
		return fmt.Errorf("unable to ping redis: %w", err)
	}

	return nil
}
