package main

import (
	"context"
	"database/sql"
	"fmt"
	"log"
	"net"
	"strings"
	"time"

	dobermann_gen "example.com/music-app/gen/dobermann_gen"
	pb "example.com/music-app/gen/go/music_room/v1"
	"github.com/joho/godotenv"
	"google.golang.org/grpc"
	"google.golang.org/grpc/reflection" // For debugging with grpcurl

	"github.com/jackc/pgx/v5/pgxpool"
	_ "github.com/jackc/pgx/v5/stdlib"
	"github.com/pressly/goose/v3"

	// 1. Import your root db package (holds MigrationsFS)
	"example.com/music-app/db"
	sqlc "example.com/music-app/db/sqlc"

	// 2. Import your sqlc package under an alias like 'sqlc' instead of 'db'
	config "example.com/music-app/internal/infra/config"
	"example.com/music-app/internal/infra/mailer"
	"example.com/music-app/internal/infra/media"
	infraredis "example.com/music-app/internal/infra/redis"
	"example.com/music-app/internal/ingest"

	"net/http"

	authhandler "example.com/music-app/internal/handlers/auth"
	musicproviderhandler "example.com/music-app/internal/handlers/music_provider"
	dobermanninfra "example.com/music-app/internal/infra/dobermann"
	"example.com/music-app/internal/infra/music_provider"
	dobermann "github.com/TomWeimer/Dobermann"
	"github.com/grpc-ecosystem/grpc-gateway/v2/runtime"

	// 3. Import your register package for the AuthServer
	"example.com/music-app/internal/apidocs"
	"example.com/music-app/internal/authz"
	"example.com/music-app/internal/authz/outbox"
	authcommands "example.com/music-app/internal/handlers/auth/commands"
	delegationhandler "example.com/music-app/internal/handlers/delegation"
	eventhandler "example.com/music-app/internal/handlers/event"
	playlisthandler "example.com/music-app/internal/handlers/playlist"
	testinghandler "example.com/music-app/internal/handlers/testing"
	userhandler "example.com/music-app/internal/handlers/user"
	"example.com/music-app/internal/infra/oauth"
	"example.com/music-app/internal/repositories"
	"example.com/music-app/internal/security"
	"example.com/music-app/internal/toolbox"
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

func main() {
	loadDotenv()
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
	fgaConfig := authz.Config{
		APIURL:  config.Getenv("APP_OPENFGA_API_URL", "http://localhost:8082"),
		StoreID: config.Getenv("APP_OPENFGA_STORE_ID", "01MRAVTHZ00000000000000000"),
		ModelID: config.Getenv("APP_OPENFGA_MODEL_ID", ""),
	}
	fgaClient, err := authz.NewClient(fgaConfig)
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

	// Assemblage de la chaîne auth : repository -> commands -> handler/provider.
	userRepo := repositories.NewUserRepository(pool, tupleOutbox)
	sessionRepo := repositories.NewSessionRepository(pool)
	tokenRepo := repositories.NewTokenRepository(pool)
	loginAttemptRepo := repositories.NewLoginAttemptRepository(pool)
	hasher := security.NewArgon2Hasher()
	tokenGen := security.NewSessionTokenGenerator()
	minPasswordLen := config.Getenv("APP_MIN_PASSWORD_LENGTH", authcommands.DefaultMinPasswordLen)
	sessionTTLDays := config.Getenv("APP_SESSION_TTL_DAYS", 30)
	codeTTLMinutes := config.Getenv("APP_EMAIL_CODE_TTL_MINUTES", 15)
	codeMaxAttempts := config.Getenv("APP_CODE_MAX_ATTEMPTS", authcommands.DefaultCodeMaxAttempts)
	mail := buildMailer()
	oauthRegistry := buildOAuthRegistry()

	authCmds := authcommands.NewCommands(
		userRepo,
		sessionRepo,
		tokenRepo,
		loginAttemptRepo,
		hasher,
		tokenGen,
		oauthRegistry,
		mail,
		authcommands.Config{
			MinPasswordLen:  minPasswordLen,
			SessionTTL:      time.Duration(sessionTTLDays) * 24 * time.Hour,
			CodeTTL:         time.Duration(codeTTLMinutes) * time.Minute,
			CodeMaxAttempts: codeMaxAttempts,
		},
	)

	authProvider := authhandler.NewDobermannAuthProvider(authCmds)

	sessionIdleDays := config.Getenv("APP_SESSION_IDLE_DAYS", 7)
	authenticator := security.NewAuthenticator(sessionRepo, tokenGen,
		time.Duration(sessionIdleDays)*24*time.Hour)
	permissions := security.NewInterceptor(authenticator, fgaClient, security.NewResolver(pool), sqlc.New(pool))

	serverID := config.Getenv("APP_SERVER_ID", "music-room-node-1")
	redisInfra, err := infraredis.NewClient(ctx, infraredis.DefaultConfig(redisAddr, redisDB))
	if err != nil {
		log.Fatalf("Redis initialization failed: %v", err)
	}
	defer redisInfra.Close()

	delayedScheduler := infraredis.NewDelayedScheduler(redisInfra)
	sessionStore := infraredis.NewRedisSessionStore(redisInfra.Raw())
	eventBus := infraredis.NewRedisEventBus(redisInfra)

	eventStreamer := dobermanninfra.NewStreamer(redisInfra.Raw(), pool, "events:stream")

	patchProvider := dobermanninfra.NewDatabasePatchProvider(pool, fgaClient)

	dobServer := dobermann.New(
		eventBus,
		dobermann.WithSessionStore(sessionStore, serverID),
		dobermann.WithAuthProvider(authProvider),
		dobermann.WithAuthorizer(permissions),
		dobermann.WithEventStreamer(eventStreamer),
		dobermann.WithPatchProvider(patchProvider),
		dobermann.WithGatewayMuxOptions(runtime.WithIncomingHeaderMatcher(activityHeaderMatcher)),
	)

	// Reprend les changements de tuples dont la tentative synchrone a échoué, et
	// ceux dont le processus est mort avant de la faire. Sans lui, l'outbox
	// garantit qu'aucun changement n'est perdu mais rien ne les rattrape jamais.
	workerCtx, stopWorker := context.WithCancel(ctx)
	defer stopWorker()
	go outbox.NewWorker(tupleOutbox, pool, outbox.WorkerConfig{
		Interval:  time.Duration(config.Getenv("APP_OPENFGA_SYNC_INTERVAL_SECONDS", 15)) * time.Second,
		BatchSize: int32(config.Getenv("APP_OPENFGA_SYNC_BATCH", 20)),
	}).Run(workerCtx)
	go delayedScheduler.Start(workerCtx, 500*time.Millisecond)

	lis, err := net.Listen("tcp", grpcAddr)
	if err != nil {
		log.Fatalf("failed to listen: %v", err)
	}

	// Register reflection service on Dobermann gRPC server for debugging with grpcurl.
	reflection.Register(dobServer.GRPCServer())

	// Create a DeezerClient instance
	deezerClient := music_provider.NewDeezerClient()

	// RustFS S3 object storage for user avatars and playlist covers.
	mediaStore, err := media.NewStore(ctx, media.S3Config{
		Endpoint:  config.Getenv("APP_S3_ENDPOINT", "http://localhost:9000"),
		Bucket:    config.Getenv("APP_S3_BUCKET", "music-room-media"),
		AccessKey: config.Getenv("APP_S3_ACCESS_KEY", "admin"),
		SecretKey: config.Getenv("APP_S3_SECRET_KEY", "password123"),
		Region:    config.Getenv("APP_S3_REGION", "us-east-1"),
	})
	if err != nil {
		log.Fatalf("could not initialize S3 media storage: %v", err)
	}
	mediaClient := media.NewClient(config.Getenv("APP_IMAGE_SERVICE_URL", "http://localhost:8080"))

	// Ingestion pipeline: seeds baseline catalogue, system curator, and in dev mode the demo world.
	if config.Getenv("APP_RUN_INGESTION", "true") == "true" {
		isDev := config.Getenv("APP_ENV", "development") != "production"
		storageDir := config.Getenv("APP_IMAGE_STORAGE_DIR", "data/images")
		ingestSvc := ingest.NewIngestionService(pool, fgaConfig, mediaStore, storageDir, isDev)
		if err := ingestSvc.Run(ctx); err != nil {
			log.Printf("[Ingest] Ingestion warning: %v", err)
		}
	}

	// Un repository par service qui écrit des permissions : c'est lui qui ouvre
	// la transaction, donc c'est lui qui porte l'outbox. Voir
	// docs/authz-sync-guide.md -- passer le pool à Enqueue au lieu de la
	// transaction compile et vide le pattern de sa garantie.
	playlistRepo := repositories.NewPlaylistRepository(pool, tupleOutbox)
	eventRepo := repositories.NewEventRepository(pool, tupleOutbox)
	delegationRepo := repositories.NewDelegationRepository(pool, tupleOutbox)

	// Unified Toolbox aggregating infrastructure and domain capabilities
	tb := toolbox.NewToolbox(
		pool,
		redisInfra.Raw(),
		eventStreamer,
		fgaClient,
		tupleOutbox,
		mediaStore,
		mediaClient,
		deezerClient,
		delayedScheduler,
	)

	// Create and register MusicProviderService via Dobermann
	musicProviderHandler := musicproviderhandler.NewHandler(tb)
	if err := dobServer.RegisterService(ctx, func(ctx context.Context, registrar grpc.ServiceRegistrar, gwMux *runtime.ServeMux, registry *dobermann.SessionRegistry, demuxer *dobermann.Demuxer) error {
		return dobermann_gen.RegisterMusicProviderService(ctx, registrar, gwMux, registry, demuxer, musicProviderHandler)
	}); err != nil {
		log.Fatalf("Failed to register MusicProviderService: %v", err)
	}

	// Create and register PlaylistService via Dobermann with decoupled CQRS handlers
	playlistHandler := playlisthandler.NewHandler(tb, playlistRepo)
	if err := dobServer.RegisterService(ctx, func(ctx context.Context, registrar grpc.ServiceRegistrar, gwMux *runtime.ServeMux, registry *dobermann.SessionRegistry, demuxer *dobermann.Demuxer) error {
		return dobermann_gen.RegisterPlaylistService(ctx, registrar, gwMux, registry, demuxer, playlistHandler)
	}); err != nil {
		log.Fatalf("Failed to register PlaylistService: %v", err)
	}

	// Create and register EventService via Dobermann with decoupled CQRS handlers
	eventHandler := eventhandler.NewHandler(tb, eventRepo)
	delayedScheduler.RegisterHandler("event:auto_advance", eventHandler.HandleAutoAdvance)
	if err := dobServer.RegisterService(ctx, func(ctx context.Context, registrar grpc.ServiceRegistrar, gwMux *runtime.ServeMux, registry *dobermann.SessionRegistry, demuxer *dobermann.Demuxer) error {
		return dobermann_gen.RegisterEventService(ctx, registrar, gwMux, registry, demuxer, eventHandler)
	}); err != nil {
		log.Fatalf("Failed to register EventService: %v", err)
	}

	// Create and register DelegationService via Dobermann with decoupled CQRS handlers
	delegationHandler := delegationhandler.NewHandler(tb, delegationRepo)
	if err := dobServer.RegisterService(ctx, func(ctx context.Context, registrar grpc.ServiceRegistrar, gwMux *runtime.ServeMux, registry *dobermann.SessionRegistry, demuxer *dobermann.Demuxer) error {
		return dobermann_gen.RegisterDelegationService(ctx, registrar, gwMux, registry, demuxer, delegationHandler)
	}); err != nil {
		log.Fatalf("Failed to register DelegationService: %v", err)
	}

	// Create and register UserService via Dobermann with decoupled CQRS handlers
	userHandler := userhandler.NewHandler(tb, userRepo)
	if err := dobServer.RegisterService(ctx, func(ctx context.Context, registrar grpc.ServiceRegistrar, gwMux *runtime.ServeMux, registry *dobermann.SessionRegistry, demuxer *dobermann.Demuxer) error {
		return dobermann_gen.RegisterUserService(ctx, registrar, gwMux, registry, demuxer, userHandler)
	}); err != nil {
		log.Fatalf("Failed to register UserService: %v", err)
	}

	// Create and register AuthService (verification, oauth, password reset)
	authServer := authhandler.NewServer(authCmds)
	if err := dobServer.RegisterService(ctx, func(ctx context.Context, registrar grpc.ServiceRegistrar, gwMux *runtime.ServeMux, registry *dobermann.SessionRegistry, demuxer *dobermann.Demuxer) error {
		pb.RegisterAuthServiceServer(registrar, authServer)
		return pb.RegisterAuthServiceHandlerServer(ctx, gwMux, authServer)
	}); err != nil {
		log.Fatalf("Failed to register AuthService: %v", err)
	}

	go func() {
		log.Printf("gRPC server listening on %s", grpcAddr)
		if err := dobServer.GRPCServer().Serve(lis); err != nil {
			log.Fatalf("failed to serve gRPC: %v", err)
		}
	}()

	// 3. Create top-level HTTP router to combine WebSocket, Gateway, OpenAPI docs, and media
	topMux := http.NewServeMux()
	topMux.HandleFunc("/healthz", func(w http.ResponseWriter, r *http.Request) {
		w.Header().Set("Content-Type", "application/json")
		w.WriteHeader(http.StatusOK)
		fmt.Fprintf(w, `{"status":"UP","node":"%s"}`+"\n", serverID)
	})
	topMux.Handle("/api/patch", dobServer.PatchHandler())
	topMux.Handle("/ws", dobServer.Demuxer()) // Dobermann WebSocket demuxer
	// Swagger UI + OpenAPI spec generated by buf from proto files:
	topMux.Handle("/docs/", http.StripPrefix("/docs", apidocs.Handler()))
	// Serves files from RustFS S3 object storage directly under /media/<storage_key> and /images/<storage_key>
	topMux.Handle("/media/", mediaStore.Handler())
	topMux.Handle("/images/", http.StripPrefix("/images", http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		r.URL.Path = "/media" + r.URL.Path
		mediaStore.Handler().ServeHTTP(w, r)
	})))
	// Rebond OAuth : les providers redirigent ici, la page renvoie le code vers
	// le schema de l'app (voir internal/auth/oauth/callback.go).
	oauthCallback, err := oauth.NewCallbackHandler(config.Getenv("APP_OAUTH_APP_CALLBACK", "musicroom://oauth"))
	if err != nil {
		log.Fatalf("OAuth callback: %v", err)
	}
	topMux.Handle(oauth.CallbackPath, oauthCallback)

	// Testing API routes for test suites and dev tooling (guarded by non-production env)
	if config.Getenv("APP_ENV", "development") != "production" {
		storageDir := config.Getenv("APP_IMAGE_STORAGE_DIR", "data/images")
		testHandler := testinghandler.NewHandler(
			pool,
			fgaConfig,
			tupleOutbox,
			userRepo,
			sessionRepo,
			tokenGen,
			storageDir,
			mediaStore,
			eventHandler.HandleAutoAdvance,
		)
		topMux.Handle("/api/testing/", http.StripPrefix("/api/testing", testHandler))
		log.Println("[Testing API] Mounted /api/testing/ routes in development mode.")
	}

	topMux.Handle("/", dobServer.GatewayMux()) // gRPC-Gateway REST routes

	nodeWrapper := http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		w.Header().Set("X-Server-Node", serverID)
		w.Header().Set("X-Server-Version", "1.0.0")
		w.Header().Set("X-Server-Schema-Version", "1")
		topMux.ServeHTTP(w, r)
	})

	log.Printf("[%s] HTTP Gateway and WebSocket server listening on %s", serverID, httpAddr)
	if err := http.ListenAndServe(httpAddr, nodeWrapper); err != nil {
		log.Fatalf("failed to serve HTTP: %v", err)
	}
}

