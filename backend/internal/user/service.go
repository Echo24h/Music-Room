package user

import (
	"context"
	"encoding/hex"
	"errors"
	"time"

	db "example.com/music-app/db/sqlc"
	pb "example.com/music-app/gen/go/music_room/v1"
	"example.com/music-app/internal/media"
	"github.com/jackc/pgx/v5"
	"github.com/jackc/pgx/v5/pgconn"
	"github.com/jackc/pgx/v5/pgtype"
	"github.com/jackc/pgx/v5/pgxpool"
	"google.golang.org/grpc/codes"
	"google.golang.org/grpc/status"
)

// avatarSize : un seul thumbnail carré, pas de variante "medium" -- rien
// dans le sujet (V.1) ne demande plusieurs tailles d'avatar.
const avatarSize = 512

// Service implémente UserService : profil (V.1), préférences musicales
// (V.1), graphe social (V.1 amis) et avatar (V.1, via image-service). Ne pas
// confondre avec Repository, qui sert les besoins internes de
// l'inscription/connexion.
type Service struct {
	pb.UnimplementedUserServiceServer
	pool    *pgxpool.Pool
	images  *media.Client
	avatars *media.Store
}

func NewService(pool *pgxpool.Pool, images *media.Client, avatars *media.Store) *Service {
	return &Service{pool: pool, images: images, avatars: avatars}
}

func (s *Service) beginTx(ctx context.Context) (pgx.Tx, *db.Queries, error) {
	tx, err := s.pool.Begin(ctx)
	if err != nil {
		return nil, nil, status.Error(codes.Internal, "could not start transaction")
	}
	return tx, db.New(tx), nil
}

func commitTx(ctx context.Context, tx pgx.Tx, failureMsg string) error {
	if err := tx.Commit(ctx); err != nil {
		return status.Error(codes.Internal, failureMsg)
	}
	return nil
}

// GetUser renvoie le profil d'un utilisateur, filtré champ par champ selon
// la visibilité configurée et la relation avec viewer_id (V.1 : "4 niveaux
// de confidentialité" -- ici self / friends / public, private se résolvant
// à "personne d'autre que le propriétaire").
func (s *Service) GetUser(ctx context.Context, req *pb.GetUserRequest) (*pb.GetUserResponse, error) {
	if req.GetId() <= 0 {
		return nil, status.Error(codes.InvalidArgument, "id is required")
	}
	queries := db.New(s.pool)

	target, err := queries.GetUserByID(ctx, req.GetId())
	if err != nil {
		return nil, databaseError(err, "user not found")
	}

	rel, err := s.relationFor(ctx, queries, req.GetViewerId(), req.GetId())
	if err != nil {
		return nil, err
	}

	dto, err := s.buildUserDTO(ctx, queries, target, rel)
	if err != nil {
		return nil, err
	}
	return &pb.GetUserResponse{User: dto}, nil
}

// relationFor ne consulte friendships que quand c'est nécessaire : self et
// anonyme (viewer_id = 0) se répondent sans requête.
func (s *Service) relationFor(ctx context.Context, queries *db.Queries, viewerID, targetID int64) (relation, error) {
	if viewerID == 0 || viewerID == targetID {
		return resolveRelation(viewerID, targetID, false), nil
	}
	areFriends, err := queries.AreFriends(ctx, db.AreFriendsParams{UserID: viewerID, OtherUserID: targetID})
	if err != nil {
		return relationStranger, status.Error(codes.Internal, "could not check friendship")
	}
	return resolveRelation(viewerID, targetID, areFriends), nil
}

