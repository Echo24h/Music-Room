package repositories

import (
	"context"
	"errors"
	"fmt"
	"time"

	sqlc "example.com/music-app/db/sqlc"
	"example.com/music-app/internal/authz"
	"example.com/music-app/internal/authz/outbox"
	"example.com/music-app/internal/infra/media"
	"github.com/jackc/pgx/v5"
	"github.com/jackc/pgx/v5/pgconn"
	"github.com/jackc/pgx/v5/pgtype"
)

// User represents internal/domain user account details.
type User struct {
	ID          int64
	PublicID    string
	DisplayName string
	Email       string
}

type DB = outbox.DB

// UserRepository handles user, profile, and friendship persistence with OpenFGA tuples.
type UserRepository struct {
	db     DB
	q      *sqlc.Queries
	outbox *outbox.Outbox
}

// UserCredentials contains credentials required for authentication.
type UserCredentials struct {
	ID            int64
	PublicID      string
	DisplayName   string
	Email         string
	PasswordHash  string
	HasPassword   bool
	Status        string
	EmailVerified bool
}

type Credentials = UserCredentials

var (
	ErrEmailTaken            = errors.New("email already taken")
	ErrDisplayNameTaken      = errors.New("display name already taken")
	ErrUserNotFound          = errors.New("user not found")
	ErrNotFound              = ErrUserNotFound
	ErrIdentityAlreadyLinked = errors.New("identity already linked to another account")
	ErrProviderAlreadyLinked = errors.New("account already linked to this provider")
	ErrProviderNotLinked     = errors.New("provider not linked to this account")
	ErrLastLoginMethod       = errors.New("cannot remove the last login method")
)

// OAuthIdentity represents OAuth profile metadata from an external provider.
type OAuthIdentity struct {
	Provider       string
	ProviderUserID string
	Email          string
	DisplayName    string
	EmailVerified  bool
}

func NewUserRepository(db DB, ob *outbox.Outbox) *UserRepository {
	return &UserRepository{db: db, q: sqlc.New(db), outbox: ob}
}

// Create creates a new user, user profile, and queues initial OpenFGA tuples atomically.
func (r *UserRepository) Create(ctx context.Context, displayName, email, passwordHash string) (User, error) {
	return outbox.InTx(ctx, r.outbox, r.db,
		func(ctx context.Context, tx pgx.Tx) (User, []authz.Change, error) {
			queries := sqlc.New(tx)

			row, err := queries.CreateUser(ctx, sqlc.CreateUserParams{
				DisplayName:  displayName,
				Email:        email,
				PasswordHash: pgtype.Text{String: passwordHash, Valid: true},
			})
			if err != nil {
				return User{}, nil, translateUserError(err)
			}

			profile, err := queries.CreateUserProfile(ctx, row.ID)
			if err != nil {
				return User{}, nil, fmt.Errorf("profile creation: %w", err)
			}

			publicID := row.PublicID.String()
			change := authz.NewUser(publicID, visibilityOf(profile))

			return User{
				ID:          row.ID,
				PublicID:    publicID,
				DisplayName: row.DisplayName,
				Email:       row.Email,
			}, []authz.Change{change}, nil
		})
}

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

