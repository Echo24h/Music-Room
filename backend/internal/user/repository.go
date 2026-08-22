package user

import (
	"context"
	"errors"

	sqlc "example.com/music-app/db/sqlc"
	"github.com/jackc/pgx/v5"
	"github.com/jackc/pgx/v5/pgconn"
	"github.com/jackc/pgx/v5/pgtype"
)

// User est la représentation métier d'un compte : des types Go simples,
// sans rien qui vienne de pgx ou de sqlc.
type User struct {
	PublicID    string
	DisplayName string
	Email       string
}

// Repository écrit et lit la table users.
type Repository struct {
	q *sqlc.Queries
}

// Credentials est ce que le login a besoin de savoir. Un type distinct de User
// parce qu'il porte le hash du mot de passe : rien de tout ça ne doit finir
// dans une réponse API.
type Credentials struct {
	ID           int64
	PublicID     string
	DisplayName  string
	Email        string
	PasswordHash string
	HasPassword  bool
	Status       string
}

var (
	ErrEmailTaken       = errors.New("email already taken")
	ErrDisplayNameTaken = errors.New("display name already taken")
	ErrNotFound         = errors.New("user not found")
)

func NewRepository(db sqlc.DBTX) *Repository {
	return &Repository{q: sqlc.New(db)}
}

// Create insère un nouvel utilisateur et renvoie la ligne créée.
// passwordHash est déjà hashé par l'appelant : ce fichier ne fait pas de crypto.
func (r *Repository) Create(ctx context.Context, displayName, email, passwordHash string) (User, error) {
	row, err := r.q.CreateUser(ctx, sqlc.CreateUserParams{
		DisplayName:  displayName,
		Email:        email,
		PasswordHash: pgtype.Text{String: passwordHash, Valid: true},
	})
	if err != nil {
		return User{}, translateError(err)
	}

	return User{
		PublicID:    row.PublicID.String(),
		DisplayName: row.DisplayName,
		Email:       row.Email,
	}, nil
}

// translateError examine l'erreur retournée par pgx et renvoie une erreur métier
// plus lisible. Si l'erreur n'est pas reconnue, elle est renvoyée telle quelle.
func translateError(err error) error {
	var pgErr *pgconn.PgError
	if errors.As(err, &pgErr) && pgErr.Code == "23505" {
		switch pgErr.ConstraintName {
		case "users_email_key":
			return ErrEmailTaken
		case "users_display_name_key":
			return ErrDisplayNameTaken
		}
	}
	return err
}

// FindCredentialsByEmail lit l'utilisateur pour une tentative de connexion.
func (r *Repository) FindCredentialsByEmail(ctx context.Context, email string) (Credentials, error) {
	row, err := r.q.GetUserByEmail(ctx, email)
	if err != nil {
		if errors.Is(err, pgx.ErrNoRows) {
			return Credentials{}, ErrNotFound
		}
		return Credentials{}, err
	}

	return Credentials{
		ID:           row.ID,
		PublicID:     row.PublicID.String(),
		DisplayName:  row.DisplayName,
		Email:        row.Email,
		PasswordHash: row.PasswordHash.String,
		HasPassword:  row.PasswordHash.Valid,
		Status:       string(row.Status),
	}, nil
}
