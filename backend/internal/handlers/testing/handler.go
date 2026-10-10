package testing

import (
	"context"
	"crypto/rand"
	"encoding/hex"
	"encoding/json"
	"fmt"
	"net/http"
	"strconv"
	"time"

	sqlc "example.com/music-app/db/sqlc"
	"example.com/music-app/internal/authz"
	"example.com/music-app/internal/authz/outbox"
	"example.com/music-app/internal/infra/media"
	"example.com/music-app/internal/repositories"
	"example.com/music-app/internal/security"
	"example.com/music-app/internal/seed"
	"github.com/jackc/pgx/v5/pgtype"
	"github.com/jackc/pgx/v5/pgxpool"
)

// AutoAdvanceFunc triggers event auto advancement.
type AutoAdvanceFunc func(ctx context.Context, itemID string) error

// Handler provides internal HTTP routes for developer and testing workflows.
type Handler struct {
	pool          *pgxpool.Pool
	fgaConfig     authz.Config
	outbox        *outbox.Outbox
	userRepo      *repositories.UserRepository
	sessionRepo   *repositories.SessionRepository
	tokenGen      security.SessionTokenGenerator
	storageDir    string
	mediaStore    *media.Store
	onAutoAdvance AutoAdvanceFunc
}

// NewHandler constructs a new internal testing HTTP handler.
func NewHandler(
	pool *pgxpool.Pool,
	fgaConfig authz.Config,
	outbox *outbox.Outbox,
	userRepo *repositories.UserRepository,
	sessionRepo *repositories.SessionRepository,
	tokenGen security.SessionTokenGenerator,
	storageDir string,
	mediaStore *media.Store,
	onAutoAdvance AutoAdvanceFunc,
) *Handler {
	return &Handler{
		pool:          pool,
		fgaConfig:     fgaConfig,
		outbox:        outbox,
		userRepo:      userRepo,
		sessionRepo:   sessionRepo,
		tokenGen:      tokenGen,
		storageDir:    storageDir,
		mediaStore:    mediaStore,
		onAutoAdvance: onAutoAdvance,
	}
}

func (h *Handler) ServeHTTP(w http.ResponseWriter, r *http.Request) {
	w.Header().Set("Content-Type", "application/json")
	switch r.URL.Path {
	case "/users", "/users/":
		if r.Method != http.MethodPost {
			http.Error(w, `{"error":"method not allowed"}`, http.StatusMethodNotAllowed)
			return
		}
		h.handleCreateUser(w, r)
	case "/friends", "/friends/":
		if r.Method != http.MethodPost {
			http.Error(w, `{"error":"method not allowed"}`, http.StatusMethodNotAllowed)
			return
		}
		h.handleCreateFriendship(w, r)
	case "/reset", "/reset/":
		if r.Method != http.MethodPost {
			http.Error(w, `{"error":"method not allowed"}`, http.StatusMethodNotAllowed)
			return
		}
		h.handleReset(w, r)
	case "/advance_event", "/advance_event/":
		if r.Method != http.MethodPost {
			http.Error(w, `{"error":"method not allowed"}`, http.StatusMethodNotAllowed)
			return
		}
		h.handleAdvanceEvent(w, r)
	case "/outbox/status", "/outbox/status/":
		if r.Method != http.MethodGet {
			http.Error(w, `{"error":"method not allowed"}`, http.StatusMethodNotAllowed)
			return
		}
		h.handleOutboxStatus(w, r)
	default:
		http.NotFound(w, r)
	}
}

type CreateUserRequest struct {
	DisplayName string `json:"display_name"`
	Email       string `json:"email"`
	Password    string `json:"password"`
}

type CreateUserResponse struct {
	UserID       int64  `json:"user_id"`
	PublicID     string `json:"public_id"`
	DisplayName  string `json:"display_name"`
	Email        string `json:"email"`
	SessionToken string `json:"session_token"`
}

func (h *Handler) handleCreateUser(w http.ResponseWriter, r *http.Request) {
	var req CreateUserRequest
	_ = json.NewDecoder(r.Body).Decode(&req)

	if req.DisplayName == "" {
		b := make([]byte, 4)
		_, _ = rand.Read(b)
		req.DisplayName = fmt.Sprintf("test-%s", hex.EncodeToString(b))
	}
	if req.Email == "" {
		req.Email = fmt.Sprintf("%s@example.test", req.DisplayName)
	}
	if req.Password == "" {
		req.Password = "password123"
	}

	ctx := r.Context()
	hasher := security.NewArgon2Hasher()
	pwHash, err := hasher.Hash(req.Password)
	if err != nil {
		http.Error(w, fmt.Sprintf(`{"error":"failed to hash password: %v"}`, err), http.StatusInternalServerError)
		return
	}

	created, err := h.userRepo.Create(ctx, req.DisplayName, req.Email, pwHash)
	if err != nil {
		http.Error(w, fmt.Sprintf(`{"error":"failed to create user: %v"}`, err), http.StatusInternalServerError)
		return
	}

	token, hash, err := h.tokenGen.NewSessionToken()
	if err != nil {
		http.Error(w, fmt.Sprintf(`{"error":"failed to generate token: %v"}`, err), http.StatusInternalServerError)
		return
	}

	expiresAt := time.Now().Add(30 * 24 * time.Hour)
	if _, err := h.sessionRepo.Create(ctx, created.ID, hash, expiresAt); err != nil {
		http.Error(w, fmt.Sprintf(`{"error":"failed to create session: %v"}`, err), http.StatusInternalServerError)
		return
	}

	w.WriteHeader(http.StatusCreated)
	_ = json.NewEncoder(w).Encode(CreateUserResponse{
		UserID:       created.ID,
		PublicID:     created.PublicID,
		DisplayName:  created.DisplayName,
		Email:        created.Email,
		SessionToken: token,
	})
}