// buildUserDTO assemble le UserDTO pour `rel` : chaque champ de profil ne
// passe que si sa visibilité l'autorise, l'avatar et les préférences suivent
// la même règle que le reste (docs/data-model.md 6).
func (s *Service) buildUserDTO(ctx context.Context, queries *db.Queries, target db.GetUserByIDRow, rel relation) (*pb.UserDTO, error) {
	profile, err := queries.GetUserProfile(ctx, target.ID)
	if err != nil {
		if !errors.Is(err, pgx.ErrNoRows) {
			return nil, status.Error(codes.Internal, "could not load profile")
		}
		profile = defaultProfile(target.ID)
	}

	avatarKey := ""
	if profile.AvatarImageID.Valid {
		if img, err := queries.GetImageByID(ctx, profile.AvatarImageID.Int64); err == nil {
			avatarKey = img.StorageKey
		}
	}

	dto := &pb.UserDTO{
		Id: target.ID, PublicId: publicIDHex(target.PublicID), DisplayName: target.DisplayName,
		AvatarStorageKey:      avatarKey,
		FirstNameVisibility:   string(profile.FirstNameVisibility),
		LastNameVisibility:    string(profile.LastNameVisibility),
		BioVisibility:         string(profile.BioVisibility),
		BirthDateVisibility:   string(profile.BirthDateVisibility),
		LocationVisibility:    string(profile.LocationVisibility),
		PhoneVisibility:       string(profile.PhoneVisibility),
		PreferencesVisibility: string(profile.PreferencesVisibility),
	}

	if visibleTo(profile.FirstNameVisibility, rel) {
		dto.FirstName = textOrEmpty(profile.FirstName)
	}
	if visibleTo(profile.LastNameVisibility, rel) {
		dto.LastName = textOrEmpty(profile.LastName)
	}
	if visibleTo(profile.BioVisibility, rel) {
		dto.Bio = textOrEmpty(profile.Bio)
	}
	if visibleTo(profile.BirthDateVisibility, rel) {
		dto.BirthDate = formatDate(profile.BirthDate)
	}
	if visibleTo(profile.LocationVisibility, rel) {
		dto.City = textOrEmpty(profile.City)
		dto.CountryCode = textOrEmpty(profile.CountryCode)
	}
	if visibleTo(profile.PhoneVisibility, rel) {
		dto.PhoneNumber = textOrEmpty(profile.PhoneNumber)
	}
	if visibleTo(profile.PreferencesVisibility, rel) {
		prefs, err := queries.ListUserMusicPreferences(ctx, target.ID)
		if err != nil {
			return nil, status.Error(codes.Internal, "could not load music preferences")
		}
		dto.MusicPreferences = musicPreferencesDTO(prefs)
	}

	return dto, nil
}

// UpdateUserProfile : mise à jour partielle (une chaîne vide = "inchangé",
// voir le commentaire sur UpsertUserProfile). Toujours vu par son propre
// propriétaire, donc la réponse renvoie le profil sans aucun filtrage.
func (s *Service) UpdateUserProfile(ctx context.Context, req *pb.UpdateUserProfileRequest) (*pb.UpdateUserProfileResponse, error) {
	if req.GetUserId() <= 0 {
		return nil, status.Error(codes.InvalidArgument, "user_id is required")
	}
	queries := db.New(s.pool)

	target, err := queries.GetUserByID(ctx, req.GetUserId())
	if err != nil {
		return nil, databaseError(err, "user not found")
	}

	birthDate, err := optionalDate(req.GetBirthDate())
	if err != nil {
		return nil, err
	}
	firstNameVis, err := optionalVisibility(req.GetFirstNameVisibility())
	if err != nil {
		return nil, err
	}
	lastNameVis, err := optionalVisibility(req.GetLastNameVisibility())
	if err != nil {
		return nil, err
	}
	bioVis, err := optionalVisibility(req.GetBioVisibility())
	if err != nil {
		return nil, err
	}
	birthDateVis, err := optionalVisibility(req.GetBirthDateVisibility())
	if err != nil {
		return nil, err
	}
	locationVis, err := optionalVisibility(req.GetLocationVisibility())
	if err != nil {
		return nil, err
	}
	phoneVis, err := optionalVisibility(req.GetPhoneVisibility())
	if err != nil {
		return nil, err
	}
	preferencesVis, err := optionalVisibility(req.GetPreferencesVisibility())
	if err != nil {
		return nil, err
	}

	if _, err := queries.UpsertUserProfile(ctx, db.UpsertUserProfileParams{
		UserID: req.GetUserId(), FirstName: optionalText(req.GetFirstName()), LastName: optionalText(req.GetLastName()),
		Bio: optionalText(req.GetBio()), BirthDate: birthDate, City: optionalText(req.GetCity()),
		CountryCode: optionalText(req.GetCountryCode()), PhoneNumber: optionalText(req.GetPhoneNumber()),
		FirstNameVisibility: firstNameVis, LastNameVisibility: lastNameVis, BioVisibility: bioVis,
		BirthDateVisibility: birthDateVis, LocationVisibility: locationVis, PhoneVisibility: phoneVis,
		PreferencesVisibility: preferencesVis,
	}); err != nil {
		return nil, translateProfileError(err)
	}

	dto, err := s.buildUserDTO(ctx, queries, target, relationSelf)
	if err != nil {
		return nil, err
	}
	return &pb.UpdateUserProfileResponse{User: dto}, nil
}

