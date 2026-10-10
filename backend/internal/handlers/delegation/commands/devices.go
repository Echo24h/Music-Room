package commands

import (
	"context"
	"errors"

	db "example.com/music-app/db/sqlc"
	pb "example.com/music-app/gen/go/music_room/v1"
	"example.com/music-app/internal/repositories"
	"example.com/music-app/internal/toolbox"
	"github.com/jackc/pgx/v5"
	"github.com/jackc/pgx/v5/pgconn"
	"google.golang.org/grpc/codes"
	"google.golang.org/grpc/status"
)

// DeviceCommandHandler handles device registration, control granting, and revoking.
type DeviceCommandHandler struct {
	tools *toolbox.Toolbox
	repo  *repositories.DelegationRepository
}

// NewDeviceCommandHandler constructs a new DeviceCommandHandler.
func NewDeviceCommandHandler(tools *toolbox.Toolbox, repo *repositories.DelegationRepository) *DeviceCommandHandler {
	return &DeviceCommandHandler{tools: tools, repo: repo}
}

// HandleRegisterDevice associates a device with the user account.
func (h *DeviceCommandHandler) HandleRegisterDevice(ctx context.Context, req *pb.RegisterDeviceRequest) (*pb.RegisterDeviceResponse, error) {
	if req.GetUserId() <= 0 || req.GetDeviceIdentifier() == "" || req.GetName() == "" {
		return nil, status.Error(codes.InvalidArgument, "user_id, device_identifier and name are required")
	}
	platform, err := ValidPlatform(req.GetPlatform())
	if err != nil {
		return nil, err
	}
	device, err := h.repo.RegisterDevice(ctx, db.UpsertDeviceParams{
		UserID:           req.GetUserId(),
		DeviceIdentifier: req.GetDeviceIdentifier(),
		Name:             req.GetName(),
		Platform:         platform,
	})
	if err != nil {
		return nil, DatabaseError(err)
	}
	return &pb.RegisterDeviceResponse{Device: DeviceDTO(device)}, nil
}

// HandleGrantDeviceControl grants playback control of a device to a friend.
func (h *DeviceCommandHandler) HandleGrantDeviceControl(ctx context.Context, req *pb.GrantDeviceControlRequest) (*pb.GrantDeviceControlResponse, error) {
	if req.GetDeviceId() <= 0 || req.GetGranterUserId() <= 0 || req.GetGranteeUserId() <= 0 {
		return nil, status.Error(codes.InvalidArgument, "device_id, granter_user_id and grantee_user_id are required")
	}
	if req.GetGranterUserId() == req.GetGranteeUserId() {
		return nil, status.Error(codes.InvalidArgument, "cannot delegate control to yourself")
	}

	queries := db.New(h.tools.Pool)
	areFriends, err := queries.AreFriends(ctx, db.AreFriendsParams{
		UserID:      req.GetGranterUserId(),
		OtherUserID: req.GetGranteeUserId(),
	})
	if err != nil {
		return nil, DatabaseError(err)
	}
	if !areFriends {
		return nil, status.Error(codes.PermissionDenied, "device control can only be delegated to a friend")
	}

	license, err := h.repo.Grant(ctx, db.GrantDeviceControlParams{
		DeviceID:      req.GetDeviceId(),
		GranteeUserID: req.GetGranteeUserId(),
		GrantedByID:   req.GetGranterUserId(),
		EventID:       req.GetEventId(),
	})
	if err != nil {
		var pgErr *pgconn.PgError
		if errors.As(err, &pgErr) && pgErr.Code == "23505" {
			return nil, status.Error(codes.AlreadyExists, "this friend already controls this device for this scope")
		}
		return nil, DatabaseError(err)
	}
	return &pb.GrantDeviceControlResponse{License: LicenseDTO(license)}, nil
}

// HandleRevokeDeviceControl revokes a previously granted device control delegation.
func (h *DeviceCommandHandler) HandleRevokeDeviceControl(ctx context.Context, req *pb.RevokeDeviceControlRequest) (*pb.RevokeDeviceControlResponse, error) {
	if req.GetDeviceId() <= 0 || req.GetLicenseId() <= 0 || req.GetRevokerUserId() <= 0 {
		return nil, status.Error(codes.InvalidArgument, "device_id, license_id and revoker_user_id are required")
	}
	_, err := h.repo.Revoke(ctx, db.RevokeDeviceControlParams{
		ID:            req.GetLicenseId(),
		DeviceID:      req.GetDeviceId(),
		RevokerUserID: req.GetRevokerUserId(),
	})
	if err != nil {
		if errors.Is(err, pgx.ErrNoRows) {
			return nil, status.Error(codes.NotFound, "no such live delegation for this device")
		}
		return nil, DatabaseError(err)
	}
	return &pb.RevokeDeviceControlResponse{}, nil
}

func DeviceDTO(d db.Device) *pb.DeviceDTO {
	return &pb.DeviceDTO{
		Id:               d.ID,
		PublicId:         d.PublicID.String(),
		UserId:           d.UserID,
		DeviceIdentifier: d.DeviceIdentifier,
		Name:             d.Name,
		Platform:         string(d.Platform),
		IsActive:         d.IsActive,
	}
}

func LicenseDTO(l db.DeviceControlLicense) *pb.DeviceControlLicenseDTO {
	return &pb.DeviceControlLicenseDTO{
		Id:            l.ID,
		DeviceId:      l.DeviceID,
		GranteeUserId: l.GranteeUserID,
		GrantedById:   l.GrantedByID,
		EventId:       l.EventID.Int64,
		CreatedAt:     l.CreatedAt.Time.Unix(),
	}
}

func ValidPlatform(value string) (db.DevicePlatform, error) {
	switch value {
	case "ios", "android", "web", "desktop":
		return db.DevicePlatform(value), nil
	default:
		return "", status.Error(codes.InvalidArgument, "platform must be ios, android, web or desktop")
	}
}

func DatabaseError(err error) error {
	if errors.Is(err, pgx.ErrNoRows) {
		return status.Error(codes.NotFound, "device or license not found")
	}
	return status.Error(codes.Internal, "delegation database operation failed")
}
