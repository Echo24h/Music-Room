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
			log.Printf("[Dobermann EventSync] unexpected message type: %T", msg)
			continue
		}

		switch payload := ev.GetPayload().(type) {
		case *pb.EventStreamEvent_SuggestSong:
			log.Printf("[Dobermann EventSync] --> RECEIVED SuggestSong: event=%s deezer_song_id=%d queue_entry=%s client_id=%s",
				payload.SuggestSong.GetEventPublicId(), payload.SuggestSong.GetDeezerSongId(), payload.SuggestSong.GetQueueEntryPublicId(), payload.SuggestSong.GetClientId())
			if _, err := s.queue.HandleSuggestSong(ctx, payload.SuggestSong); err != nil {
				log.Printf("[Dobermann EventSync] <-- REJECTED SuggestSong: event=%s deezer_song_id=%d err=%v",
					payload.SuggestSong.GetEventPublicId(), payload.SuggestSong.GetDeezerSongId(), err)
			} else {
				log.Printf("[Dobermann EventSync] <-- ACCEPTED SuggestSong: event=%s deezer_song_id=%d queue_entry=%s",
					payload.SuggestSong.GetEventPublicId(), payload.SuggestSong.GetDeezerSongId(), payload.SuggestSong.GetQueueEntryPublicId())
			}
		case *pb.EventStreamEvent_CastVote:
			log.Printf("[Dobermann EventSync] --> RECEIVED CastVote: event=%s queue_entry=%s user=%s vote_count=%d",
				payload.CastVote.GetEventPublicId(), payload.CastVote.GetQueueEntryPublicId(), payload.CastVote.GetUserPublicId(), payload.CastVote.GetVoteCount())
			if _, err := s.queue.HandleCastVote(ctx, payload.CastVote); err != nil {
				log.Printf("[Dobermann EventSync] <-- REJECTED CastVote: event=%s queue_entry=%s err=%v",
					payload.CastVote.GetEventPublicId(), payload.CastVote.GetQueueEntryPublicId(), err)
			} else {
				log.Printf("[Dobermann EventSync] <-- ACCEPTED CastVote: event=%s queue_entry=%s",
					payload.CastVote.GetEventPublicId(), payload.CastVote.GetQueueEntryPublicId())
			}
		case *pb.EventStreamEvent_RemoveQueueEntry:
			log.Printf("[Dobermann EventSync] --> RECEIVED RemoveQueueEntry: event=%s queue_entry=%s user=%s",
				payload.RemoveQueueEntry.GetEventPublicId(), payload.RemoveQueueEntry.GetQueueEntryPublicId(), payload.RemoveQueueEntry.GetUserPublicId())
			if _, err := s.queue.HandleRemoveQueueEntry(ctx, payload.RemoveQueueEntry); err != nil {
				log.Printf("[Dobermann EventSync] <-- REJECTED RemoveQueueEntry: event=%s queue_entry=%s err=%v",
					payload.RemoveQueueEntry.GetEventPublicId(), payload.RemoveQueueEntry.GetQueueEntryPublicId(), err)
			} else {
				log.Printf("[Dobermann EventSync] <-- ACCEPTED RemoveQueueEntry: event=%s queue_entry=%s",
					payload.RemoveQueueEntry.GetEventPublicId(), payload.RemoveQueueEntry.GetQueueEntryPublicId())
			}
		case *pb.EventStreamEvent_SetPlayback:
			log.Printf("[Dobermann EventSync] --> RECEIVED SetPlayback: event=%s is_paused=%v pos_ms=%d",
				payload.SetPlayback.GetEventPublicId(), payload.SetPlayback.GetIsPaused(), payload.SetPlayback.GetPositionMs())
			if _, err := s.playback.HandleSetPlayback(ctx, payload.SetPlayback); err != nil {
				log.Printf("[Dobermann EventSync] <-- REJECTED SetPlayback: event=%s err=%v",
					payload.SetPlayback.GetEventPublicId(), err)
			} else {
				log.Printf("[Dobermann EventSync] <-- ACCEPTED SetPlayback: event=%s is_paused=%v pos_ms=%d",
					payload.SetPlayback.GetEventPublicId(), payload.SetPlayback.GetIsPaused(), payload.SetPlayback.GetPositionMs())
			}
		case *pb.EventStreamEvent_PlayNext:
			log.Printf("[Dobermann EventSync] --> RECEIVED PlayNext: event=%s", payload.PlayNext.GetEventPublicId())
			if _, err := s.playback.HandlePlayNext(ctx, payload.PlayNext); err != nil {
				log.Printf("[Dobermann EventSync] <-- REJECTED PlayNext: event=%s err=%v", payload.PlayNext.GetEventPublicId(), err)
			} else {
				log.Printf("[Dobermann EventSync] <-- ACCEPTED PlayNext: event=%s", payload.PlayNext.GetEventPublicId())
			}
		}

		if err := stream.Send(ev); err != nil {
			return err
		}
	}
}