// UploadAvatar stocke l'original envoyé, en dérive un thumbnail carré via
// image-service, et remplace l'avatar existant s'il y en avait un (fichiers
// ET lignes `images` de l'ancien avatar supprimés). Les deux nouveaux
// fichiers sont écrits sur disque AVANT le commit -- une ligne `images` ne
// doit jamais pointer vers un fichier qui n'existe pas encore -- et les
// anciens fichiers ne sont supprimés qu'APRÈS, une fois la transaction
// commitée : un rollback ne doit pas laisser le profil sans avatar valide.
func (s *Service) UploadAvatar(ctx context.Context, req *pb.UploadAvatarRequest) (*pb.UploadAvatarResponse, error) {
	if req.GetUserId() <= 0 {
		return nil, status.Error(codes.InvalidArgument, "user_id is required")
	}
	ext, err := validAvatarUpload(req.GetContentType(), req.GetImageData())
	if err != nil {
		return nil, err
	}

	queries := db.New(s.pool)
	target, err := queries.GetUserByID(ctx, req.GetUserId())
	if err != nil {
		return nil, databaseError(err, "user not found")
	}

	thumb, err := s.images.Resize(ctx, req.GetImageData(), avatarSize, avatarSize)
	if err != nil {
		if errors.Is(err, media.ErrInvalidImage) {
			return nil, status.Error(codes.InvalidArgument, "invalid image data")
		}
		return nil, status.Error(codes.Internal, "could not process image")
	}

	originalKey, err := media.NewObjectKey("avatars", ext)
	if err != nil {
		return nil, status.Error(codes.Internal, "could not generate storage key")
	}
	thumbKey, err := media.NewObjectKey("avatars", "png")
	if err != nil {
		return nil, status.Error(codes.Internal, "could not generate storage key")
	}
	if err := s.avatars.Save(originalKey, req.GetImageData()); err != nil {
		return nil, status.Error(codes.Internal, "could not save image")
	}
	if err := s.avatars.Save(thumbKey, thumb); err != nil {
		return nil, status.Error(codes.Internal, "could not save image")
	}

	tx, txQueries, err := s.beginTx(ctx)
	if err != nil {
		return nil, err
	}
	defer tx.Rollback(ctx)

	previousProfile, err := txQueries.GetUserProfile(ctx, req.GetUserId())
	hadAvatar := err == nil && previousProfile.AvatarImageID.Valid
	if err != nil && !errors.Is(err, pgx.ErrNoRows) {
		return nil, status.Error(codes.Internal, "could not load profile")
	}

	original, err := txQueries.CreateImage(ctx, db.CreateImageParams{
		OwnerUserID: req.GetUserId(), StorageKey: originalKey, ContentType: req.GetContentType(),
		ByteSize: pgtype.Int4{Int32: int32(len(req.GetImageData())), Valid: true}, Variant: "original",
	})
	if err != nil {
		return nil, status.Error(codes.Internal, "could not save image")
	}
	thumbImage, err := txQueries.CreateImage(ctx, db.CreateImageParams{
		OwnerUserID: req.GetUserId(), StorageKey: thumbKey, ContentType: "image/png",
		Width: pgtype.Int4{Int32: avatarSize, Valid: true}, Height: pgtype.Int4{Int32: avatarSize, Valid: true},
		ByteSize: pgtype.Int4{Int32: int32(len(thumb)), Valid: true}, Variant: "thumb",
		SourceImageID: pgtype.Int8{Int64: original.ID, Valid: true},
	})
	if err != nil {
		return nil, status.Error(codes.Internal, "could not save image")
	}

	if _, err := txQueries.UpsertUserProfile(ctx, db.UpsertUserProfileParams{
		UserID: req.GetUserId(), AvatarImageID: pgtype.Int8{Int64: thumbImage.ID, Valid: true},
	}); err != nil {
		return nil, translateProfileError(err)
	}

	var oldFiles []string
	if hadAvatar {
		oldThumb, err := txQueries.DeleteImage(ctx, previousProfile.AvatarImageID.Int64)
		if err != nil && !errors.Is(err, pgx.ErrNoRows) {
			return nil, status.Error(codes.Internal, "could not remove previous avatar")
		}
		if err == nil {
			oldFiles = append(oldFiles, oldThumb.StorageKey)
			if oldThumb.SourceImageID.Valid {
				if oldOriginal, err := txQueries.DeleteImage(ctx, oldThumb.SourceImageID.Int64); err == nil {
					oldFiles = append(oldFiles, oldOriginal.StorageKey)
				}
			}
		}
	}

	if err := commitTx(ctx, tx, "could not save avatar"); err != nil {
		return nil, err
	}
	for _, key := range oldFiles {
		s.avatars.Delete(key)
	}

	dto, err := s.buildUserDTO(ctx, queries, target, relationSelf)
	if err != nil {
		return nil, err
	}
	return &pb.UploadAvatarResponse{User: dto}, nil
}

