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
			log.Printf("[Dobermann PlaylistSync] unexpected message type received: %T", msg)
			continue
		}

		switch payload := event.GetPayload().(type) {
		case *pb.PlaylistStreamEvent_AddSong:
			key := payload.AddSong.GetFractionalKey()
			if key == "" && payload.AddSong.GetTrackPayload() != nil {
				key = payload.AddSong.GetTrackPayload().GetFractionalKey()
			}
			log.Printf("[Dobermann PlaylistSync] --> RECEIVED AddSong: playlist_id=%s track_id=%s key=%s client_id=%s",
				payload.AddSong.GetPlaylistPublicId(), payload.AddSong.GetTrackId(), key, payload.AddSong.GetClientId())
			if _, err := s.handler.HandleAddSongToPlaylist(ctx, payload.AddSong); err != nil {
				log.Printf("[Dobermann PlaylistSync] <-- REJECTED AddSong: playlist_id=%s track_id=%s err=%v",
					payload.AddSong.GetPlaylistPublicId(), payload.AddSong.GetTrackId(), err)
			} else {
				log.Printf("[Dobermann PlaylistSync] <-- ACCEPTED AddSong: playlist_id=%s track_id=%s key=%s",
					payload.AddSong.GetPlaylistPublicId(), payload.AddSong.GetTrackId(), key)
			}
		case *pb.PlaylistStreamEvent_RemoveSong:
			log.Printf("[Dobermann PlaylistSync] --> RECEIVED RemoveSong: playlist_id=%s track_id=%s song_id=%s",
				payload.RemoveSong.GetPlaylistPublicId(), payload.RemoveSong.GetTrackId(), payload.RemoveSong.GetPlaylistSongId())
			if _, err := s.handler.HandleRemoveSongFromPlaylist(ctx, payload.RemoveSong); err != nil {
				log.Printf("[Dobermann PlaylistSync] <-- REJECTED RemoveSong: playlist_id=%s track_id=%s err=%v",
					payload.RemoveSong.GetPlaylistPublicId(), payload.RemoveSong.GetTrackId(), err)
			} else {
				log.Printf("[Dobermann PlaylistSync] <-- ACCEPTED RemoveSong: playlist_id=%s track_id=%s",
					payload.RemoveSong.GetPlaylistPublicId(), payload.RemoveSong.GetTrackId())
			}
		case *pb.PlaylistStreamEvent_ReorderSong:
			log.Printf("[Dobermann PlaylistSync] --> RECEIVED ReorderSong: playlist_id=%s track_id=%s new_key=%s",
				payload.ReorderSong.GetPlaylistPublicId(), payload.ReorderSong.GetTrackId(), payload.ReorderSong.GetFractionalKey())
			if _, err := s.handler.HandleReorderPlaylistSong(ctx, payload.ReorderSong); err != nil {
				log.Printf("[Dobermann PlaylistSync] <-- REJECTED ReorderSong: playlist_id=%s track_id=%s err=%v",
					payload.ReorderSong.GetPlaylistPublicId(), payload.ReorderSong.GetTrackId(), err)
			} else {
				log.Printf("[Dobermann PlaylistSync] <-- ACCEPTED ReorderSong: playlist_id=%s track_id=%s key=%s",
					payload.ReorderSong.GetPlaylistPublicId(), payload.ReorderSong.GetTrackId(), payload.ReorderSong.GetFractionalKey())
			}
		case *pb.PlaylistStreamEvent_RenamePlaylist:
			log.Printf("[Dobermann PlaylistSync] --> RECEIVED RenamePlaylist: playlist_id=%s name=%s",
				payload.RenamePlaylist.GetPlaylistPublicId(), payload.RenamePlaylist.GetName())
			if _, err := s.handler.HandleRenamePlaylist(ctx, payload.RenamePlaylist); err != nil {
				log.Printf("[Dobermann PlaylistSync] <-- REJECTED RenamePlaylist: playlist_id=%s err=%v",
					payload.RenamePlaylist.GetPlaylistPublicId(), err)
			} else {
				log.Printf("[Dobermann PlaylistSync] <-- ACCEPTED RenamePlaylist: playlist_id=%s",
					payload.RenamePlaylist.GetPlaylistPublicId())
			}
		case *pb.PlaylistStreamEvent_SetVisibility:
			log.Printf("[Dobermann PlaylistSync] --> RECEIVED SetVisibility: playlist_id=%s visibility=%s",
				payload.SetVisibility.GetPlaylistPublicId(), payload.SetVisibility.GetVisibility())
			if _, err := s.handler.HandleSetPlaylistVisibility(ctx, payload.SetVisibility); err != nil {
				log.Printf("[Dobermann PlaylistSync] <-- REJECTED SetVisibility: playlist_id=%s err=%v",
					payload.SetVisibility.GetPlaylistPublicId(), err)
			} else {
				log.Printf("[Dobermann PlaylistSync] <-- ACCEPTED SetVisibility: playlist_id=%s",
					payload.SetVisibility.GetPlaylistPublicId())
			}
		case *pb.PlaylistStreamEvent_SetLicense:
			log.Printf("[Dobermann PlaylistSync] --> RECEIVED SetLicense: playlist_id=%s license=%v",
				payload.SetLicense.GetPlaylistPublicId(), payload.SetLicense.GetEditLicense())
			if _, err := s.handler.HandleSetPlaylistEditLicense(ctx, payload.SetLicense); err != nil {
				log.Printf("[Dobermann PlaylistSync] <-- REJECTED SetLicense: playlist_id=%s err=%v",
					payload.SetLicense.GetPlaylistPublicId(), err)
			} else {
				log.Printf("[Dobermann PlaylistSync] <-- ACCEPTED SetLicense: playlist_id=%s",
					payload.SetLicense.GetPlaylistPublicId())
			}
		}

		// Echo ACK event back on stream
		if err := stream.Send(event); err != nil {
			return err
		}
	}
}