func translateUserError(err error) error {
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

// FindCredentialsByEmail fetches user credentials by email.
func (r *UserRepository) FindCredentialsByEmail(ctx context.Context, email string) (UserCredentials, error) {
	row, err := r.q.GetUserByEmail(ctx, email)
	if err != nil {
		if errors.Is(err, pgx.ErrNoRows) {
			return UserCredentials{}, ErrUserNotFound
		}
		return UserCredentials{}, err
	}

	return UserCredentials{
		ID:            row.ID,
		PublicID:      row.PublicID.String(),
		DisplayName:   row.DisplayName,
		Email:         row.Email,
		PasswordHash:  row.PasswordHash.String,
		HasPassword:   row.PasswordHash.Valid,
		Status:        string(row.Status),
		EmailVerified: row.EmailVerifiedAt.Valid,
	}, nil
}

// FindByProviderIdentity searches for an account with a linked OAuth identity.
func (r *UserRepository) FindByProviderIdentity(ctx context.Context, provider, providerUserID string) (UserCredentials, error) {
	row, err := r.q.GetUserByProviderIdentity(ctx, sqlc.GetUserByProviderIdentityParams{
		Provider:       sqlc.OauthProvider(provider),
		ProviderUserID: providerUserID,
	})
	if err != nil {
		if errors.Is(err, pgx.ErrNoRows) {
			return UserCredentials{}, ErrUserNotFound
		}
		return UserCredentials{}, err
	}

	return UserCredentials{
		ID:            row.ID,
		PublicID:      row.PublicID.String(),
		DisplayName:   row.DisplayName,
		Email:         row.Email,
		Status:        string(row.Status),
		EmailVerified: row.EmailVerifiedAt.Valid,
	}, nil
}

// CreateFromOAuth creates a new user account without a password.
func (r *UserRepository) CreateFromOAuth(ctx context.Context, displayName, email string, emailVerified bool) (UserCredentials, error) {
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
		return UserCredentials{}, translateUserError(err)
	}

	return UserCredentials{
		ID:            row.ID,
		PublicID:      row.PublicID.String(),
		DisplayName:   row.DisplayName,
		Email:         row.Email,
		Status:        string(row.Status),
		EmailVerified: row.EmailVerifiedAt.Valid,
	}, nil
}

// LinkOAuthIdentity links an external OAuth provider to an existing account.
func (r *UserRepository) LinkOAuthIdentity(ctx context.Context, userID int64, provider, providerUserID, providerEmail string) error {
	_, err := r.q.LinkOAuthAccount(ctx, sqlc.LinkOAuthAccountParams{
		UserID:         userID,
		Provider:       sqlc.OauthProvider(provider),
		ProviderUserID: providerUserID,
		ProviderEmail:  pgtype.Text{String: providerEmail, Valid: providerEmail != ""},
	})

	var pgErr *pgconn.PgError
	if errors.As(err, &pgErr) && pgErr.Code == "23505" {
		if pgErr.ConstraintName == "user_oauth_accounts_user_provider_key" {
			return ErrProviderAlreadyLinked
		}
		return ErrIdentityAlreadyLinked
	}
	return err
}

// UpdateProfile updates the profile and synchronizes visibility tuples.
func (r *UserRepository) UpdateProfile(ctx context.Context, params sqlc.UpsertUserProfileParams) (sqlc.UserProfile, error) {
	return outbox.InTx(ctx, r.outbox, r.db,
		func(ctx context.Context, tx pgx.Tx) (sqlc.UserProfile, []authz.Change, error) {
			queries := sqlc.New(tx)

			userPublicID, err := queries.GetUserPublicID(ctx, params.UserID)
			if err != nil {
				return sqlc.UserProfile{}, nil, err
			}
			profile, err := queries.UpsertUserProfile(ctx, params)
			if err != nil {
				return sqlc.UserProfile{}, nil, err
			}

			change := authz.ProfileVisibilityChange(userPublicID.String(), visibilityOf(profile))
			return profile, []authz.Change{change}, nil
		})
}

// AvatarUpload contains metadata for setting a user avatar.
type AvatarUpload struct {
	UserID                int64
	ContentType           string
	OriginalKey           string
	OriginalSize          int
	ThumbKey              string
	ThumbSize             int
	ThumbPixels           int
	PreviousAvatarImageID pgtype.Int8
}