// DeleteAvatar retire l'avatar courant, s'il y en a un -- pas d'erreur si
// l'utilisateur n'en avait pas (une suppression sans effet reste un succès).
func (s *Service) DeleteAvatar(ctx context.Context, req *pb.DeleteAvatarRequest) (*pb.DeleteAvatarResponse, error) {
	if req.GetUserId() <= 0 {
		return nil, status.Error(codes.InvalidArgument, "user_id is required")
	}
	queries := db.New(s.pool)

	target, err := queries.GetUserByID(ctx, req.GetUserId())
	if err != nil {
		return nil, databaseError(err, "user not found")
	}

	tx, txQueries, err := s.beginTx(ctx)
	if err != nil {
		return nil, err
	}
	defer tx.Rollback(ctx)

	profile, err := txQueries.GetUserProfile(ctx, req.GetUserId())
	if err != nil && !errors.Is(err, pgx.ErrNoRows) {
		return nil, status.Error(codes.Internal, "could not load profile")
	}

	var oldFiles []string
	if err == nil && profile.AvatarImageID.Valid {
		if err := txQueries.ClearUserAvatar(ctx, req.GetUserId()); err != nil {
			return nil, status.Error(codes.Internal, "could not remove avatar")
		}
		oldThumb, err := txQueries.DeleteImage(ctx, profile.AvatarImageID.Int64)
		if err != nil && !errors.Is(err, pgx.ErrNoRows) {
			return nil, status.Error(codes.Internal, "could not remove avatar")
		}
		if err == nil {
			oldFiles = append(oldFiles, oldThumb.StorageKey)
			if oldThumb.SourceImageID.Valid {
				if oldOriginal, err := txQueries.DeleteImage(ctx, oldThumb.SourceImageID.Int64); err == nil {
					oldFiles = append(oldFiles, oldOriginal.StorageKey)
				}
			}
		}
	}

	if err := commitTx(ctx, tx, "could not remove avatar"); err != nil {
		return nil, err
	}
	for _, key := range oldFiles {
		s.avatars.Delete(key)
	}

	dto, err := s.buildUserDTO(ctx, queries, target, relationSelf)
	if err != nil {
		return nil, err
	}
	return &pb.DeleteAvatarResponse{User: dto}, nil
}

