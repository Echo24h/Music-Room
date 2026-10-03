package event

import (
	"context"

	db "example.com/music-app/db/sqlc"
	pb "example.com/music-app/gen/go/music_room/v1"
	"google.golang.org/grpc/codes"
	"google.golang.org/grpc/status"
)

// GetEventRecap renvoie le bilan d'un événement : les morceaux joués, dans
// l'ordre, et ses totaux (suggestions, votes, participants, membres). C'est
// l'écran récapitulatif d'un événement passé, mais rien n'empêche de
// l'appeler pendant l'événement : il montre alors ce qui s'est passé jusqu'ici.
// Lecture seule, deux requêtes hors transaction : un bilan légèrement
// incohérent entre les deux (un vote arrivé entre-temps) est sans conséquence.
func (s *Service) GetEventRecap(ctx context.Context, req *pb.GetEventRecapRequest) (*pb.GetEventRecapResponse, error) {
	if req.GetEventId() <= 0 {
		return nil, status.Error(codes.InvalidArgument, "event_id is required")
	}
	queries := db.New(s.pool)
	rows, err := queries.ListEventPlayedEntries(ctx, req.GetEventId())
	if err != nil {
		return nil, databaseError(err)
	}
	totals, err := queries.GetEventRecapTotals(ctx, req.GetEventId())
	if err != nil {
		return nil, databaseError(err)
	}
	played := make([]*pb.EventPlayedSongDTO, len(rows))
	for i, row := range rows {
		played[i] = &pb.EventPlayedSongDTO{
			Song: songDTO(row.Song), VoteCount: int64(row.VoteCount),
			PlayedAt: unixOrZero(row.PlayedAt), Skipped: row.Status == db.QueueEntryStatusSkipped,
			SuggestedByName: row.SuggestedByName,
		}
	}
	return &pb.GetEventRecapResponse{
		Played: played, VotesCast: totals.VotesCast, SongsSuggested: totals.SongsSuggested,
		Participants: totals.Participants, Members: totals.Members,
	}, nil
}
