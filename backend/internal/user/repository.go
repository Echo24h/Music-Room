package user

import (
	"context"
	"errors"
	"fmt"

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
type Repository struct {
	db     DB
	outbox *outbox.Outbox
}

var (
	ErrEmailTaken       = errors.New("email already taken")
	ErrDisplayNameTaken = errors.New("display name already taken")
)

func NewRepository(db DB, ob *outbox.Outbox) *Repository {
	return &Repository{db: db, outbox: ob}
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
