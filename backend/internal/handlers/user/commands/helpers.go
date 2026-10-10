package commands

import (
	"context"
	"errors"
	"strings"
	"time"

	db "example.com/music-app/db/sqlc"
	pb "example.com/music-app/gen/go/music_room/v1"
	"example.com/music-app/internal/infra/media"
	"github.com/jackc/pgx/v5"
	"github.com/jackc/pgx/v5/pgconn"
	"github.com/jackc/pgx/v5/pgtype"
	"google.golang.org/grpc/codes"
	"google.golang.org/grpc/status"
)

// Relation between viewer and inspected profile: determines which visibility_scope fields are revealed.
type Relation int

const (
	RelationSelf Relation = iota
	RelationFriend
	RelationStranger
)

const AvatarSize = 512

func ResolveRelation(viewerID, targetID int64, areFriends bool) Relation {
	if viewerID != 0 && viewerID == targetID {
		return RelationSelf
	}
	if areFriends {
		return RelationFriend
	}
	return RelationStranger
}

// VisibleTo checks if scope allows relation to view the guarded field.
func VisibleTo(scope db.VisibilityScope, rel Relation) bool {
	if rel == RelationSelf {
		return true
	}
	switch scope {
	case db.VisibilityScopePublic:
		return true
	case db.VisibilityScopeFriends:
		return rel == RelationFriend
	default:
		return false
	}
}

// DefaultProfile returns default profile settings when user has no user_profiles record.
func DefaultProfile(userID int64) db.UserProfile {
	return db.UserProfile{
		UserID:                userID,
		FirstNameVisibility:   db.VisibilityScopeFriends,
		LastNameVisibility:    db.VisibilityScopeFriends,
		BioVisibility:         db.VisibilityScopePublic,
		BirthDateVisibility:   db.VisibilityScopePrivate,
		LocationVisibility:    db.VisibilityScopeFriends,
		PhoneVisibility:       db.VisibilityScopePrivate,
		PreferencesVisibility: db.VisibilityScopePublic,
	}
}

func ValidVisibilityScope(value string) (string, error) {
	if value == "" {
		return "", nil
	}
	switch value {
	case "public", "friends", "private":
		return value, nil
	default:
		return "", status.Error(codes.InvalidArgument, "visibility must be public, friends or private")
	}
}

var avatarExtensions = map[string]string{
	"image/png":  "png",
	"image/jpeg": "jpg",
	"image/webp": "webp",
}

const MaxAvatarBytes = media.MaxUploadBytes

func ValidAvatarUpload(contentType string, data []byte) (ext string, err error) {
	ext, ok := avatarExtensions[contentType]
	if !ok {
		return "", status.Error(codes.InvalidArgument, "content_type must be image/png, image/jpeg or image/webp")
	}
	if len(data) == 0 {
		return "", status.Error(codes.InvalidArgument, "image_data is required")
	}
	if len(data) > MaxAvatarBytes {
		return "", status.Error(codes.InvalidArgument, "image must be smaller than 5MB")
	}
	return ext, nil
}

