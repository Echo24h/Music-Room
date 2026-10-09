package music_provider

import (
	"context"

	dobermann_gen "example.com/music-app/gen/dobermann_gen"
	pb "example.com/music-app/gen/go/music_room/v1"
)

var _ dobermann_gen.MusicProviderServiceHandlers = (*Service)(nil)

type Service struct {
	deezer *DeezerClient
}

func NewService(deezer *DeezerClient) *Service {
	if deezer == nil {
		deezer = NewDeezerClient()
	}
	return &Service{
		deezer: deezer,
	}
}

func (s *Service) HandleGetSong(ctx context.Context, req *pb.GetSongRequest) (*pb.GetSongResponse, error) {
	track, err := s.deezer.GetTrack(ctx, req.GetId())
	if err != nil {
		return nil, err
	}
	return &pb.GetSongResponse{Song: track}, nil
}

func (s *Service) HandleSearchSongs(ctx context.Context, req *pb.SearchSongsRequest) (*pb.SearchSongsResponse, error) {
	songs, err := s.deezer.SearchTracks(ctx, req.GetQuery())
	if err != nil {
		return nil, err
	}
	return &pb.SearchSongsResponse{Songs: songs}, nil
}