// SetAvatar stores avatar images, links the user profile, and queues OpenFGA image tuples.
func (r *UserRepository) SetAvatar(ctx context.Context, upload AvatarUpload) ([]string, error) {
	return outbox.InTx(ctx, r.outbox, r.db,
		func(ctx context.Context, tx pgx.Tx) ([]string, []authz.Change, error) {
			queries := sqlc.New(tx)

			userPublicID, err := queries.GetUserPublicID(ctx, upload.UserID)
			if err != nil {
				return nil, nil, err
			}
			owner := userPublicID.String()

			original, err := queries.CreateImage(ctx, sqlc.CreateImageParams{
				OwnerUserID: upload.UserID,
				StorageKey:  upload.OriginalKey,
				ContentType: upload.ContentType,
				ByteSize:    pgtype.Int4{Int32: int32(upload.OriginalSize), Valid: true},
				Variant:     "original",
			})
			if err != nil {
				return nil, nil, err
			}
			thumb, err := queries.CreateImage(ctx, sqlc.CreateImageParams{
				OwnerUserID:   upload.UserID,
				StorageKey:    upload.ThumbKey,
				ContentType:   "image/png",
				Width:         pgtype.Int4{Int32: int32(upload.ThumbPixels), Valid: true},
				Height:        pgtype.Int4{Int32: int32(upload.ThumbPixels), Valid: true},
				ByteSize:      pgtype.Int4{Int32: int32(upload.ThumbSize), Valid: true},
				Variant:       "thumb",
				SourceImageID: pgtype.Int8{Int64: original.ID, Valid: true},
			})
			if err != nil {
				return nil, nil, err
			}

			if _, err := queries.UpsertUserProfile(ctx, sqlc.UpsertUserProfileParams{
				UserID:        upload.UserID,
				AvatarImageID: pgtype.Int8{Int64: thumb.ID, Valid: true},
			}); err != nil {
				return nil, nil, err
			}

			changes := media.NewImagePair(
				original, thumb, owner, authz.AvatarAttachment(), authz.OriginAvatarUpload,
			)
			staleFiles, staleChanges, err := media.DeleteImagePair(
				ctx, queries, upload.PreviousAvatarImageID, owner,
				authz.AvatarAttachment(), authz.OriginAvatarUpload,
			)
			if err != nil {
				return nil, nil, err
			}
			return staleFiles, append(changes, staleChanges...), nil
		})
}

// ClearAvatar removes avatar thumbnail link and deletes associated images.
func (r *UserRepository) ClearAvatar(ctx context.Context, userID int64, avatarImageID pgtype.Int8) ([]string, error) {
	return outbox.InTx(ctx, r.outbox, r.db,
		func(ctx context.Context, tx pgx.Tx) ([]string, []authz.Change, error) {
			if !avatarImageID.Valid {
				return nil, nil, nil
			}
			queries := sqlc.New(tx)

			userPublicID, err := queries.GetUserPublicID(ctx, userID)
			if err != nil {
				return nil, nil, err
			}
			if err := queries.ClearUserAvatar(ctx, userID); err != nil {
				return nil, nil, err
			}

			return media.DeleteImagePair(
				ctx, queries, avatarImageID, userPublicID.String(),
				authz.AvatarAttachment(), authz.OriginAvatarDelete,
			)
		})
}

// AcceptFriendRequest accepts a friendship request and records mutual OpenFGA friendship tuples.
func (r *UserRepository) AcceptFriendRequest(ctx context.Context, requestID, addresseeID int64) (sqlc.AcceptFriendRequestRow, error) {
	return outbox.InTx(ctx, r.outbox, r.db,
		func(ctx context.Context, tx pgx.Tx) (sqlc.AcceptFriendRequestRow, []authz.Change, error) {
			queries := sqlc.New(tx)

			accepted, err := queries.AcceptFriendRequest(ctx, sqlc.AcceptFriendRequestParams{
				ID: requestID, AddresseeID: addresseeID,
			})
			if err != nil {
				return sqlc.AcceptFriendRequestRow{}, nil, err
			}
			if _, err := queries.CreateFriendship(ctx, sqlc.CreateFriendshipParams{
				UserID:    accepted.RequesterID,
				FriendID:  accepted.AddresseeID,
				RequestID: pgtype.Int8{Int64: accepted.ID, Valid: true},
			}); err != nil {
				return sqlc.AcceptFriendRequestRow{}, nil, err
			}

			requester, err := queries.GetUserPublicID(ctx, accepted.RequesterID)
			if err != nil {
				return sqlc.AcceptFriendRequestRow{}, nil, err
			}
			addressee, err := queries.GetUserPublicID(ctx, accepted.AddresseeID)
			if err != nil {
				return sqlc.AcceptFriendRequestRow{}, nil, err
			}

			change := authz.Friendship(requester.String(), addressee.String())
			return accepted, []authz.Change{change}, nil
		})
}