// ProfileParams translates UpdateUserProfileRequest to UpsertUserProfileParams.
func ProfileParams(req *pb.UpdateUserProfileRequest) (db.UpsertUserProfileParams, error) {
	p := db.UpsertUserProfileParams{UserID: req.GetUserId()}

	p.SetFirstName, p.FirstName = PresentText(req.FirstName)
	p.SetLastName, p.LastName = PresentText(req.LastName)
	p.SetBio, p.Bio = PresentText(req.Bio)
	p.SetCity, p.City = PresentText(req.City)
	p.SetCountryCode, p.CountryCode = PresentText(req.CountryCode)
	p.SetPhoneNumber, p.PhoneNumber = PresentText(req.PhoneNumber)
	if req.BirthDate != nil {
		birthDate, err := OptionalDate(*req.BirthDate)
		if err != nil {
			return db.UpsertUserProfileParams{}, err
		}
		p.SetBirthDate, p.BirthDate = true, birthDate
	}

	scopes := []struct {
		value string
		dest  *db.NullVisibilityScope
	}{
		{req.GetFirstNameVisibility(), &p.FirstNameVisibility},
		{req.GetLastNameVisibility(), &p.LastNameVisibility},
		{req.GetBioVisibility(), &p.BioVisibility},
		{req.GetBirthDateVisibility(), &p.BirthDateVisibility},
		{req.GetLocationVisibility(), &p.LocationVisibility},
		{req.GetPhoneVisibility(), &p.PhoneVisibility},
		{req.GetPreferencesVisibility(), &p.PreferencesVisibility},
	}
	for _, scope := range scopes {
		v, err := OptionalVisibility(scope.value)
		if err != nil {
			return db.UpsertUserProfileParams{}, err
		}
		*scope.dest = v
	}
	return p, nil
}

func PresentText(field *string) (bool, pgtype.Text) {
	if field == nil {
		return false, pgtype.Text{}
	}
	return true, OptionalText(*field)
}

func RelationFor(ctx context.Context, queries *db.Queries, viewerID, targetID int64) (Relation, error) {
	if viewerID == 0 || viewerID == targetID {
		return ResolveRelation(viewerID, targetID, false), nil
	}
	areFriends, err := queries.AreFriends(ctx, db.AreFriendsParams{UserID: viewerID, OtherUserID: targetID})
	if err != nil {
		return RelationStranger, status.Error(codes.Internal, "could not check friendship")
	}
	return ResolveRelation(viewerID, targetID, areFriends), nil
}

func BuildUserDTO(ctx context.Context, queries *db.Queries, target db.GetUserByIDRow, rel Relation) (*pb.UserDTO, error) {
	profile, err := queries.GetUserProfile(ctx, target.ID)
	if err != nil {
		if !errors.Is(err, pgx.ErrNoRows) {
			return nil, status.Error(codes.Internal, "could not load profile")
		}
		profile = DefaultProfile(target.ID)
	}

	avatarKey := ""
	if profile.AvatarImageID.Valid {
		if img, err := queries.GetImageByID(ctx, profile.AvatarImageID.Int64); err == nil {
			avatarKey = img.StorageKey
		}
	}

	dto := &pb.UserDTO{
		Id:                    target.ID,
		PublicId:              PublicIDText(target.PublicID),
		DisplayName:           target.DisplayName,
		AvatarStorageKey:      avatarKey,
		FirstNameVisibility:   string(profile.FirstNameVisibility),
		LastNameVisibility:    string(profile.LastNameVisibility),
		BioVisibility:         string(profile.BioVisibility),
		BirthDateVisibility:   string(profile.BirthDateVisibility),
		LocationVisibility:    string(profile.LocationVisibility),
		PhoneVisibility:       string(profile.PhoneVisibility),
		PreferencesVisibility: string(profile.PreferencesVisibility),
	}

	if VisibleTo(profile.FirstNameVisibility, rel) {
		dto.FirstName = TextOrEmpty(profile.FirstName)
	}
	if VisibleTo(profile.LastNameVisibility, rel) {
		dto.LastName = TextOrEmpty(profile.LastName)
	}
	if VisibleTo(profile.BioVisibility, rel) {
		dto.Bio = TextOrEmpty(profile.Bio)
	}
	if VisibleTo(profile.BirthDateVisibility, rel) {
		dto.BirthDate = FormatDate(profile.BirthDate)
	}
	if VisibleTo(profile.LocationVisibility, rel) {
		dto.City = TextOrEmpty(profile.City)
		dto.CountryCode = TextOrEmpty(profile.CountryCode)
	}
	if VisibleTo(profile.PhoneVisibility, rel) {
		dto.PhoneNumber = TextOrEmpty(profile.PhoneNumber)
	}
	if VisibleTo(profile.PreferencesVisibility, rel) {
		prefs, err := queries.ListUserMusicPreferences(ctx, target.ID)
		if err != nil {
			return nil, status.Error(codes.Internal, "could not load music preferences")
		}
		dto.MusicPreferences = MusicPreferencesDTO(prefs)
	}

	return dto, nil
}