// SetMusicPreferences remplace tout l'ensemble (delete + reinsert dans une
// transaction) : le client envoie l'état complet de son sélecteur de genres,
// jamais un delta.
func (s *Service) SetMusicPreferences(ctx context.Context, req *pb.SetMusicPreferencesRequest) (*pb.SetMusicPreferencesResponse, error) {
	if req.GetUserId() <= 0 {
		return nil, status.Error(codes.InvalidArgument, "user_id is required")
	}
	for _, p := range req.GetPreferences() {
		if p.GetDeezerGenreId() <= 0 {
			return nil, status.Error(codes.InvalidArgument, "deezer_genre_id is required")
		}
		if p.GetWeight() < 1 || p.GetWeight() > 5 {
			return nil, status.Error(codes.InvalidArgument, "weight must be between 1 and 5")
		}
	}

	tx, queries, err := s.beginTx(ctx)
	if err != nil {
		return nil, err
	}
	defer tx.Rollback(ctx)

	exists, err := queries.UserExists(ctx, req.GetUserId())
	if err != nil {
		return nil, status.Error(codes.Internal, "could not check user")
	}
	if !exists {
		return nil, status.Error(codes.NotFound, "user not found")
	}

	if err := queries.DeleteUserMusicPreferences(ctx, req.GetUserId()); err != nil {
		return nil, status.Error(codes.Internal, "could not save music preferences")
	}
	for _, p := range req.GetPreferences() {
		if _, err := queries.CreateUserMusicPreference(ctx, db.CreateUserMusicPreferenceParams{
			UserID: req.GetUserId(), DeezerGenreID: p.GetDeezerGenreId(), GenreName: p.GetGenreName(), Weight: int16(p.GetWeight()),
		}); err != nil {
			return nil, status.Error(codes.Internal, "could not save music preferences")
		}
	}
	if err := commitTx(ctx, tx, "could not save music preferences"); err != nil {
		return nil, err
	}

	prefs, err := db.New(s.pool).ListUserMusicPreferences(ctx, req.GetUserId())
	if err != nil {
		return nil, status.Error(codes.Internal, "could not load music preferences")
	}
	return &pb.SetMusicPreferencesResponse{Preferences: musicPreferencesDTO(prefs)}, nil
}

func (s *Service) GetFriends(ctx context.Context, req *pb.GetFriendsRequest) (*pb.GetFriendsResponse, error) {
	if req.GetUserId() <= 0 {
		return nil, status.Error(codes.InvalidArgument, "user_id is required")
	}
	rows, err := db.New(s.pool).ListFriends(ctx, req.GetUserId())
	if err != nil {
		return nil, status.Error(codes.Internal, "could not load friends")
	}
	friends := make([]*pb.FriendDTO, len(rows))
	for i, r := range rows {
		friends[i] = &pb.FriendDTO{
			Id: r.ID, PublicId: publicIDHex(r.PublicID), DisplayName: r.DisplayName,
			AvatarStorageKey: textOrEmpty(r.AvatarStorageKey), FriendsSinceUnix: r.FriendsSince.Time.Unix(),
		}
	}
	return &pb.GetFriendsResponse{Friends: friends}, nil
}

// GetFriend est scopé à la propre liste d'amis de viewer_id : "pas mon ami"
// et "n'existe pas" reviennent tous les deux en NotFound (voir le commentaire
// de la requête GetFriend).
func (s *Service) GetFriend(ctx context.Context, req *pb.GetFriendRequest) (*pb.GetFriendResponse, error) {
	if req.GetId() <= 0 || req.GetViewerId() <= 0 {
		return nil, status.Error(codes.InvalidArgument, "id and viewer_id are required")
	}
	row, err := db.New(s.pool).GetFriend(ctx, db.GetFriendParams{ViewerID: req.GetViewerId(), FriendID: req.GetId()})
	if err != nil {
		return nil, databaseError(err, "friend not found")
	}
	return &pb.GetFriendResponse{Friend: &pb.FriendDTO{
		Id: row.ID, PublicId: publicIDHex(row.PublicID), DisplayName: row.DisplayName,
		AvatarStorageKey: textOrEmpty(row.AvatarStorageKey), FriendsSinceUnix: row.FriendsSince.Time.Unix(),
	}}, nil
}

