package queries

import (
	"context"
	"encoding/json"
	"strings"

	db "example.com/music-app/db/sqlc"
	pb "example.com/music-app/gen/go/music_room/v1"
	"example.com/music-app/internal/toolbox"
	"google.golang.org/grpc/codes"
	"google.golang.org/grpc/status"
)

// ListPlaylistOpsSinceHandler handles replay queries from clients synchronizing their state.
type ListPlaylistOpsSinceHandler struct {
	tools *toolbox.Toolbox
}

// NewListPlaylistOpsSinceHandler creates a new ListPlaylistOpsSinceHandler.
func NewListPlaylistOpsSinceHandler(tools *toolbox.Toolbox) *ListPlaylistOpsSinceHandler {
	return &ListPlaylistOpsSinceHandler{tools: tools}
}

// Handle retrieves event log operations for a playlist aggregate after a given sequence ID.
func (h *ListPlaylistOpsSinceHandler) Handle(ctx context.Context, req *pb.ListPlaylistOpsSinceRequest) (*pb.ListPlaylistOpsSinceResponse, error) {
	playlistPublicID := req.GetPlaylistPublicId()
	if playlistPublicID == "" {
		return nil, status.Error(codes.InvalidArgument, "playlist_public_id is required")
	}

	queries := db.New(h.tools.Pool)
	events, err := queries.ListEventLogsSince(ctx, db.ListEventLogsSinceParams{
		AggregateType:   "Playlist",
		AggregateID:     playlistPublicID,
		SinceSequenceID: req.GetSinceRevision(),
	})
	if err != nil {
		return nil, status.Errorf(codes.Internal, "failed to query event log: %v", err)
	}

	return &pb.ListPlaylistOpsSinceResponse{
		Ops: buildPlaylistOpsDTO(req.GetPlaylistId(), events),
	}, nil
}

func buildPlaylistOpsDTO(playlistID int64, events []db.EventLog) []*pb.PlaylistOpDTO {
	dtos := make([]*pb.PlaylistOpDTO, 0, len(events))
	for _, ev := range events {
		var payloadMap map[string]any
		_ = json.Unmarshal(ev.Payload, &payloadMap)
		actorID, _ := payloadMap["_actor_id"].(float64)
		delete(payloadMap, "_actor_id")
		cleanPayload, _ := json.Marshal(payloadMap)

		opType := ev.EventType
		if strings.HasPrefix(opType, "playlist.") {
			opType = strings.TrimPrefix(opType, "playlist.")
		}

		dtos = append(dtos, &pb.PlaylistOpDTO{
			Id:         ev.ID,
			PlaylistId: playlistID,
			Revision:   ev.SequenceID,
			ActorId:    int64(actorID),
			OpType:     opType,
			Payload:    string(cleanPayload),
			CreatedAt:  ev.CreatedAt.Time.Unix(),
		})
	}
	return dtos
}
