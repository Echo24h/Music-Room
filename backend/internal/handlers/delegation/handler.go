package delegation

import (
	"context"

	dobermann_gen "example.com/music-app/gen/dobermann_gen"
	pb "example.com/music-app/gen/go/music_room/v1"
	"example.com/music-app/internal/handlers/delegation/commands"
	"example.com/music-app/internal/handlers/delegation/queries"
	"example.com/music-app/internal/repositories"
	"example.com/music-app/internal/toolbox"
)

var _ dobermann_gen.DelegationServiceHandlers = (*Handler)(nil)

// Handler routes DelegationService RPC calls through decoupled commands and queries.
type Handler struct {
	tools *toolbox.Toolbox

	deviceCmd   *commands.DeviceCommandHandler
	deviceQuery *queries.DeviceQueryHandler
}

// NewHandler constructs a DelegationService handler wired with Toolbox and CQRS sub-handlers.
func NewHandler(tools *toolbox.Toolbox, repo *repositories.DelegationRepository) *Handler {
	return &Handler{
		tools:       tools,
		deviceCmd:   commands.NewDeviceCommandHandler(tools, repo),
		deviceQuery: queries.NewDeviceQueryHandler(tools),
	}
}

// HandleRegisterDevice registers or updates a device associated with the user account.
func (h *Handler) HandleRegisterDevice(ctx context.Context, req *pb.RegisterDeviceRequest) (*pb.RegisterDeviceResponse, error) {
	return h.deviceCmd.HandleRegisterDevice(ctx, req)
}

// HandleListMyDevices lists all active devices owned by the user.
func (h *Handler) HandleListMyDevices(ctx context.Context, req *pb.ListMyDevicesRequest) (*pb.ListMyDevicesResponse, error) {
	return h.deviceQuery.HandleListMyDevices(ctx, req)
}

// HandleGrantDeviceControl delegates device playback control to a friend.
func (h *Handler) HandleGrantDeviceControl(ctx context.Context, req *pb.GrantDeviceControlRequest) (*pb.GrantDeviceControlResponse, error) {
	return h.deviceCmd.HandleGrantDeviceControl(ctx, req)
}

// HandleRevokeDeviceControl revokes an active device control delegation.
func (h *Handler) HandleRevokeDeviceControl(ctx context.Context, req *pb.RevokeDeviceControlRequest) (*pb.RevokeDeviceControlResponse, error) {
	return h.deviceCmd.HandleRevokeDeviceControl(ctx, req)
}

// HandleListDeviceControlLicenses lists active control delegations on a device.
func (h *Handler) HandleListDeviceControlLicenses(ctx context.Context, req *pb.ListDeviceControlLicensesRequest) (*pb.ListDeviceControlLicensesResponse, error) {
	return h.deviceQuery.HandleListDeviceControlLicenses(ctx, req)
}
