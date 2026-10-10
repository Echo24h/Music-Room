package commands

import (
	"context"

	db "example.com/music-app/db/sqlc"
	pb "example.com/music-app/gen/go/music_room/v1"
	"example.com/music-app/internal/repositories"
	"example.com/music-app/internal/toolbox"
	"google.golang.org/grpc/codes"
	"google.golang.org/grpc/status"
)

// MembershipCommandHandler manages invitations and voting licenses for events.
type MembershipCommandHandler struct {
	tools *toolbox.Toolbox
	repo  *repositories.EventRepository
}

// NewMembershipCommandHandler creates a new MembershipCommandHandler.
func NewMembershipCommandHandler(tools *toolbox.Toolbox, repo *repositories.EventRepository) *MembershipCommandHandler {
	return &MembershipCommandHandler{tools: tools, repo: repo}
}

// HandleInvite invites a user to the event.
func (h *MembershipCommandHandler) HandleInvite(ctx context.Context, req *pb.InviteToEventRequest) (*pb.InviteToEventResponse, error) {
	if req.GetEventId() <= 0 || req.GetInviterUserId() <= 0 || req.GetInviteeUserId() <= 0 {
		return nil, status.Error(codes.InvalidArgument, "event_id, inviter_user_id and invitee_user_id are required")
	}
	if err := h.repo.AddMember(ctx, req.GetEventId(), req.GetInviteeUserId()); err != nil {
		return nil, DatabaseError(err)
	}
	return &pb.InviteToEventResponse{}, nil
}

// HandleSetVoteLicense modifies the voting license of an event.
func (h *MembershipCommandHandler) HandleSetVoteLicense(ctx context.Context, req *pb.SetEventVoteLicenseRequest) (*pb.SetEventVoteLicenseResponse, error) {
	if req.GetEventId() <= 0 {
		return nil, status.Error(codes.InvalidArgument, "event_id is required")
	}
	license, err := ValidVoteLicense(req.GetVoteLicense())
	if err != nil {
		return nil, err
	}
	venueLatitude := OptionalNumeric(req.GetVenueLatitude())
	venueLongitude := OptionalNumeric(req.GetVenueLongitude())
	windowStart, err := ParseVoteWindowTime(req.GetVoteWindowStart())
	if err != nil {
		return nil, err
	}
	windowEnd, err := ParseVoteWindowTime(req.GetVoteWindowEnd())
	if err != nil {
		return nil, err
	}
	if license == string(db.VoteLicenseLocationTime) {
		hasVenue := venueLatitude.Valid && venueLongitude.Valid && req.GetVenueRadiusMeters() > 0
		hasWindow := windowStart.Valid && windowEnd.Valid && req.GetVoteWindowTimezone() != ""
		if err := RequireVenueAndWindow(hasVenue, hasWindow); err != nil {
			return nil, err
		}
	}

	updated, err := h.repo.SetVoteLicense(ctx, db.SetEventVoteLicenseParams{
		ID:                 req.GetEventId(),
		VoteLicense:        db.VoteLicense(license),
		VenueLatitude:      venueLatitude,
		VenueLongitude:     venueLongitude,
		VenueRadiusMeters:  req.GetVenueRadiusMeters(),
		VoteWindowStart:    windowStart,
		VoteWindowEnd:      windowEnd,
		VoteWindowTimezone: req.GetVoteWindowTimezone(),
	})
	if err != nil {
		return nil, DatabaseError(err)
	}
	return &pb.SetEventVoteLicenseResponse{Event: EventDTO(updated)}, nil
}
