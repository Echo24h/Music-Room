package queries

import (
	"context"

	db "example.com/music-app/db/sqlc"
	pb "example.com/music-app/gen/go/music_room/v1"
	"example.com/music-app/internal/authz"
	"example.com/music-app/internal/handlers/event/commands"
	"example.com/music-app/internal/toolbox"
	"github.com/jackc/pgx/v5/pgtype"
	"google.golang.org/grpc/codes"
	"google.golang.org/grpc/status"
)

// GetEventHandler handles querying event metadata, collections, and member rosters.
type GetEventHandler struct {
	tools *toolbox.Toolbox
}

// NewGetEventHandler creates a new GetEventHandler.
func NewGetEventHandler(tools *toolbox.Toolbox) *GetEventHandler {
	return &GetEventHandler{tools: tools}
}

// HandleGetMusicEvent retrieves detailed event info.
func (h *GetEventHandler) HandleGetMusicEvent(ctx context.Context, req *pb.GetMusicEventRequest) (*pb.GetMusicEventResponse, error) {
	if req.GetId() <= 0 {
		return nil, status.Error(codes.InvalidArgument, "id is required")
	}
	found, err := db.New(h.tools.Pool).GetEventByID(ctx, req.GetId())
	if err != nil {
		return nil, commands.DatabaseError(err)
	}
	return &pb.GetMusicEventResponse{Event: commands.EventDTO(found)}, nil
}

// HandleGetMusicEvents lists events visible to the caller.
func (h *GetEventHandler) HandleGetMusicEvents(ctx context.Context, req *pb.GetMusicEventsRequest) (*pb.GetMusicEventsResponse, error) {
	if req.GetUserId() <= 0 {
		return nil, status.Error(codes.InvalidArgument, "user_id is required")
	}
	publicIDs, err := h.tools.Authz.ListObjects(ctx, authz.UserRef(req.GetUserPublicId()), authz.PermEventView, authz.TypeEvent)
	if err != nil {
		return nil, status.Error(codes.Internal, "could not list visible events")
	}
	if len(publicIDs) == 0 {
		return &pb.GetMusicEventsResponse{Events: []*pb.MusicEventDTO{}}, nil
	}

	ids := make([]pgtype.UUID, 0, len(publicIDs))
	for _, id := range publicIDs {
		var parsed pgtype.UUID
		if err := parsed.Scan(id); err != nil {
			continue
		}
		ids = append(ids, parsed)
	}

	found, err := db.New(h.tools.Pool).GetEventsByPublicIDs(ctx, ids)
	if err != nil {
		return nil, commands.DatabaseError(err)
	}
	events := make([]*pb.MusicEventDTO, len(found))
	for i, e := range found {
		events[i] = commands.EventDTO(e)
	}
	return &pb.GetMusicEventsResponse{Events: events}, nil
}

// HandleListEventMembers returns all users currently attending or invited to the event.
func (h *GetEventHandler) HandleListEventMembers(ctx context.Context, req *pb.ListEventMembersRequest) (*pb.ListEventMembersResponse, error) {
	if req.GetEventId() <= 0 {
		return nil, status.Error(codes.InvalidArgument, "event_id is required")
	}
	rows, err := db.New(h.tools.Pool).ListEventMembers(ctx, req.GetEventId())
	if err != nil {
		return nil, commands.DatabaseError(err)
	}
	members := make([]*pb.EventMemberDTO, len(rows))
	for i, row := range rows {
		members[i] = &pb.EventMemberDTO{
			UserId:      row.UserID,
			DisplayName: row.DisplayName,
			Role:        string(row.Role),
			JoinedAt:    row.JoinedAt.Time.Unix(),
		}
	}
	return &pb.ListEventMembersResponse{Members: members}, nil
}