// SendFriendRequest vérifie, dans l'ordre : pas déjà amis, pas de blocage
// dans un sens ou l'autre (voir le commentaire au-dessus de la requête SQL
// CreateFriendRequest), puis laisse l'index unique partiel
// friend_requests_one_open_per_pair rejeter une demande croisée.
func (s *Service) SendFriendRequest(ctx context.Context, req *pb.SendFriendRequestRequest) (*pb.SendFriendRequestResponse, error) {
	if req.GetRequesterId() <= 0 || req.GetAddresseeId() <= 0 {
		return nil, status.Error(codes.InvalidArgument, "requester_id and addressee_id are required")
	}
	if req.GetRequesterId() == req.GetAddresseeId() {
		return nil, status.Error(codes.InvalidArgument, "cannot send a friend request to yourself")
	}
	queries := db.New(s.pool)

	addresseeExists, err := queries.UserExists(ctx, req.GetAddresseeId())
	if err != nil {
		return nil, status.Error(codes.Internal, "could not check addressee")
	}
	if !addresseeExists {
		return nil, status.Error(codes.NotFound, "addressee not found")
	}

	alreadyFriends, err := queries.AreFriends(ctx, db.AreFriendsParams{UserID: req.GetRequesterId(), OtherUserID: req.GetAddresseeId()})
	if err != nil {
		return nil, status.Error(codes.Internal, "could not check friendship")
	}
	if alreadyFriends {
		return nil, status.Error(codes.AlreadyExists, "already friends")
	}

	blocked, err := queries.IsBlocked(ctx, db.IsBlockedParams{UserID: req.GetRequesterId(), OtherUserID: req.GetAddresseeId()})
	if err != nil {
		return nil, status.Error(codes.Internal, "could not check blocks")
	}
	if blocked {
		return nil, status.Error(codes.PermissionDenied, "cannot send a friend request to this user")
	}

	created, err := queries.CreateFriendRequest(ctx, db.CreateFriendRequestParams{
		RequesterID: req.GetRequesterId(), AddresseeID: req.GetAddresseeId(), Message: optionalText(req.GetMessage()),
	})
	if err != nil {
		return nil, translateFriendRequestError(err)
	}
	return &pb.SendFriendRequestResponse{
		Request: friendRequestDTO(created.ID, created.RequesterID, created.AddresseeID, string(created.Status), created.Message, created.CreatedAt),
	}, nil
}

func (s *Service) ListFriendRequests(ctx context.Context, req *pb.ListFriendRequestsRequest) (*pb.ListFriendRequestsResponse, error) {
	if req.GetUserId() <= 0 {
		return nil, status.Error(codes.InvalidArgument, "user_id is required")
	}
	direction := req.GetDirection()
	if direction == "" {
		direction = "incoming"
	}

	queries := db.New(s.pool)
	var requests []*pb.FriendRequestDTO
	switch direction {
	case "incoming":
		rows, err := queries.ListIncomingFriendRequests(ctx, req.GetUserId())
		if err != nil {
			return nil, status.Error(codes.Internal, "could not list friend requests")
		}
		requests = make([]*pb.FriendRequestDTO, len(rows))
		for i, r := range rows {
			requests[i] = friendRequestDTO(r.ID, r.RequesterID, r.AddresseeID, string(r.Status), r.Message, r.CreatedAt)
		}
	case "outgoing":
		rows, err := queries.ListOutgoingFriendRequests(ctx, req.GetUserId())
		if err != nil {
			return nil, status.Error(codes.Internal, "could not list friend requests")
		}
		requests = make([]*pb.FriendRequestDTO, len(rows))
		for i, r := range rows {
			requests[i] = friendRequestDTO(r.ID, r.RequesterID, r.AddresseeID, string(r.Status), r.Message, r.CreatedAt)
		}
	default:
		return nil, status.Error(codes.InvalidArgument, "direction must be incoming or outgoing")
	}
	return &pb.ListFriendRequestsResponse{Requests: requests}, nil
}

// AcceptFriendRequest : les deux moitiés de la transaction décrite en tête de
// db/query/social.sql -- accepter la demande, puis créer la ligne
// friendships canonique -- dans la même transaction.
func (s *Service) AcceptFriendRequest(ctx context.Context, req *pb.AcceptFriendRequestRequest) (*pb.AcceptFriendRequestResponse, error) {
	if req.GetRequestId() <= 0 || req.GetAddresseeId() <= 0 {
		return nil, status.Error(codes.InvalidArgument, "request_id and addressee_id are required")
	}
	tx, queries, err := s.beginTx(ctx)
	if err != nil {
		return nil, err
	}
	defer tx.Rollback(ctx)

	accepted, err := queries.AcceptFriendRequest(ctx, db.AcceptFriendRequestParams{ID: req.GetRequestId(), AddresseeID: req.GetAddresseeId()})
	if err != nil {
		return nil, databaseError(err, "request not found, not yours, or already answered")
	}
	if _, err := queries.CreateFriendship(ctx, db.CreateFriendshipParams{
		UserID: accepted.RequesterID, FriendID: accepted.AddresseeID, RequestID: pgtype.Int8{Int64: accepted.ID, Valid: true},
	}); err != nil {
		return nil, translateFriendRequestError(err)
	}
	if err := commitTx(ctx, tx, "could not accept friend request"); err != nil {
		return nil, err
	}

	friend, err := db.New(s.pool).GetFriend(ctx, db.GetFriendParams{ViewerID: accepted.AddresseeID, FriendID: accepted.RequesterID})
	if err != nil {
		return nil, status.Error(codes.Internal, "friendship created but could not reload it")
	}
	return &pb.AcceptFriendRequestResponse{Friend: &pb.FriendDTO{
		Id: friend.ID, PublicId: publicIDHex(friend.PublicID), DisplayName: friend.DisplayName,
		AvatarStorageKey: textOrEmpty(friend.AvatarStorageKey), FriendsSinceUnix: friend.FriendsSince.Time.Unix(),
	}}, nil
}

