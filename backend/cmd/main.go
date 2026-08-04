package main

import (
	"context"
	"database/sql"
	"fmt"
	"log"
	"net"
	"os"
	"strconv"
	"time"

	pb "example.com/music-app/gen/go/app/v1"
	"github.com/redis/go-redis/v9"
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

func (s *MusicServer) GetPlaylists(ctx context.Context, req *pb.GetPlaylistsRequest) (*pb.GetPlaylistsResponse, error) {
	_ = ctx
	_ = req

	return &pb.GetPlaylistsResponse{Playlists: []*pb.Playlist{}}, nil
}

func (s *MusicServer) GetSong(ctx context.Context, req *pb.GetSongRequest) (*pb.GetSongResponse, error) {
	_ = ctx

	return &pb.GetSongResponse{
		Song: &pb.Song{
			Id:          req.GetId(),
			Title:       "Music Room Demo Track",
			Artist:      "Music Room",
			Duration:    "03:24",
			AlbumArtUrl: "https://example.com/cover.png",
			IsLiked:     false,
		},
	}, nil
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
	dbURL := getenv("APP_DATABASE_URL", "postgres://postgres:secret@localhost:5432/music_room?sslmode=disable")
	grpcAddr := getenv("APP_GRPC_ADDR", ":50051")
	redisAddr := getenv("APP_REDIS_ADDR", "localhost:6379")
	redisDB := getenvInt("APP_REDIS_DB", 0)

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
	queries := sqlc.New(pool)
	_, _ = queries, pool

	redisClient := redis.NewClient(&redis.Options{
		Addr: redisAddr,
		DB:   redisDB,
	})
	defer redisClient.Close()

	if err := pingRedis(ctx, redisClient); err != nil {
		log.Fatalf("Redis ping failed: %v", err)
	}

	lis, err := net.Listen("tcp", grpcAddr)
	if err != nil {
		log.Fatalf("failed to listen: %v", err)
	}

	grpcServer := grpc.NewServer()
	pb.RegisterMusicServiceServer(grpcServer, &MusicServer{})

	log.Printf("gRPC server listening on %s", grpcAddr)
	if err := grpcServer.Serve(lis); err != nil {
		log.Fatalf("failed to serve: %v", err)
	}
}

func getenv(key, fallback string) string {
	v := os.Getenv(key)
	if v == "" {
		return fallback
	}
	return v
}

func getenvInt(key string, fallback int) int {
	v := os.Getenv(key)
	if v == "" {
		return fallback
	}

	parsed, err := strconv.Atoi(v)
	if err != nil {
		return fallback
	}

	return parsed
}

func pingRedis(ctx context.Context, client *redis.Client) error {
	pingCtx, cancel := context.WithTimeout(ctx, 2*time.Second)
	defer cancel()

	if err := client.Ping(pingCtx).Err(); err != nil {
		return fmt.Errorf("unable to ping redis: %w", err)
	}

	return nil
}
