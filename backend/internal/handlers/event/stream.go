package event

import (
	"context"
	"log"

	pb "example.com/music-app/gen/go/music_room/v1"
	"example.com/music-app/internal/handlers/event/commands"
	"github.com/TomWeimer/Dobermann"
)

// StreamSynchronizer handles real-time bidirectional event streaming via Dobermann.
type StreamSynchronizer struct {
	queue    *commands.QueueCommandHandler
	playback *commands.PlaybackCommandHandler
}

// NewStreamSynchronizer creates a new StreamSynchronizer.
func NewStreamSynchronizer(queue *commands.QueueCommandHandler, playback *commands.PlaybackCommandHandler) *StreamSynchronizer {
	return &StreamSynchronizer{queue: queue, playback: playback}
}

// Synchronize runs the Dobermann stream synchronization loop.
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

		ev, ok := msg.(*pb.EventStreamEvent)
		if !ok {
			log.Printf("[EventSync] unexpected message type: %T", msg)
			continue
		}

		switch payload := ev.GetPayload().(type) {
		case *pb.EventStreamEvent_SuggestSong:
			if _, err := s.queue.HandleSuggestSong(ctx, payload.SuggestSong); err != nil {
				log.Printf("[EventSync] suggest song error: %v", err)
			}
		case *pb.EventStreamEvent_CastVote:
			if _, err := s.queue.HandleCastVote(ctx, payload.CastVote); err != nil {
				log.Printf("[EventSync] cast vote error: %v", err)
			}
		case *pb.EventStreamEvent_RemoveQueueEntry:
			if _, err := s.queue.HandleRemoveQueueEntry(ctx, payload.RemoveQueueEntry); err != nil {
				log.Printf("[EventSync] remove queue entry error: %v", err)
			}
		case *pb.EventStreamEvent_SetPlayback:
			if _, err := s.playback.HandleSetPlayback(ctx, payload.SetPlayback); err != nil {
				log.Printf("[EventSync] set playback error: %v", err)
			}
		case *pb.EventStreamEvent_PlayNext:
			if _, err := s.playback.HandlePlayNext(ctx, payload.PlayNext); err != nil {
				log.Printf("[EventSync] play next error: %v", err)
			}
		}

		if err := stream.Send(ev); err != nil {
			return err
		}
	}
}