func (s *Service) DeclineFriendRequest(ctx context.Context, req *pb.DeclineFriendRequestRequest) (*pb.DeclineFriendRequestResponse, error) {
	if req.GetRequestId() <= 0 || req.GetAddresseeId() <= 0 {
		return nil, status.Error(codes.InvalidArgument, "request_id and addressee_id are required")
	}
	_, err := db.New(s.pool).DeclineFriendRequest(ctx, db.DeclineFriendRequestParams{ID: req.GetRequestId(), AddresseeID: req.GetAddresseeId()})
	if err != nil {
		return nil, databaseError(err, "request not found, not yours, or already answered")
	}
	return &pb.DeclineFriendRequestResponse{}, nil
}

// BlockUser rompt d'abord toute amitié et annule toute demande en attente
// entre les deux comptes, avant de poser le blocage -- pour qu'un blocage ne
// laisse jamais une amitié ou une demande active derrière lui. L'insertion
// elle-même est idempotente : bloquer quelqu'un de déjà bloqué n'est pas une
// erreur.
func (s *Service) BlockUser(ctx context.Context, req *pb.BlockUserRequest) (*pb.BlockUserResponse, error) {
	if req.GetBlockerId() <= 0 || req.GetBlockedId() <= 0 {
		return nil, status.Error(codes.InvalidArgument, "blocker_id and blocked_id are required")
	}
	if req.GetBlockerId() == req.GetBlockedId() {
		return nil, status.Error(codes.InvalidArgument, "cannot block yourself")
	}

	tx, queries, err := s.beginTx(ctx)
	if err != nil {
		return nil, err
	}
	defer tx.Rollback(ctx)

	blockedExists, err := queries.UserExists(ctx, req.GetBlockedId())
	if err != nil {
		return nil, status.Error(codes.Internal, "could not check user")
	}
	if !blockedExists {
		return nil, status.Error(codes.NotFound, "user not found")
	}

	if err := queries.DeleteFriendship(ctx, db.DeleteFriendshipParams{
		UserID: req.GetBlockerId(), OtherUserID: req.GetBlockedId(),
	}); err != nil {
		return nil, status.Error(codes.Internal, "could not update friendship")
	}
	if err := queries.CancelPendingFriendRequestsBetween(ctx, db.CancelPendingFriendRequestsBetweenParams{
		UserID: req.GetBlockerId(), OtherUserID: req.GetBlockedId(),
	}); err != nil {
		return nil, status.Error(codes.Internal, "could not cancel pending friend requests")
	}
	if err := queries.BlockUser(ctx, db.BlockUserParams{
		BlockerID: req.GetBlockerId(), BlockedID: req.GetBlockedId(),
	}); err != nil {
		return nil, status.Error(codes.Internal, "could not block user")
	}
	if err := commitTx(ctx, tx, "could not block user"); err != nil {
		return nil, err
	}
	return &pb.BlockUserResponse{}, nil
}

func (s *Service) UnblockUser(ctx context.Context, req *pb.UnblockUserRequest) (*pb.UnblockUserResponse, error) {
	if req.GetBlockerId() <= 0 || req.GetBlockedId() <= 0 {
		return nil, status.Error(codes.InvalidArgument, "blocker_id and blocked_id are required")
	}
	if err := db.New(s.pool).UnblockUser(ctx, db.UnblockUserParams{
		BlockerID: req.GetBlockerId(), BlockedID: req.GetBlockedId(),
	}); err != nil {
		return nil, status.Error(codes.Internal, "could not unblock user")
	}
	return &pb.UnblockUserResponse{}, nil
}

