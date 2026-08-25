package music_provider

import (
	"context"

	pb "example.com/music-app/gen/go/music_room/v1"
)

// MusicProviderServer implements the pb.MusicProviderServiceServer interface.
type MusicProviderServer struct {
	pb.UnimplementedMusicProviderServiceServer
	deezer *DeezerClient
}

func NewMusicProviderServer(deezer *DeezerClient) *MusicProviderServer {
	if deezer == nil {
		deezer = NewDeezerClient()
	}

	return &MusicProviderServer{
		deezer: deezer,
	}
}

// -----------------------------------------------------------------------------
// Unary RPCs
// -----------------------------------------------------------------------------

func (s *MusicProviderServer) GetSong(ctx context.Context, req *pb.GetSongRequest) (*pb.GetSongResponse, error) {
	track, err := s.deezer.GetTrack(ctx, req.GetId())
	if err != nil {
		return nil, err
	}

	return &pb.GetSongResponse{Song: track}, nil
}

func (s *MusicProviderServer) SearchSongs(ctx context.Context, req *pb.SearchSongsRequest) (*pb.SearchSongsResponse, error) {
	songs, err := s.deezer.SearchTracks(ctx, req.GetQuery())
	if err != nil {
		return nil, err
	}

	return &pb.SearchSongsResponse{Songs: songs}, nil
}
