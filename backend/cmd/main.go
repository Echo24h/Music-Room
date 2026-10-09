package main

import (
	"context"
	"database/sql"
	"fmt"
	"log"
	"net"
	"time"

	dobermann_gen "example.com/music-app/gen/dobermann_gen"
	"github.com/joho/godotenv"
	"google.golang.org/grpc"
	"google.golang.org/grpc/reflection" // For debugging with grpcurl

	"github.com/jackc/pgx/v5/pgxpool"
	_ "github.com/jackc/pgx/v5/stdlib"
	"github.com/pressly/goose/v3"

	// 1. Import your root db package (holds MigrationsFS)
	"example.com/music-app/db"

	// 2. Import your sqlc package under an alias like 'sqlc' instead of 'db'
	"example.com/music-app/internal/config"
	infraredis "example.com/music-app/internal/infra/redis"
	"example.com/music-app/internal/ingest"
	"example.com/music-app/internal/loginattempt"
	"example.com/music-app/internal/mailer"
	"example.com/music-app/internal/media"
	"example.com/music-app/internal/session"
	"example.com/music-app/internal/token"

	"net/http"

	"example.com/music-app/internal/delegation"
	"example.com/music-app/internal/event"
	"example.com/music-app/internal/eventstream"
	"example.com/music-app/internal/music_provider"
	"example.com/music-app/internal/patch"
	"example.com/music-app/internal/playlist"
	"example.com/music-app/internal/services"
	"example.com/music-app/internal/transport"
	dobermann "github.com/TomWeimer/Dobermann"
	"github.com/grpc-ecosystem/grpc-gateway/v2/runtime"

	// 3. Import your register package for the AuthServer
	"example.com/music-app/internal/auth/authn"
	"example.com/music-app/internal/auth/emailverif"
	"example.com/music-app/internal/auth/login"
	"example.com/music-app/internal/auth/logout"
	"example.com/music-app/internal/auth/oauth"
	"example.com/music-app/internal/auth/onetimecode"
	"example.com/music-app/internal/auth/passwordreset"
	"example.com/music-app/internal/auth/register"
	"example.com/music-app/internal/authz"
	"example.com/music-app/internal/authz/outbox"
	"example.com/music-app/internal/interceptor"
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

	if config.Getenv("APP_RUN_INGESTION", "true") == "true" {
		if err := ingest.NewIngestionService(pool).Run(ctx); err != nil {
			log.Printf("[Ingest] Ingestion warning: %v", err)
		}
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

	sessionRepo := session.NewRepository(pool)
	tokenGen := security.NewSessionTokenGenerator()
	sessionTTLDays := config.Getenv("APP_SESSION_TTL_DAYS", 30)
	loginAttemptRepo := loginattempt.NewRepository(pool)
	loginSvc := login.NewService(userRepo, sessionRepo, hasher, tokenGen, loginAttemptRepo,
		time.Duration(sessionTTLDays)*24*time.Hour)
	logoutSvc := logout.NewService(sessionRepo, tokenGen)
	tokenRepo := token.NewRepository(pool)
	codeTTLMinutes := config.Getenv("APP_EMAIL_CODE_TTL_MINUTES", 15)
	codeMaxAttempts := config.Getenv("APP_CODE_MAX_ATTEMPTS", onetimecode.DefaultMaxAttempts)
	codes := onetimecode.NewService(tokenRepo, tokenGen,
		time.Duration(codeTTLMinutes)*time.Minute, codeMaxAttempts)
	mail := buildMailer()
	emailVerifSvc := emailverif.NewService(codes, tokenRepo, mail)
	oauthSvc := oauth.NewService(
		buildOAuthRegistry(),
		userRepo, sessionRepo, tokenGen,
		time.Duration(sessionTTLDays)*24*time.Hour,
	)
	passwordResetSvc := passwordreset.NewService(userRepo, codes, hasher, mail, minPasswordLen)

	authProvider := services.NewDobermannAuthProvider(
		registerSvc,
		loginSvc,
		logoutSvc,
		emailVerifSvc,
		oauthSvc,
		passwordResetSvc,
	)

	sessionIdleDays := config.Getenv("APP_SESSION_IDLE_DAYS", 7)
	authenticator := authn.NewAuthenticator(sessionRepo, tokenGen,
		time.Duration(sessionIdleDays)*24*time.Hour)
	permissions := interceptor.New(authenticator, fgaClient, interceptor.NewResolver(pool))

	serverID := config.Getenv("APP_SERVER_ID", "music-room-node-1")
	redisInfra, err := infraredis.NewClient(ctx, infraredis.DefaultConfig(redisAddr, redisDB))
	if err != nil {
		log.Fatalf("Redis initialization failed: %v", err)
	}
	defer redisInfra.Close()

	delayedScheduler := infraredis.NewDelayedScheduler(redisInfra)
	sessionStore := session.NewRedisSessionStore(redisInfra.Raw())
	eventBus := infraredis.NewRedisEventBus(redisInfra)

	eventStreamer := eventstream.NewStreamer(redisInfra.Raw(), pool, "events:stream")

	patchProvider := patch.NewDatabasePatchProvider(pool, fgaClient)

	dobServer := dobermann.New(
		eventBus,
		dobermann.WithSessionStore(sessionStore, serverID),
		dobermann.WithAuthProvider(authProvider),
		dobermann.WithAuthorizer(permissions),
		dobermann.WithEventStreamer(eventStreamer),
		dobermann.WithPatchProvider(patchProvider),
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
	if err := dobServer.RegisterService(ctx, func(ctx context.Context, registrar grpc.ServiceRegistrar, gwMux *runtime.ServeMux, registry *dobermann.SessionRegistry, demuxer *dobermann.Demuxer) error {
		return dobermann_gen.RegisterMusicProviderService(ctx, registrar, gwMux, registry, demuxer, music_provider.NewService(deezerClient))
	}); err != nil {
		log.Fatalf("Failed to register MusicProviderService: %v", err)
	}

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

	// Un repository par service qui écrit des permissions : c'est lui qui ouvre
	// la transaction, donc c'est lui qui porte l'outbox. Voir
	// docs/authz-sync-guide.md -- passer le pool à Enqueue au lieu de la
	// transaction compile et vide le pattern de sa garantie.
	playlistRepo := playlist.NewRepository(pool, tupleOutbox)
	eventRepo := event.NewRepository(pool, tupleOutbox)
	delegationRepo := delegation.NewRepository(pool, tupleOutbox)

	// Create and register PlaylistService
	playlistSvc := playlist.NewService(pool, playlistRepo, deezerClient, mediaClient, mediaStore)
	playlistSvc.SetStreamer(eventStreamer)
	if err := dobServer.RegisterService(ctx, func(ctx context.Context, registrar grpc.ServiceRegistrar, gwMux *runtime.ServeMux, registry *dobermann.SessionRegistry, demuxer *dobermann.Demuxer) error {
		return dobermann_gen.RegisterPlaylistService(ctx, registrar, gwMux, registry, demuxer, playlistSvc)
	}); err != nil {
		log.Fatalf("Failed to register PlaylistService: %v", err)
	}

	// Create and register EventService (Music Track Vote / live playlist)
	eventSvc := event.NewService(pool, eventRepo, deezerClient, delayedScheduler)
	delayedScheduler.RegisterHandler("event:auto_advance", eventSvc.HandleAutoAdvance)
	if err := dobServer.RegisterService(ctx, func(ctx context.Context, registrar grpc.ServiceRegistrar, gwMux *runtime.ServeMux, registry *dobermann.SessionRegistry, demuxer *dobermann.Demuxer) error {
		return dobermann_gen.RegisterEventService(ctx, registrar, gwMux, registry, demuxer, eventSvc)
	}); err != nil {
		log.Fatalf("Failed to register EventService: %v", err)
	}

	// Create and register DelegationService (Music Control Delegation)
	if err := dobServer.RegisterService(ctx, func(ctx context.Context, registrar grpc.ServiceRegistrar, gwMux *runtime.ServeMux, registry *dobermann.SessionRegistry, demuxer *dobermann.Demuxer) error {
		return dobermann_gen.RegisterDelegationService(ctx, registrar, gwMux, registry, demuxer, delegation.NewService(pool, delegationRepo))
	}); err != nil {
		log.Fatalf("Failed to register DelegationService: %v", err)
	}

	// Create and register UserService (profile, music preferences, friends, avatar)
	// Même userRepo que l'inscription : le profil, l'avatar et le graphe social
	// écrivent tous des tuples sur l'objet `user`.
	if err := dobServer.RegisterService(ctx, func(ctx context.Context, registrar grpc.ServiceRegistrar, gwMux *runtime.ServeMux, registry *dobermann.SessionRegistry, demuxer *dobermann.Demuxer) error {
		return dobermann_gen.RegisterUserService(ctx, registrar, gwMux, registry, demuxer, user.NewService(pool, userRepo, mediaClient, mediaStore))
	}); err != nil {
		log.Fatalf("Failed to register UserService: %v", err)
	}

	// Create and register AuthService (verification, oauth)
	if err := dobServer.RegisterService(ctx, func(ctx context.Context, registrar grpc.ServiceRegistrar, gwMux *runtime.ServeMux, registry *dobermann.SessionRegistry, demuxer *dobermann.Demuxer) error {
		return dobermann_gen.RegisterAuthService(ctx, registrar, gwMux, registry, demuxer, services.NewAuthServer(emailVerifSvc, oauthSvc))
	}); err != nil {
		log.Fatalf("Failed to register AuthService: %v", err)
	}

	go func() {
		log.Printf("gRPC server listening on %s", grpcAddr)
		if err := dobServer.GRPCServer().Serve(lis); err != nil {
			log.Fatalf("failed to serve gRPC: %v", err)
		}
	}()

	// 3. Create top-level HTTP router to combine WebSocket, Gateway, and media
	topMux := http.NewServeMux()
	topMux.HandleFunc("/healthz", func(w http.ResponseWriter, r *http.Request) {
		w.Header().Set("Content-Type", "application/json")
		w.WriteHeader(http.StatusOK)
		fmt.Fprintf(w, `{"status":"UP","node":"%s"}`+"\n", serverID)
	})
	topMux.Handle("/api/patch", dobServer.PatchHandler())
	topMux.Handle("/ws", dobServer.Demuxer()) // Dobermann WebSocket demuxer
	// Serves files from RustFS S3 object storage directly under /media/<storage_key>
	topMux.Handle("/media/", mediaStore.Handler())
	topMux.Handle("/", dobServer.GatewayMux()) // gRPC-Gateway REST routes

	schemaPipeline := transport.NewDefaultSchemaUpgradePipeline()
	httpHandler := schemaPipeline.Middleware(topMux)

	nodeWrapper := http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		w.Header().Set("X-Server-Node", serverID)
		httpHandler.ServeHTTP(w, r)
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

func loadDotenv() {
	for _, path := range []string{".env", "../.env"} {
		if err := godotenv.Load(path); err == nil {
			log.Printf("Config chargee depuis %s", path)
			return
		}
	}
	log.Println("Pas de .env : variables d'environnement uniquement")
}
