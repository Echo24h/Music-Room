package queries

import (
	"context"

	db "example.com/music-app/db/sqlc"
	pb "example.com/music-app/gen/go/music_room/v1"
	"example.com/music-app/internal/handlers/delegation/commands"
	"example.com/music-app/internal/toolbox"
	"google.golang.org/grpc/codes"
	"google.golang.org/grpc/status"
)

// DeviceQueryHandler handles queries for user devices and delegation licenses.
type DeviceQueryHandler struct {
	tools *toolbox.Toolbox
}

// NewDeviceQueryHandler constructs a new DeviceQueryHandler.
func NewDeviceQueryHandler(tools *toolbox.Toolbox) *DeviceQueryHandler {
	return &DeviceQueryHandler{tools: tools}
}

// HandleListMyDevices lists all active devices registered to the user.
func (h *DeviceQueryHandler) HandleListMyDevices(ctx context.Context, req *pb.ListMyDevicesRequest) (*pb.ListMyDevicesResponse, error) {
	if req.GetUserId() <= 0 {
		return nil, status.Error(codes.InvalidArgument, "user_id is required")
	}
	devices, err := db.New(h.tools.Pool).ListDevicesByUser(ctx, req.GetUserId())
	if err != nil {
		return nil, commands.DatabaseError(err)
	}
	dtos := make([]*pb.DeviceDTO, len(devices))
	for i, d := range devices {
		dtos[i] = commands.DeviceDTO(d)
	}
	return &pb.ListMyDevicesResponse{Devices: dtos}, nil
}

// HandleListDeviceControlLicenses lists active control licenses for a device.
func (h *DeviceQueryHandler) HandleListDeviceControlLicenses(ctx context.Context, req *pb.ListDeviceControlLicensesRequest) (*pb.ListDeviceControlLicensesResponse, error) {
	if req.GetDeviceId() <= 0 {
		return nil, status.Error(codes.InvalidArgument, "device_id is required")
	}
	queries := db.New(h.tools.Pool)
	licenses, err := queries.ListDeviceControlLicensesByDevice(ctx, req.GetDeviceId())
	if err != nil {
		return nil, commands.DatabaseError(err)
	}
	dtos := make([]*pb.DeviceControlLicenseDTO, len(licenses))
	for i, l := range licenses {
		dtos[i] = commands.LicenseDTO(l)
	}
	return &pb.ListDeviceControlLicensesResponse{Licenses: dtos}, nil
}