func (s *Service) ListBlockedUsers(ctx context.Context, req *pb.ListBlockedUsersRequest) (*pb.ListBlockedUsersResponse, error) {
	if req.GetBlockerId() <= 0 {
		return nil, status.Error(codes.InvalidArgument, "blocker_id is required")
	}
	rows, err := db.New(s.pool).ListBlockedUsers(ctx, req.GetBlockerId())
	if err != nil {
		return nil, status.Error(codes.Internal, "could not list blocked users")
	}
	blocked := make([]*pb.BlockedUserDTO, len(rows))
	for i, r := range rows {
		blocked[i] = &pb.BlockedUserDTO{
			Id: r.ID, PublicId: publicIDHex(r.PublicID), DisplayName: r.DisplayName, BlockedAtUnix: r.BlockedAt.Time.Unix(),
		}
	}
	return &pb.ListBlockedUsersResponse{BlockedUsers: blocked}, nil
}

func friendRequestDTO(id, requesterID, addresseeID int64, requestStatus string, message pgtype.Text, createdAt pgtype.Timestamptz) *pb.FriendRequestDTO {
	return &pb.FriendRequestDTO{
		Id: id, RequesterId: requesterID, AddresseeId: addresseeID, Status: requestStatus,
		Message: textOrEmpty(message), CreatedAt: createdAt.Time.Unix(),
	}
}

func musicPreferencesDTO(rows []db.ListUserMusicPreferencesRow) []*pb.MusicPreferenceDTO {
	dtos := make([]*pb.MusicPreferenceDTO, len(rows))
	for i, r := range rows {
		dtos[i] = &pb.MusicPreferenceDTO{DeezerGenreId: r.DeezerGenreID, GenreName: r.GenreName, Weight: int32(r.Weight)}
	}
	return dtos
}

func publicIDHex(id pgtype.UUID) string {
	return hex.EncodeToString(id.Bytes[:])
}

func textOrEmpty(t pgtype.Text) string {
	if !t.Valid {
		return ""
	}
	return t.String
}

// optionalText : chaîne vide -> paramètre NULL, donc "inchangé" pour
// UpsertUserProfile (COALESCE), et "aucun message" pour CreateFriendRequest.
func optionalText(s string) pgtype.Text {
	return pgtype.Text{String: s, Valid: s != ""}
}

func optionalDate(s string) (pgtype.Date, error) {
	if s == "" {
		return pgtype.Date{}, nil
	}
	t, err := time.Parse("2006-01-02", s)
	if err != nil {
		return pgtype.Date{}, status.Error(codes.InvalidArgument, "birth_date must be YYYY-MM-DD")
	}
	return pgtype.Date{Time: t, Valid: true}, nil
}

func formatDate(d pgtype.Date) string {
	if !d.Valid {
		return ""
	}
	return d.Time.Format("2006-01-02")
}

func optionalVisibility(value string) (db.NullVisibilityScope, error) {
	v, err := validVisibilityScope(value)
	if err != nil {
		return db.NullVisibilityScope{}, err
	}
	if v == "" {
		return db.NullVisibilityScope{}, nil
	}
	return db.NullVisibilityScope{VisibilityScope: db.VisibilityScope(v), Valid: true}, nil
}

func databaseError(err error, notFoundMsg string) error {
	if errors.Is(err, pgx.ErrNoRows) {
		return status.Error(codes.NotFound, notFoundMsg)
	}
	return status.Error(codes.Internal, "user database operation failed")
}

// translateFriendRequestError : 23505 ne peut venir ici que de
// friend_requests_one_open_per_pair (demande croisée déjà pendante) ou,
// dans de rares courses, de la clé primaire de friendships.
func translateFriendRequestError(err error) error {
	var pgErr *pgconn.PgError
	if errors.As(err, &pgErr) && pgErr.Code == "23505" {
		return status.Error(codes.AlreadyExists, "a pending friend request already exists between these users")
	}
	return status.Error(codes.Internal, "could not save friend request")
}

func translateProfileError(err error) error {
	var pgErr *pgconn.PgError
	if errors.As(err, &pgErr) && pgErr.Code == "23514" {
		return status.Error(codes.InvalidArgument, "country_code must be two uppercase letters (ISO 3166-1 alpha-2)")
	}
	return status.Error(codes.Internal, "could not save profile")
}
