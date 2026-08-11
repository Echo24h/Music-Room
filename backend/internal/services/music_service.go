package services

import (
	"context"

	pb "example.com/music-app/gen/go/app/v1"
	"google.golang.org/grpc"
)

// MusicServer implements the pb.MusicServiceServer interface.
type MusicServer struct {
	pb.UnimplementedMusicServiceServer
}

// -----------------------------------------------------------------------------
// Unary RPCs
// -----------------------------------------------------------------------------

func (s *MusicServer) GetPlaylists(ctx context.Context, req *pb.GetPlaylistsRequest) (*pb.GetPlaylistsResponse, error) {
	_ = ctx
	_ = req

	return &pb.GetPlaylistsResponse{
		Playlists: []*pb.PlaylistDTO{},
	}, nil
}

func (s *MusicServer) GetSong(ctx context.Context, req *pb.GetSongRequest) (*pb.GetSongResponse, error) {
	_ = ctx

	return &pb.GetSongResponse{
		Song: &pb.SongDTO{
			Id:          req.GetId(),
			Title:       "Music Room Demo Track",
			Artist:      "Music Room",
			Duration:    "03:24",
			AlbumArtUrl: "https://example.com/cover.png",
			IsLiked:     false,
		},
	}, nil
}

func (s *MusicServer) GetSongs(ctx context.Context, req *pb.GetSongsRequest) (*pb.GetSongsResponse, error) {
	_ = ctx
	_ = req

	return &pb.GetSongsResponse{
		Songs: []*pb.SongDTO{},
	}, nil
}

func (s *MusicServer) GetSongDetail(ctx context.Context, req *pb.GetSongDetailRequest) (*pb.GetSongDetailResponse, error) {
	_ = ctx
	_ = req

	return &pb.GetSongDetailResponse{}, nil
}

// -----------------------------------------------------------------------------
// Server Streaming RPCs
// -----------------------------------------------------------------------------

func (s *MusicServer) WatchSongs(req *pb.WatchSongsRequest, stream grpc.ServerStreamingServer[pb.WatchSongsResponse]) error {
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

func (s *MusicServer) WatchSongDetail(req *pb.WatchSongDetailRequest, stream grpc.ServerStreamingServer[pb.WatchSongDetailResponse]) error {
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

func (s *MusicServer) SyncSongs(stream grpc.BidiStreamingServer[pb.SyncSongsRequest, pb.SyncSongsResponse]) error {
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

func (s *MusicServer) SyncSongDetail(stream grpc.BidiStreamingServer[pb.SyncSongDetailRequest, pb.SyncSongDetailResponse]) error {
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