// buildMailer choisit l'implementation selon APP_MAILER.
// "log" par defaut : aucune config requise pour lancer le projet.
func buildMailer() mailer.Mailer {
	if config.Getenv("APP_MAILER", "log") != "smtp" {
		log.Println("Mailer: log (les emails sont ecrits dans les logs)")
		return mailer.NewLogMailer()
	}

	m, err := mailer.NewSMTPMailer(mailer.SMTPConfig{
		Host:     config.Getenv("APP_SMTP_HOST", ""),
		Port:     config.Getenv("APP_SMTP_PORT", 587),
		Username: config.Getenv("APP_SMTP_USERNAME", ""),
		Password: config.Getenv("APP_SMTP_PASSWORD", ""),
		From:     config.Getenv("APP_SMTP_FROM", ""),
	})
	if err != nil {
		// smtp demande mais config incomplete : on refuse de demarrer plutot
		// que de retomber silencieusement sur les logs.
		log.Fatalf("APP_MAILER=smtp mais la config est incomplete: %v", err)
	}

	log.Println("Mailer: smtp")
	return m
}

// buildOAuthRegistry n'enregistre que les providers configures.
// un constructeur renvoie nil sans identifiants : on l'ecarte plutot que
// d'echouer au premier appel.
func buildOAuthRegistry() oauth.Registry {
	var configured []oauth.Provider

	if p := oauth.NewGoogleProvider(
		config.Getenv("APP_OAUTH_GOOGLE_CLIENT_ID", ""),
		config.Getenv("APP_OAUTH_GOOGLE_CLIENT_SECRET", ""),
	); p != nil {
		configured = append(configured, p)
	}

	if p := oauth.NewFacebookProvider(
		config.Getenv("APP_OAUTH_FACEBOOK_CLIENT_ID", ""),
		config.Getenv("APP_OAUTH_FACEBOOK_CLIENT_SECRET", ""),
	); p != nil {
		configured = append(configured, p)
	}

	if p := oauth.NewIntra42Provider(
		config.Getenv("APP_OAUTH_INTRA42_CLIENT_ID", ""),
		config.Getenv("APP_OAUTH_INTRA42_CLIENT_SECRET", ""),
	); p != nil {
		configured = append(configured, p)
	}

	names := make([]string, 0, len(configured))
	for _, p := range configured {
		names = append(names, p.Name())
	}
	log.Printf("OAuth providers: %v", names)

	return oauth.NewRegistry(configured...)
}

// activityHeaderMatcher forwards the three V.6 activity-log headers as gRPC
// metadata, on top of grpc-gateway's own defaults (Authorization and the
// other IANA-permanent headers, still handled by DefaultHeaderMatcher).
func activityHeaderMatcher(key string) (string, bool) {
	switch strings.ToLower(key) {
	case "x-platform", "x-device-model", "x-app-version":
		return strings.ToLower(key), true
	default:
		return runtime.DefaultHeaderMatcher(key)
	}
}

func loadDotenv() {
	for _, path := range []string{".env", "../.env"} {
		if err := godotenv.Load(path); err == nil {
			log.Printf("Config chargee depuis %s", path)
			return
		}
	}
	log.Println("Pas de .env : variables d'environnement uniquement")
}
