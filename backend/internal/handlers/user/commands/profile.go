package commands

import (
	"context"
	"errors"

	db "example.com/music-app/db/sqlc"
	pb "example.com/music-app/gen/go/music_room/v1"
	"example.com/music-app/internal/infra/media"
	"example.com/music-app/internal/repositories"
	"example.com/music-app/internal/toolbox"
	"github.com/jackc/pgx/v5"
	"github.com/jackc/pgx/v5/pgtype"
	"google.golang.org/grpc/codes"
	"google.golang.org/grpc/status"
)

// ProfileCommandHandler handles profile, avatar, and preference mutations.
type ProfileCommandHandler struct {
	tools *toolbox.Toolbox
	repo  *repositories.UserRepository
}

// NewProfileCommandHandler creates a new ProfileCommandHandler.
func NewProfileCommandHandler(tools *toolbox.Toolbox, repo *repositories.UserRepository) *ProfileCommandHandler {
	return &ProfileCommandHandler{tools: tools, repo: repo}
}

// HandleUpdateUserProfile updates the profile fields of an account.
func (h *ProfileCommandHandler) HandleUpdateUserProfile(ctx context.Context, req *pb.UpdateUserProfileRequest) (*pb.UpdateUserProfileResponse, error) {
	if req.GetUserId() <= 0 {
		return nil, status.Error(codes.InvalidArgument, "user_id is required")
	}
	params, err := ProfileParams(req)
	if err != nil {
		return nil, err
	}
	queries := db.New(h.tools.Pool)

	target, err := queries.GetUserByID(ctx, req.GetUserId())
	if err != nil {
		return nil, DatabaseError(err, "user not found")
	}

	if _, err := h.repo.UpdateProfile(ctx, params); err != nil {
		return nil, TranslateProfileError(err)
	}

	dto, err := BuildUserDTO(ctx, queries, target, RelationSelf)
	if err != nil {
		return nil, err
	}
	return &pb.UpdateUserProfileResponse{User: dto}, nil
}

// HandleSetMusicPreferences updates music genre and artist affinities.
func (h *ProfileCommandHandler) HandleSetMusicPreferences(ctx context.Context, req *pb.SetMusicPreferencesRequest) (*pb.SetMusicPreferencesResponse, error) {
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

	tx, err := h.tools.Pool.Begin(ctx)
	if err != nil {
		return nil, status.Error(codes.Internal, "could not start transaction")
	}
	defer tx.Rollback(ctx)
	queries := db.New(tx)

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
			UserID:        req.GetUserId(),
			DeezerGenreID: p.GetDeezerGenreId(),
			GenreName:     p.GetGenreName(),
			Weight:        int16(p.GetWeight()),
		}); err != nil {
			return nil, status.Error(codes.Internal, "could not save music preferences")
		}
	}
	if err := tx.Commit(ctx); err != nil {
		return nil, status.Error(codes.Internal, "could not save music preferences")
	}

	prefs, err := db.New(h.tools.Pool).ListUserMusicPreferences(ctx, req.GetUserId())
	if err != nil {
		return nil, status.Error(codes.Internal, "could not load music preferences")
	}
	return &pb.SetMusicPreferencesResponse{Preferences: MusicPreferencesDTO(prefs)}, nil
}

// HandleUploadAvatar uploads and resizes a user profile image.
func (h *ProfileCommandHandler) HandleUploadAvatar(ctx context.Context, req *pb.UploadAvatarRequest) (*pb.UploadAvatarResponse, error) {
	if req.GetUserId() <= 0 {
		return nil, status.Error(codes.InvalidArgument, "user_id is required")
	}
	ext, err := ValidAvatarUpload(req.GetContentType(), req.GetImageData())
	if err != nil {
		return nil, err
	}

	queries := db.New(h.tools.Pool)
	target, err := queries.GetUserByID(ctx, req.GetUserId())
	if err != nil {
		return nil, DatabaseError(err, "user not found")
	}

	thumb, err := h.tools.Images.Resize(ctx, req.GetImageData(), AvatarSize, AvatarSize)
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
	if err := h.tools.Media.Save(originalKey, req.GetImageData()); err != nil {
		return nil, status.Error(codes.Internal, "could not save image")
	}
	if err := h.tools.Media.Save(thumbKey, thumb); err != nil {
		return nil, status.Error(codes.Internal, "could not save image")
	}

	previousProfile, err := queries.GetUserProfile(ctx, req.GetUserId())
	if err != nil && !errors.Is(err, pgx.ErrNoRows) {
		return nil, status.Error(codes.Internal, "could not load profile")
	}
	var previousAvatar pgtype.Int8
	if err == nil {
		previousAvatar = previousProfile.AvatarImageID
	}

	staleFiles, err := h.repo.SetAvatar(ctx, repositories.AvatarUpload{
		UserID:                req.GetUserId(),
		ContentType:           req.GetContentType(),
		OriginalKey:           originalKey,
		OriginalSize:          len(req.GetImageData()),
		ThumbKey:              thumbKey,
		ThumbSize:             len(thumb),
		ThumbPixels:           AvatarSize,
		PreviousAvatarImageID: previousAvatar,
	})
	if err != nil {
		return nil, TranslateProfileError(err)
	}

	for _, key := range staleFiles {
		h.tools.Media.Delete(key)
	}

	dto, err := BuildUserDTO(ctx, queries, target, RelationSelf)
	if err != nil {
		return nil, err
	}
	return &pb.UploadAvatarResponse{User: dto}, nil
}

// HandleDeleteAvatar removes the user's avatar.
func (h *ProfileCommandHandler) HandleDeleteAvatar(ctx context.Context, req *pb.DeleteAvatarRequest) (*pb.DeleteAvatarResponse, error) {
	if req.GetUserId() <= 0 {
		return nil, status.Error(codes.InvalidArgument, "user_id is required")
	}
	queries := db.New(h.tools.Pool)

	target, err := queries.GetUserByID(ctx, req.GetUserId())
	if err != nil {
		return nil, DatabaseError(err, "user not found")
	}

	profile, err := queries.GetUserProfile(ctx, req.GetUserId())
	if err != nil && !errors.Is(err, pgx.ErrNoRows) {
		return nil, status.Error(codes.Internal, "could not load profile")
	}
	var currentAvatar pgtype.Int8
	if err == nil {
		currentAvatar = profile.AvatarImageID
	}

	staleFiles, err := h.repo.ClearAvatar(ctx, req.GetUserId(), currentAvatar)
	if err != nil {
		return nil, status.Error(codes.Internal, "could not remove avatar")
	}
	for _, key := range staleFiles {
		h.tools.Media.Delete(key)
	}

	dto, err := BuildUserDTO(ctx, queries, target, RelationSelf)
	if err != nil {
		return nil, err
	}
	return &pb.DeleteAvatarResponse{User: dto}, nil
}
