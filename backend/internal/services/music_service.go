package services

import (
	"context"

	pb "example.com/music-app/gen/go/music_room/v1"
)

// MusicServer implements the pb.MusicServiceServer interface.
type MusicServer struct {
	pb.UnimplementedMusicServiceServer
	deezer *DeezerClient
}

func NewMusicServer(deezer *DeezerClient) *MusicServer {
	if deezer == nil {
		deezer = NewDeezerClient()
	}

	return &MusicServer{
		deezer: deezer,
	}
}

// -----------------------------------------------------------------------------
// Unary RPCs
// -----------------------------------------------------------------------------

func (s *MusicServer) GetPlaylists(ctx context.Context, req *pb.GetPlaylistsRequest) (*pb.GetPlaylistsResponse, error) {
	// playlists, err := s.deezer.GetUserPlaylists(ctx, req.GetUserId())
	// if err != nil {
	// 	return nil, err
	// }

	// return &pb.GetPlaylistsResponse{
	// 	Playlists: playlists,
	// }, nil
	return nil, nil // Placeholder until implemented
}

func (s *MusicServer) GetSong(ctx context.Context, req *pb.GetSongRequest) (*pb.GetSongResponse, error) {
	track, err := s.deezer.GetTrack(ctx, req.GetId())
	if err != nil {
		return nil, err
	}

	return &pb.GetSongResponse{Song: track}, nil
}

func (s *MusicServer) SearchSongs(ctx context.Context, req *pb.SearchSongsRequest) (*pb.SearchSongsResponse, error) {
	songs, err := s.deezer.SearchTracks(ctx, req.GetQuery())
	if err != nil {
		return nil, err
	}

	return &pb.SearchSongsResponse{Songs: songs}, nil
}

func (s *MusicServer) GetSongs(ctx context.Context, req *pb.GetSongsRequest) (*pb.GetSongsResponse, error) {
	// songs, err := s.__.GetPlaylistTracks(ctx, req.GetPlaylistId())
	// if err != nil {
	// 	return nil, err
	// }

	// return &pb.GetSongsResponse{Songs: songs}, nil
	return nil, nil // Placeholder until implemented
}

func (s *MusicServer) GetSongDetail(ctx context.Context, req *pb.GetSongDetailRequest) (*pb.GetSongDetailResponse, error) {
	track, err := s.deezer.GetTrack(ctx, req.GetId())
	if err != nil {
		return nil, err
	}

	return &pb.GetSongDetailResponse{
		SongDetail: &pb.SongDetailDTO{Song: track},
	}, nil
}

// -----------------------------------------------------------------------------
// Server Streaming RPCs
// -----------------------------------------------------------------------------

func (s *MusicServer) WatchSongs(req *pb.WatchSongsRequest, stream pb.MusicService_WatchSongsServer) error {
	_ = req

	// Example stream iteration check
	ctx := stream.Context()
	for {
		select {
		case <-ctx.Done():
			return ctx.Err()
		default:
			// Stream updates here:
			// if err := stream.Send(&pb.WatchSongsResponse{}); err != nil { return err }
			return nil
		}
	}
}

func (s *MusicServer) WatchSongDetail(req *pb.WatchSongDetailRequest, stream pb.MusicService_WatchSongDetailServer) error {
	_ = req

	ctx := stream.Context()
	for {
		select {
		case <-ctx.Done():
			return ctx.Err()
		default:
			// Stream updates here:
			// if err := stream.Send(&pb.WatchSongDetailResponse{}); err != nil { return err }
			return nil
		}
	}
}

// -----------------------------------------------------------------------------
// Bidirectional Streaming RPCs
// -----------------------------------------------------------------------------

func (s *MusicServer) SyncSongs(stream pb.MusicService_SyncSongsServer) error {
	for {
		req, err := stream.Recv()
		if err != nil {
			return err
		}
		_ = req

		// Process sync logic and reply
		if err := stream.Send(&pb.SyncSongsResponse{}); err != nil {
			return err
		}
	}
}

func (s *MusicServer) SyncSongDetail(stream pb.MusicService_SyncSongDetailServer) error {
	for {
		req, err := stream.Recv()
		if err != nil {
			return err
		}
		_ = req

		// Process sync detail logic and reply
		if err := stream.Send(&pb.SyncSongDetailResponse{}); err != nil {
			return err
		}
	}
}
