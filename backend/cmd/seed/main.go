// Command seed fills a Music Room database with a large, consistent demo
// world: 122 accounts, their friends, playlists, events, votes, devices and
// history, with every OpenFGA tuple the rows owe and every picture on disk.
package main

import (
	"context"
	"database/sql"
	"errors"
	"flag"
	"fmt"
	"log"
	"os"
	"time"

	"example.com/music-app/db"
	"example.com/music-app/internal/authz"
	config "example.com/music-app/internal/infra/config"
	"example.com/music-app/internal/infra/media"
	"example.com/music-app/internal/seed"
	"github.com/jackc/pgx/v5/pgxpool"
	_ "github.com/jackc/pgx/v5/stdlib"
	"github.com/pressly/goose/v3"
)

func main() {
	reset := flag.Bool("reset", false, "empty every table, every OpenFGA tuple and the image folders first")
	offline := flag.Bool("offline", false, "do not ask Deezer for fresh preview URLs")
	docPath := flag.String("doc", "", "write the documentation of the world to this file and exit (no database)")
	flag.Parse()

	if *docPath != "" {
		if err := os.WriteFile(*docPath, []byte(seed.RenderDoc(seed.Build(seed.DocNow))), 0o644); err != nil {
			log.Fatalf("seed: %v", err)
		}
		log.Printf("seed: wrote %s", *docPath)
		return
	}
	if err := run(*reset, *offline); err != nil {
		log.Fatalf("seed: %v", err)
	}
}

func run(reset, offline bool) error {
	ctx := context.Background()
	dbURL := config.Getenv("APP_DATABASE_URL", "postgres://postgres:secret@localhost:5432/music_room?sslmode=disable")
	fgaConfig := authz.Config{
		APIURL:  config.Getenv("APP_OPENFGA_API_URL", "http://localhost:8082"),
		StoreID: config.Getenv("APP_OPENFGA_STORE_ID", "01MRAVTHZ00000000000000000"),
		ModelID: config.Getenv("APP_OPENFGA_MODEL_ID", ""),
	}
	storageDir := config.Getenv("APP_IMAGE_STORAGE_DIR", "data/images")

	if err := migrate(dbURL); err != nil {
		return err
	}
	pool, err := pgxpool.New(ctx, dbURL)
	if err != nil {
		return fmt.Errorf("database: %w", err)
	}
	defer pool.Close()

	seeded, err := seed.IsSeeded(ctx, pool)
	if err != nil {
		return err
	}
	switch {
	case reset:
		if err := seed.Wipe(ctx, pool, fgaConfig, storageDir); err != nil {
			return fmt.Errorf("reset: %w", err)
		}
	case seeded:
		return errors.New("the demo world is already there (alex@" + seed.EmailDomain + " exists). " +
			"`make seed-reset` wipes the database, OpenFGA and the images, then seeds again")
	}

	mediaStore, err := media.NewStore(ctx, media.S3Config{
		Endpoint:  config.Getenv("APP_S3_ENDPOINT", "http://localhost:9000"),
		Bucket:    config.Getenv("APP_S3_BUCKET", "music-room-media"),
		AccessKey: config.Getenv("APP_S3_ACCESS_KEY", "admin"),
		SecretKey: config.Getenv("APP_S3_SECRET_KEY", "password123"),
		Region:    config.Getenv("APP_S3_REGION", "us-east-1"),
	})
	if err != nil {
		return err
	}

	res, err := seed.Run(ctx, seed.Config{
		Pool:       pool,
		FGA:        fgaConfig,
		MediaStore: mediaStore,
		StorageDir: storageDir,
		Offline:    offline,
	})
	if err != nil {
		return err
	}

	log.Printf("seed: done in %s: %d rows, %d permission changes, %d pictures",
		res.Duration.Round(10*time.Millisecond), res.RowsCreated, res.PermissionChanges, res.ImagesCreated)
	log.Printf("seed: sign in as alex@%s / %s (docs/init_script_doc.md lists everyone)", seed.EmailDomain, seed.Password)
	return nil
}

func migrate(dbURL string) error {
	std, err := sql.Open("pgx", dbURL)
	if err != nil {
		return err
	}
	defer std.Close()
	goose.SetBaseFS(db.MigrationsFS)
	goose.SetLogger(goose.NopLogger())
	if err := goose.SetDialect("postgres"); err != nil {
		return err
	}
	if err := goose.Up(std, "schema"); err != nil {
		return fmt.Errorf("migrations: %w", err)
	}
	return nil
}