// Block breaks friendship, cancels requests, blocks the user, and revokes mutual delegation licenses.
func (r *UserRepository) Block(ctx context.Context, blockerID, blockedID int64) error {
	_, err := outbox.InTx(ctx, r.outbox, r.db,
		func(ctx context.Context, tx pgx.Tx) (struct{}, []authz.Change, error) {
			queries := sqlc.New(tx)

			blocker, err := queries.GetUserPublicID(ctx, blockerID)
			if err != nil {
				return struct{}{}, nil, err
			}
			blocked, err := queries.GetUserPublicID(ctx, blockedID)
			if err != nil {
				return struct{}{}, nil, err
			}

			if err := queries.DeleteFriendship(ctx, sqlc.DeleteFriendshipParams{
				UserID: blockerID, OtherUserID: blockedID,
			}); err != nil {
				return struct{}{}, nil, err
			}
			if err := queries.CancelPendingFriendRequestsBetween(ctx, sqlc.CancelPendingFriendRequestsBetweenParams{
				UserID: blockerID, OtherUserID: blockedID,
			}); err != nil {
				return struct{}{}, nil, err
			}
			if err := queries.BlockUser(ctx, sqlc.BlockUserParams{
				BlockerID: blockerID, BlockedID: blockedID,
			}); err != nil {
				return struct{}{}, nil, err
			}

			revoked, err := queries.RevokeDeviceGrantsBetween(ctx, sqlc.RevokeDeviceGrantsBetweenParams{
				UserID: blockerID, OtherUserID: blockedID,
			})
			if err != nil {
				return struct{}{}, nil, err
			}

			changes := []authz.Change{authz.Block(blocker.String(), blocked.String())}
			for _, grant := range revoked {
				changes = append(changes, authz.RevokeDeviceControl(
					grant.DevicePublicID.String(),
					grant.GranteePublicID.String(),
					authz.OriginBlock,
				))
			}
			return struct{}{}, changes, nil
		})
	return err
}

// Unblock lifts an existing block.
func (r *UserRepository) Unblock(ctx context.Context, blockerID, blockedID int64) error {
	_, err := outbox.InTx(ctx, r.outbox, r.db,
		func(ctx context.Context, tx pgx.Tx) (struct{}, []authz.Change, error) {
			queries := sqlc.New(tx)

			blocker, err := queries.GetUserPublicID(ctx, blockerID)
			if err != nil {
				return struct{}{}, nil, err
			}
			blocked, err := queries.GetUserPublicID(ctx, blockedID)
			if err != nil {
				return struct{}{}, nil, err
			}

			if err := queries.UnblockUser(ctx, sqlc.UnblockUserParams{
				BlockerID: blockerID, BlockedID: blockedID,
			}); err != nil {
				return struct{}{}, nil, err
			}

			stillBlocked, err := queries.IsBlocked(ctx, sqlc.IsBlockedParams{
				UserID: blockerID, OtherUserID: blockedID,
			})
			if err != nil {
				return struct{}{}, nil, err
			}
			if stillBlocked {
				return struct{}{}, nil, nil
			}

			change := authz.Unblock(blocker.String(), blocked.String())
			return struct{}{}, []authz.Change{change}, nil
		})
	return err
}

