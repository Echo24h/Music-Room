package user

import (
	"context"
	"errors"
	"fmt"
	"time"

	sqlc "example.com/music-app/db/sqlc"
	"example.com/music-app/internal/authz"
	"example.com/music-app/internal/authz/outbox"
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

// DB est ce dont ce repository a besoin : de quoi lire, écrire, et surtout
// ouvrir une transaction. *pgxpool.Pool le satisfait.
type DB interface {
	sqlc.DBTX
	Begin(ctx context.Context) (pgx.Tx, error)
}

// Repository écrit et lit la table users.
//
// Deux handles sur la même base, pour deux besoins distincts : q pour les
// requêtes isolées (comme les autres repositories du projet), db pour celles
// qui doivent ouvrir une transaction — Create en a besoin, parce que la ligne
// et son intention de synchronisation doivent être atomiques (voir outbox).
type Repository struct {
	db     DB
	q      *sqlc.Queries
	outbox *outbox.Outbox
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

// OAuthIdentity : ce qu'un provider dit d'un utilisateur.
type OAuthIdentity struct {
	Provider       string
	ProviderUserID string
	Email          string
	DisplayName    string
	EmailVerified  bool
}

var ErrIdentityAlreadyLinked = errors.New("identity already linked to another account")

func NewRepository(db DB, ob *outbox.Outbox) *Repository {
	return &Repository{db: db, q: sqlc.New(db), outbox: ob}
}

// Create crée un compte : la ligne users, son user_profiles, et l'intention
// d'écrire les tuples OpenFGA correspondants — le tout dans une seule
// transaction. passwordHash est déjà hashé par l'appelant : ce fichier ne fait
// pas de crypto.
//
// La transaction est ici et non dans le service parce que c'est elle qui porte
// la garantie : les tuples doivent être atomiques avec la ligne qu'ils
// décrivent, donc celui qui ouvre la transaction est aussi celui qui met la
// demande de synchronisation dedans (voir le package outbox).
//
// Deux choses qui n'existaient pas avant, et qui ne sont pas des détails :
//
//   - La ligne user_profiles. Sans elle, les valeurs par défaut de visibilité
//     choisies dans le schéma ne s'appliquaient à personne — la ligne sur
//     laquelle elles portent n'était jamais créée, et GetUserProfile ne
//     renvoyait rien pour n'importe quel compte.
//   - Les tuples du nouvel utilisateur. account_owner et anyone sont des
//     relations directes dans le modèle : sans elles, l'utilisateur ne peut pas
//     modifier son propre profil et reste invisible pour tous les autres.
func (r *Repository) Create(ctx context.Context, displayName, email, passwordHash string) (User, error) {
	tx, err := r.db.Begin(ctx)
	if err != nil {
		return User{}, fmt.Errorf("ouverture de transaction : %w", err)
	}
	// Sans effet après un Commit réussi ; couvre tous les retours en erreur
	// au-dessus sans un defer par branche.
	defer func() { _ = tx.Rollback(ctx) }()

	queries := sqlc.New(tx)

	row, err := queries.CreateUser(ctx, sqlc.CreateUserParams{
		DisplayName:  displayName,
		Email:        email,
		PasswordHash: pgtype.Text{String: passwordHash, Valid: true},
	})
	if err != nil {
		return User{}, translateError(err)
	}

	profile, err := queries.CreateUserProfile(ctx, row.ID)
	if err != nil {
		return User{}, fmt.Errorf("création du profil : %w", err)
	}

	publicID := row.PublicID.String()
	change := authz.NewUser(publicID, visibilityOf(profile))

	pending, err := r.outbox.Enqueue(ctx, tx, change)
	if err != nil {
		return User{}, err
	}

	if err := tx.Commit(ctx); err != nil {
		return User{}, fmt.Errorf("commit : %w", err)
	}

	// Après le commit, donc sur le pool et plus sur la transaction. Synchrone :
	// le graphe de permissions doit être à jour quand la réponse part, sinon la
	// première requête authentifiée du nouveau compte peut être refusée. Ne
	// renvoie pas d'erreur — l'intention est déjà durable, le worker reprendra.
	r.outbox.Deliver(ctx, r.db, pending)

	return User{
		PublicID:    publicID,
		DisplayName: row.DisplayName,
		Email:       row.Email,
	}, nil
}

// visibilityOf lit les scopes sur la ligne plutôt que de redire les valeurs par
// défaut du schéma. C'est volontaire : changer une valeur par défaut dans la
// migration ne doit pas pouvoir désaccorder silencieusement le graphe.
func visibilityOf(profile sqlc.UserProfile) map[authz.VisibilityField]authz.Scope {
	return map[authz.VisibilityField]authz.Scope{
		authz.FieldFirstName:   authz.Scope(profile.FirstNameVisibility),
		authz.FieldLastName:    authz.Scope(profile.LastNameVisibility),
		authz.FieldBio:         authz.Scope(profile.BioVisibility),
		authz.FieldBirthDate:   authz.Scope(profile.BirthDateVisibility),
		authz.FieldLocation:    authz.Scope(profile.LocationVisibility),
		authz.FieldPhone:       authz.Scope(profile.PhoneVisibility),
		authz.FieldPreferences: authz.Scope(profile.PreferencesVisibility),
	}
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

// FindByProviderIdentity : cette identite provider est-elle deja connue ?
func (r *Repository) FindByProviderIdentity(ctx context.Context, provider, providerUserID string) (Credentials, error) {
	row, err := r.q.GetUserByProviderIdentity(ctx, sqlc.GetUserByProviderIdentityParams{
		Provider:       sqlc.OauthProvider(provider),
		ProviderUserID: providerUserID,
	})
	if err != nil {
		if errors.Is(err, pgx.ErrNoRows) {
			return Credentials{}, ErrNotFound
		}
		return Credentials{}, err
	}

	return Credentials{
		ID:          row.ID,
		PublicID:    row.PublicID.String(),
		DisplayName: row.DisplayName,
		Email:       row.Email,
		Status:      string(row.Status),
	}, nil
}

// CreateFromOAuth cree un compte sans mot de passe.
// emailVerified vient du provider : Google et 42 verifient l'adresse, donc
// pas de mail de confirmation a envoyer.
func (r *Repository) CreateFromOAuth(ctx context.Context, displayName, email string, emailVerified bool) (Credentials, error) {
	var verifiedAt pgtype.Timestamptz
	if emailVerified {
		verifiedAt = pgtype.Timestamptz{Time: time.Now(), Valid: true}
	}

	row, err := r.q.CreateOAuthUser(ctx, sqlc.CreateOAuthUserParams{
		DisplayName:     displayName,
		Email:           email,
		EmailVerifiedAt: verifiedAt,
	})
	if err != nil {
		return Credentials{}, translateError(err)
	}

	return Credentials{
		ID:          row.ID,
		PublicID:    row.PublicID.String(),
		DisplayName: row.DisplayName,
		Email:       row.Email,
		Status:      string(row.Status),
	}, nil
}

// LinkOAuthIdentity rattache une identite provider a un compte.
// 23505 sur l'une des deux contraintes uniques = identite deja liee ailleurs.
func (r *Repository) LinkOAuthIdentity(ctx context.Context, userID int64, provider, providerUserID, providerEmail string) error {
	_, err := r.q.LinkOAuthAccount(ctx, sqlc.LinkOAuthAccountParams{
		UserID:         userID,
		Provider:       sqlc.OauthProvider(provider),
		ProviderUserID: providerUserID,
		ProviderEmail:  pgtype.Text{String: providerEmail, Valid: providerEmail != ""},
	})

	var pgErr *pgconn.PgError
	if errors.As(err, &pgErr) && pgErr.Code == "23505" {
		return ErrIdentityAlreadyLinked
	}
	return err
}