func FriendRequestDTO(id, requesterID, addresseeID int64, requestStatus string, message pgtype.Text, createdAt pgtype.Timestamptz) *pb.FriendRequestDTO {
	return &pb.FriendRequestDTO{
		Id:          id,
		RequesterId: requesterID,
		AddresseeId: addresseeID,
		Status:      requestStatus,
		Message:     TextOrEmpty(message),
		CreatedAt:   createdAt.Time.Unix(),
	}
}

func UserSummaryDTO(publicID pgtype.UUID, displayName string, avatarStorageKey pgtype.Text) *pb.UserSummaryDTO {
	return &pb.UserSummaryDTO{
		PublicId:         PublicIDText(publicID),
		DisplayName:      displayName,
		AvatarStorageKey: TextOrEmpty(avatarStorageKey),
	}
}

func MusicPreferencesDTO(rows []db.ListUserMusicPreferencesRow) []*pb.MusicPreferenceDTO {
	dtos := make([]*pb.MusicPreferenceDTO, len(rows))
	for i, r := range rows {
		dtos[i] = &pb.MusicPreferenceDTO{
			DeezerGenreId: r.DeezerGenreID,
			GenreName:     r.GenreName,
			Weight:        int32(r.Weight),
		}
	}
	return dtos
}

func PublicIDText(id pgtype.UUID) string {
	return id.String()
}

func TextOrEmpty(t pgtype.Text) string {
	if !t.Valid {
		return ""
	}
	return t.String
}

func OptionalText(s string) pgtype.Text {
	return pgtype.Text{String: s, Valid: s != ""}
}

func OptionalDate(s string) (pgtype.Date, error) {
	if s == "" {
		return pgtype.Date{}, nil
	}
	t, err := time.Parse("2006-01-02", s)
	if err != nil {
		return pgtype.Date{}, status.Error(codes.InvalidArgument, "birth_date must be YYYY-MM-DD")
	}
	return pgtype.Date{Time: t, Valid: true}, nil
}

func FormatDate(d pgtype.Date) string {
	if !d.Valid {
		return ""
	}
	return d.Time.Format("2006-01-02")
}

func OptionalVisibility(value string) (db.NullVisibilityScope, error) {
	v, err := ValidVisibilityScope(value)
	if err != nil {
		return db.NullVisibilityScope{}, err
	}
	if v == "" {
		return db.NullVisibilityScope{}, nil
	}
	return db.NullVisibilityScope{VisibilityScope: db.VisibilityScope(v), Valid: true}, nil
}

func DatabaseError(err error, notFoundMsg string) error {
	if errors.Is(err, pgx.ErrNoRows) {
		return status.Error(codes.NotFound, notFoundMsg)
	}
	return status.Error(codes.Internal, "user database operation failed")
}

func TranslateFriendRequestError(err error) error {
	var pgErr *pgconn.PgError
	if errors.As(err, &pgErr) && pgErr.Code == "23505" {
		return status.Error(codes.AlreadyExists, "a pending friend request already exists between these users")
	}
	return status.Error(codes.Internal, "could not save friend request")
}

func TranslateProfileError(err error) error {
	var pgErr *pgconn.PgError
	if errors.As(err, &pgErr) && pgErr.Code == "23514" {
		return status.Error(codes.InvalidArgument, "country_code must be two uppercase letters (ISO 3166-1 alpha-2)")
	}
	return status.Error(codes.Internal, "could not save profile")
}

var likeEscaper = strings.NewReplacer(`\`, `\\`, `%`, `\%`, `_`, `\_`)

func LikePattern(text string) string {
	return likeEscaper.Replace(text)
}
