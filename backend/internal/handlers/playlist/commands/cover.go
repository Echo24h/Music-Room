package commands

import (
	"context"
	"errors"

	db "example.com/music-app/db/sqlc"
	pb "example.com/music-app/gen/go/music_room/v1"
	"example.com/music-app/internal/infra/media"
	"example.com/music-app/internal/repositories"
	"example.com/music-app/internal/toolbox"
	"google.golang.org/grpc/codes"
	"google.golang.org/grpc/status"
)

const defaultCoverSize = 512

// CoverHandler coordinates playlist cover updates and deletions.
type CoverHandler struct {
	tools *toolbox.Toolbox
	repo  *repositories.PlaylistRepository
}

// NewCoverHandler creates a new CoverHandler.
func NewCoverHandler(tools *toolbox.Toolbox, repo *repositories.PlaylistRepository) *CoverHandler {
	return &CoverHandler{
		tools: tools,
		repo:  repo,
	}
}

// HandleSetCover uploads a cover, derives thumbnail, and updates playlist cover image row.
func (h *CoverHandler) HandleSetCover(ctx context.Context, req *pb.SetPlaylistCoverRequest) (*pb.SetPlaylistCoverResponse, error) {
	if req.GetPlaylistId() <= 0 || req.GetUserId() <= 0 {
		return nil, status.Error(codes.InvalidArgument, "playlist_id and user_id are required")
	}

	ext, err := validCoverUpload(req.GetContentType(), req.GetImageData())
	if err != nil {
		return nil, err
	}

	queries := db.New(h.tools.Pool)
	current, err := queries.GetPlaylistByID(ctx, req.GetPlaylistId())
	if err != nil {
		return nil, status.Errorf(codes.NotFound, "playlist not found: %v", err)
	}

	if h.tools.Images == nil || h.tools.Media == nil {
		return nil, status.Error(codes.FailedPrecondition, "media services are not initialized")
	}

	thumb, err := h.tools.Images.Resize(ctx, req.GetImageData(), defaultCoverSize, defaultCoverSize)
	if err != nil {
		if errors.Is(err, media.ErrInvalidImage) {
			return nil, status.Error(codes.InvalidArgument, "invalid image data")
		}
		return nil, status.Error(codes.Internal, "could not process image")
	}

	originalKey, err := media.NewObjectKey("playlists", ext)
	if err != nil {
		return nil, status.Error(codes.Internal, "could not generate storage key")
	}
	thumbKey, err := media.NewObjectKey("playlists", "png")
	if err != nil {
		return nil, status.Error(codes.Internal, "could not generate storage key")
	}

	if err := h.tools.Media.Save(originalKey, req.GetImageData()); err != nil {
		return nil, status.Error(codes.Internal, "could not save original image")
	}
	if err := h.tools.Media.Save(thumbKey, thumb); err != nil {
		return nil, status.Error(codes.Internal, "could not save thumbnail image")
	}

	updated, staleFiles, err := h.repo.SetCover(ctx, repositories.PlaylistCoverUpload{
		PlaylistID:           req.GetPlaylistId(),
		OwnerID:              current.OwnerID,
		ContentType:          req.GetContentType(),
		OriginalKey:          originalKey,
		OriginalSize:         len(req.GetImageData()),
		ThumbKey:             thumbKey,
		ThumbSize:            len(thumb),
		ThumbPixels:          defaultCoverSize,
		PreviousCoverImageID: current.CoverImageID,
	})
	if err != nil {
		return nil, status.Errorf(codes.Internal, "failed to persist cover: %v", err)
	}

	for _, key := range staleFiles {
		h.tools.Media.Delete(key)
	}

	return &pb.SetPlaylistCoverResponse{
		Playlist: BuildPlaylistDTO(ctx, queries, updated),
	}, nil
}

// HandleDeleteCover removes the cover associated with a playlist.
func (h *CoverHandler) HandleDeleteCover(ctx context.Context, req *pb.DeletePlaylistCoverRequest) (*pb.DeletePlaylistCoverResponse, error) {
	if req.GetPlaylistId() <= 0 || req.GetUserId() <= 0 {
		return nil, status.Error(codes.InvalidArgument, "playlist_id and user_id are required")
	}

	queries := db.New(h.tools.Pool)
	current, err := queries.GetPlaylistByID(ctx, req.GetPlaylistId())
	if err != nil {
		return nil, status.Errorf(codes.NotFound, "playlist not found: %v", err)
	}

	staleFiles, err := h.repo.ClearCover(ctx, req.GetPlaylistId(), current.OwnerID, current.CoverImageID)
	if err != nil {
		return nil, status.Errorf(codes.Internal, "failed to clear cover: %v", err)
	}

	for _, key := range staleFiles {
		if h.tools.Media != nil {
			h.tools.Media.Delete(key)
		}
	}

	updated, err := queries.GetPlaylistByID(ctx, req.GetPlaylistId())
	if err != nil {
		return nil, status.Errorf(codes.Internal, "failed to reload playlist: %v", err)
	}

	return &pb.DeletePlaylistCoverResponse{
		Playlist: BuildPlaylistDTO(ctx, queries, updated),
	}, nil
}

func validCoverUpload(contentType string, data []byte) (string, error) {
	if len(data) == 0 {
		return "", status.Error(codes.InvalidArgument, "image_data is required")
	}
	if len(data) > media.MaxUploadBytes {
		return "", status.Errorf(codes.InvalidArgument, "image is too large (max %d bytes)", media.MaxUploadBytes)
	}
	switch contentType {
	case "image/jpeg":
		return "jpg", nil
	case "image/png":
		return "png", nil
	case "image/webp":
		return "webp", nil
	default:
		return "", status.Errorf(codes.InvalidArgument, "unsupported content type %q: must be jpeg, png, or webp", contentType)
	}
}