type CreateFriendshipRequest struct {
	UserID   int64 `json:"user_id"`
	FriendID int64 `json:"friend_id"`
}

func (h *Handler) handleCreateFriendship(w http.ResponseWriter, r *http.Request) {
	var req CreateFriendshipRequest
	if err := json.NewDecoder(r.Body).Decode(&req); err != nil || req.UserID <= 0 || req.FriendID <= 0 {
		http.Error(w, `{"error":"user_id and friend_id are required"}`, http.StatusBadRequest)
		return
	}

	ctx := r.Context()
	tx, err := h.pool.Begin(ctx)
	if err != nil {
		http.Error(w, fmt.Sprintf(`{"error":"failed to begin tx: %v"}`, err), http.StatusInternalServerError)
		return
	}
	defer tx.Rollback(ctx)
	q := sqlc.New(tx)

	u1, err := q.GetUserByID(ctx, req.UserID)
	if err != nil {
		http.Error(w, `{"error":"user not found"}`, http.StatusNotFound)
		return
	}
	u2, err := q.GetUserByID(ctx, req.FriendID)
	if err != nil {
		http.Error(w, `{"error":"friend user not found"}`, http.StatusNotFound)
		return
	}

	_, err = q.CreateFriendship(ctx, sqlc.CreateFriendshipParams{
		UserID:    req.UserID,
		FriendID:  req.FriendID,
		RequestID: pgtype.Int8{Valid: false},
	})
	if err != nil {
		http.Error(w, fmt.Sprintf(`{"error":"failed to create friendship: %v"}`, err), http.StatusInternalServerError)
		return
	}

	// Enqueue bidirectional OpenFGA friend tuples
	tuples := authz.Friendship(u1.PublicID.String(), u2.PublicID.String())
	if _, err := h.outbox.Enqueue(ctx, tx, tuples); err != nil {
		http.Error(w, fmt.Sprintf(`{"error":"failed to enqueue friendship tuples: %v"}`, err), http.StatusInternalServerError)
		return
	}

	if err := tx.Commit(ctx); err != nil {
		http.Error(w, fmt.Sprintf(`{"error":"failed to commit: %v"}`, err), http.StatusInternalServerError)
		return
	}

	_ = json.NewEncoder(w).Encode(map[string]string{"status": "ok"})
}

type ResetRequest struct {
	Reseed bool `json:"reseed"`
}

func (h *Handler) handleReset(w http.ResponseWriter, r *http.Request) {
	var req ResetRequest
	_ = json.NewDecoder(r.Body).Decode(&req)

	ctx := r.Context()
	if err := seed.Wipe(ctx, h.pool, h.fgaConfig, h.storageDir); err != nil {
		http.Error(w, fmt.Sprintf(`{"error":"wipe failed: %v"}`, err), http.StatusInternalServerError)
		return
	}

	if req.Reseed {
		_, err := seed.Run(ctx, seed.Config{
			Pool:       h.pool,
			FGA:        h.fgaConfig,
			MediaStore: h.mediaStore,
			StorageDir: h.storageDir,
			Offline:    true,
		})
		if err != nil {
			http.Error(w, fmt.Sprintf(`{"error":"reseed failed: %v"}`, err), http.StatusInternalServerError)
			return
		}
	}

	_ = json.NewEncoder(w).Encode(map[string]any{
		"status":   "reset",
		"reseeded": req.Reseed,
	})
}

type AdvanceEventRequest struct {
	EventID int64 `json:"event_id"`
}

func (h *Handler) handleAdvanceEvent(w http.ResponseWriter, r *http.Request) {
	var req AdvanceEventRequest
	if err := json.NewDecoder(r.Body).Decode(&req); err != nil || req.EventID <= 0 {
		http.Error(w, `{"error":"event_id is required"}`, http.StatusBadRequest)
		return
	}

	ctx := r.Context()
	if h.onAutoAdvance == nil {
		http.Error(w, `{"error":"advance handler not configured"}`, http.StatusNotImplemented)
		return
	}

	if err := h.onAutoAdvance(ctx, strconv.FormatInt(req.EventID, 10)); err != nil {
		http.Error(w, fmt.Sprintf(`{"error":"failed to advance event: %v"}`, err), http.StatusInternalServerError)
		return
	}

	_ = json.NewEncoder(w).Encode(map[string]any{
		"status":   "advanced",
		"event_id": req.EventID,
	})
}

func (h *Handler) handleOutboxStatus(w http.ResponseWriter, r *http.Request) {
	ctx := r.Context()
	stats, err := sqlc.New(h.pool).CountPendingTupleChanges(ctx)
	if err != nil {
		http.Error(w, fmt.Sprintf(`{"error":"failed to query outbox: %v"}`, err), http.StatusInternalServerError)
		return
	}
	_ = json.NewEncoder(w).Encode(map[string]any{
		"pending_count":      stats.Total,
		"failed_count":       stats.Failed,
		"oldest_age_seconds": stats.OldestAgeSeconds,
	})
}