// Unfriend ends a friendship and revokes active device grants.
func (r *UserRepository) Unfriend(ctx context.Context, userID, friendID int64) error {
	_, err := outbox.InTx(ctx, r.outbox, r.db,
		func(ctx context.Context, tx pgx.Tx) (struct{}, []authz.Change, error) {
			queries := sqlc.New(tx)

			user, err := queries.GetUserPublicID(ctx, userID)
			if err != nil {
				return struct{}{}, nil, err
			}
			friend, err := queries.GetUserPublicID(ctx, friendID)
			if err != nil {
				return struct{}{}, nil, err
			}

			if err := queries.DeleteFriendship(ctx, sqlc.DeleteFriendshipParams{
				UserID: userID, OtherUserID: friendID,
			}); err != nil {
				return struct{}{}, nil, err
			}
			revoked, err := queries.RevokeDeviceGrantsBetween(ctx, sqlc.RevokeDeviceGrantsBetweenParams{
				UserID: userID, OtherUserID: friendID,
			})
			if err != nil {
				return struct{}{}, nil, err
			}

			changes := []authz.Change{authz.Unfriend(user.String(), friend.String())}
			for _, grant := range revoked {
				changes = append(changes, authz.RevokeDeviceControl(
					grant.DevicePublicID.String(),
					grant.GranteePublicID.String(),
					authz.OriginUnfriend,
				))
			}
			return struct{}{}, changes, nil
		})
	return err
}

// ResetPassword updates password and invalidates active sessions.
func (r *UserRepository) ResetPassword(ctx context.Context, userID int64, passwordHash string) error {
	_, err := outbox.InTx(ctx, r.outbox, r.db,
		func(ctx context.Context, tx pgx.Tx) (struct{}, []authz.Change, error) {
			queries := sqlc.New(tx)

			rows, err := queries.UpdateUserPassword(ctx, sqlc.UpdateUserPasswordParams{
				ID:           userID,
				PasswordHash: pgtype.Text{String: passwordHash, Valid: true},
			})
			if err != nil {
				return struct{}{}, nil, err
			}
			if rows == 0 {
				return struct{}{}, nil, ErrUserNotFound
			}

			if _, err := queries.RevokeAllUserSessions(ctx, sqlc.RevokeAllUserSessionsParams{
				RevokedReason: sqlc.NullSessionRevokedReason{
					SessionRevokedReason: sqlc.SessionRevokedReasonPasswordChange,
					Valid:                true,
				},
				UserID:          userID,
				ExceptSessionID: 0,
			}); err != nil {
				return struct{}{}, nil, err
			}

			return struct{}{}, nil, nil
		})
	return err
}

// UnlinkOAuthIdentity detaches an OAuth provider from user account.
func (r *UserRepository) UnlinkOAuthIdentity(ctx context.Context, userID int64, provider string) error {
	_, err := outbox.InTx(ctx, r.outbox, r.db,
		func(ctx context.Context, tx pgx.Tx) (struct{}, []authz.Change, error) {
			queries := sqlc.New(tx)

			hasPassword, err := queries.LockUserForCredentialChange(ctx, userID)
			if err != nil {
				if errors.Is(err, pgx.ErrNoRows) {
					return struct{}{}, nil, ErrUserNotFound
				}
				return struct{}{}, nil, err
			}

			linked, err := queries.CountOAuthAccounts(ctx, userID)
			if err != nil {
				return struct{}{}, nil, err
			}

			rows, err := queries.DeleteOAuthAccount(ctx, sqlc.DeleteOAuthAccountParams{
				UserID:   userID,
				Provider: sqlc.OauthProvider(provider),
			})
			if err != nil {
				return struct{}{}, nil, err
			}
			if rows == 0 {
				return struct{}{}, nil, ErrProviderNotLinked
			}

			if !hasPassword && linked <= 1 {
				return struct{}{}, nil, ErrLastLoginMethod
			}

			return struct{}{}, nil, nil
		})
	return err
}
