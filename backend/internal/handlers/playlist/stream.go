package playlist

import (
	"context"
	"log"

	pb "example.com/music-app/gen/go/music_room/v1"
	"github.com/TomWeimer/Dobermann"
)

// StreamSynchronizer coordinates bidirectional streaming of playlist commands and events via Dobermann.
type StreamSynchronizer struct {
	handler *Handler
}

// NewStreamSynchronizer creates a new StreamSynchronizer.
func NewStreamSynchronizer(handler *Handler) *StreamSynchronizer {
	return &StreamSynchronizer{handler: handler}
}

// Synchronize runs the event loop receiving and dispatching stream events.
func (s *StreamSynchronizer) Synchronize(ctx context.Context, stream dobermann.FeatureStream) error {
	for {
		select {
		case <-ctx.Done():
			return ctx.Err()
		default:
		}

		msg, err := stream.Recv()
		if err != nil {
			return err
		}

		event, ok := msg.(*pb.PlaylistStreamEvent)
		if !ok {
			log.Printf("[PlaylistSync] unexpected message type received: %T", msg)
			continue
		}

		switch payload := event.GetPayload().(type) {
		case *pb.PlaylistStreamEvent_AddSong:
			if _, err := s.handler.HandleAddSongToPlaylist(ctx, payload.AddSong); err != nil {
				log.Printf("[PlaylistSync] AddSong error: %v", err)
			}
		case *pb.PlaylistStreamEvent_RemoveSong:
			if _, err := s.handler.HandleRemoveSongFromPlaylist(ctx, payload.RemoveSong); err != nil {
				log.Printf("[PlaylistSync] RemoveSong error: %v", err)
			}
		case *pb.PlaylistStreamEvent_ReorderSong:
			if _, err := s.handler.HandleReorderPlaylistSong(ctx, payload.ReorderSong); err != nil {
				log.Printf("[PlaylistSync] ReorderSong error: %v", err)
			}
		case *pb.PlaylistStreamEvent_RenamePlaylist:
			if _, err := s.handler.HandleRenamePlaylist(ctx, payload.RenamePlaylist); err != nil {
				log.Printf("[PlaylistSync] RenamePlaylist error: %v", err)
			}
		case *pb.PlaylistStreamEvent_SetVisibility:
			if _, err := s.handler.HandleSetPlaylistVisibility(ctx, payload.SetVisibility); err != nil {
				log.Printf("[PlaylistSync] SetVisibility error: %v", err)
			}
		case *pb.PlaylistStreamEvent_SetLicense:
			if _, err := s.handler.HandleSetPlaylistEditLicense(ctx, payload.SetLicense); err != nil {
				log.Printf("[PlaylistSync] SetEditLicense error: %v", err)
			}
		}

		// Echo ACK event back on stream
		if err := stream.Send(event); err != nil {
			return err
		}
	}
}
