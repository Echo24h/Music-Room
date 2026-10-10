package music_provider

import (
	"context"

	dobermann_gen "example.com/music-app/gen/dobermann_gen"
	pb "example.com/music-app/gen/go/music_room/v1"
	"example.com/music-app/internal/toolbox"
)

var _ dobermann_gen.MusicProviderServiceHandlers = (*Handler)(nil)

// Handler implements MusicProviderService by routing through the unified Toolbox music manager.
type Handler struct {
	tools *toolbox.Toolbox
}

// NewHandler constructs a new MusicProviderService Handler.
func NewHandler(tools *toolbox.Toolbox) *Handler {
	return &Handler{tools: tools}
}

// HandleGetSong fetches metadata for a given track from the music provider.
func (h *Handler) HandleGetSong(ctx context.Context, req *pb.GetSongRequest) (*pb.GetSongResponse, error) {
	track, err := h.tools.Music.Deezer().GetTrack(ctx, req.GetId())
	if err != nil {
		return nil, err
	}
	return &pb.GetSongResponse{Song: track}, nil
}

// HandleSearchSongs searches tracks matching query string from the music provider.
func (h *Handler) HandleSearchSongs(ctx context.Context, req *pb.SearchSongsRequest) (*pb.SearchSongsResponse, error) {
	songs, err := h.tools.Music.Deezer().SearchTracks(ctx, req.GetQuery())
	if err != nil {
		return nil, err
	}
	return &pb.SearchSongsResponse{Songs: songs}, nil
}
