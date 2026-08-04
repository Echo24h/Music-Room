package main

import (
	"context"
	"database/sql"
	"fmt"
	"log"
	"net"

	pb "example.com/music-app/gen/go/app/v1"
	"google.golang.org/grpc"

	"github.com/jackc/pgx/v5/pgxpool"
	_ "github.com/jackc/pgx/v5/stdlib"
	"github.com/pressly/goose/v3"

	// 1. Import your root db package (holds MigrationsFS)
	"example.com/music-app/db"

	// 2. Import your sqlc package under an alias like 'sqlc' instead of 'db'
	sqlc "example.com/music-app/db/sqlc"
)

type MusicServer struct {
	pb.UnimplementedMusicServiceServer
}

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

func main() {
	ctx := context.Background()
	dbURL := "postgres://postgres:secret@localhost:5432/mydb?sslmode=disable"

	// STEP 1: Run pending migrations on startup
	if err := runMigrations(dbURL); err != nil {
		log.Fatalf("Migration step failed: %v", err)
	}

	// STEP 2: Initialize high-performance pgxpool connection pool for queries
	pool, err := pgxpool.New(ctx, dbURL)
	if err != nil {
		log.Fatalf("Unable to connect to database: %v\n", err)
	}
	defer pool.Close()

	// 2. Ping database to verify connection
	if err := pool.Ping(ctx); err != nil {
		log.Fatalf("Database ping failed: %v\n", err)
	}
	fmt.Println("Successfully connected to PostgreSQL via pgxpool!")

	// 3. Initialize sqlc Queries engine
	queries := sqlc.New(pool)

	// 4. Execute a type-safe query!
	newUser, err := queries.CreateUser(ctx, sqlc.CreateUserParams{
		Name:  "Jane Doe",
		Email: "jane@example.com",
	})
	if err != nil {
		log.Fatalf("Failed to create user: %v\n", err)
	}

	fmt.Printf("User created! ID: %d, Name: %s\n", newUser.ID, newUser.Name)

	// 5. Listen on a local TCP port
	lis, err := net.Listen("tcp", ":50051")
	if err != nil {
		log.Fatalf("failed to listen: %v", err)
	}

	// 6. Create gRPC server instance
	grpcServer := grpc.NewServer()

	// 7. Register your service implementations using the generated functions
	pb.RegisterMusicServiceServer(grpcServer, &MusicServer{})
	// pb.RegisterUserServiceServer(grpcServer, &UserServer{})
	// pb.RegisterEventServiceServer(grpcServer, &EventServer{})

	// 8. Start serving
	log.Println("gRPC server listening on :50051...")
	if err := grpcServer.Serve(lis); err != nil {
		log.Fatalf("failed to serve: %v", err)
	}
}
