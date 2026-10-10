package playlist

import (
	"context"

	dobermann_gen "example.com/music-app/gen/dobermann_gen"
	pb "example.com/music-app/gen/go/music_room/v1"
	"example.com/music-app/internal/handlers/playlist/commands"
	"example.com/music-app/internal/handlers/playlist/queries"
	"example.com/music-app/internal/repositories"
	"example.com/music-app/internal/toolbox"
	"github.com/TomWeimer/Dobermann"
)

var _ dobermann_gen.PlaylistServiceHandlers = (*Handler)(nil)

// Handler implements dobermann_gen.PlaylistServiceHandlers, delegating to specialized command and query handlers.
type Handler struct {
	tools *toolbox.Toolbox

	// Commands
	addSongHandler        *commands.AddSongHandler
	removeSongHandler     *commands.RemoveSongHandler
	reorderSongHandler    *commands.ReorderSongHandler
	createPlaylistHandler *commands.CreatePlaylistHandler
	setVisibilityHandler  *commands.SetVisibilityHandler
	setEditLicenseHandler *commands.SetEditLicenseHandler
	renamePlaylistHandler *commands.RenamePlaylistHandler
	deletePlaylistHandler *commands.DeletePlaylistHandler
	membershipHandler     *commands.MembershipHandler
	coverHandler          *commands.CoverHandler

	// Queries
	getPlaylistHandler   *queries.GetPlaylistHandler
	listPlaylistsHandler *queries.ListPlaylistsHandler
	opsSinceHandler      *queries.ListPlaylistOpsSinceHandler

	// Streaming
	streamer *StreamSynchronizer
}

// NewHandler constructs a unified Playlist service handler with all decoupled sub-handlers.
func NewHandler(tools *toolbox.Toolbox, repo *repositories.PlaylistRepository) *Handler {
	h := &Handler{
		tools: tools,

		addSongHandler:        commands.NewAddSongHandler(tools),
		removeSongHandler:     commands.NewRemoveSongHandler(tools),
		reorderSongHandler:    commands.NewReorderSongHandler(tools),
		createPlaylistHandler: commands.NewCreatePlaylistHandler(tools),
		setVisibilityHandler:  commands.NewSetVisibilityHandler(tools),
		setEditLicenseHandler: commands.NewSetEditLicenseHandler(tools),
		renamePlaylistHandler: commands.NewRenamePlaylistHandler(tools),
		deletePlaylistHandler: commands.NewDeletePlaylistHandler(tools),
		membershipHandler:     commands.NewMembershipHandler(tools, repo),
		coverHandler:          commands.NewCoverHandler(tools, repo),

		getPlaylistHandler:   queries.NewGetPlaylistHandler(tools),
		listPlaylistsHandler: queries.NewListPlaylistsHandler(tools),
		opsSinceHandler:      queries.NewListPlaylistOpsSinceHandler(tools),
	}
	h.streamer = NewStreamSynchronizer(h)
	return h
}

// HandleSynchronizePlaylist coordinates real-time synchronization over Dobermann WebSocket / stream.
func (h *Handler) HandleSynchronizePlaylist(ctx context.Context, stream dobermann.FeatureStream) error {
	return h.streamer.Synchronize(ctx, stream)
}

// HandleCreatePlaylist delegates to CreatePlaylistHandler.
func (h *Handler) HandleCreatePlaylist(ctx context.Context, req *pb.CreatePlaylistRequest) (*pb.CreatePlaylistResponse, error) {
	return h.createPlaylistHandler.Handle(ctx, req)
}

// HandleSetPlaylistVisibility delegates to SetVisibilityHandler.
func (h *Handler) HandleSetPlaylistVisibility(ctx context.Context, req *pb.SetPlaylistVisibilityRequest) (*pb.SetPlaylistVisibilityResponse, error) {
	return h.setVisibilityHandler.Handle(ctx, req)
}

// HandleSetPlaylistEditLicense delegates to SetEditLicenseHandler.
func (h *Handler) HandleSetPlaylistEditLicense(ctx context.Context, req *pb.SetPlaylistEditLicenseRequest) (*pb.SetPlaylistEditLicenseResponse, error) {
	return h.setEditLicenseHandler.Handle(ctx, req)
}

// HandleRenamePlaylist delegates to RenamePlaylistHandler.
func (h *Handler) HandleRenamePlaylist(ctx context.Context, req *pb.RenamePlaylistRequest) (*pb.RenamePlaylistResponse, error) {
	return h.renamePlaylistHandler.Handle(ctx, req)
}

// HandleSetPlaylistMemberRole delegates to MembershipHandler.
func (h *Handler) HandleSetPlaylistMemberRole(ctx context.Context, req *pb.SetPlaylistMemberRoleRequest) (*pb.SetPlaylistMemberRoleResponse, error) {
	return h.membershipHandler.HandleSetMemberRole(ctx, req)
}

// HandleAddSongToPlaylist delegates to AddSongHandler.
func (h *Handler) HandleAddSongToPlaylist(ctx context.Context, req *pb.AddSongToPlaylistRequest) (*pb.AddSongToPlaylistResponse, error) {
	return h.addSongHandler.Handle(ctx, req)
}

// HandleRemoveSongFromPlaylist delegates to RemoveSongHandler.
func (h *Handler) HandleRemoveSongFromPlaylist(ctx context.Context, req *pb.RemoveSongFromPlaylistRequest) (*pb.RemoveSongFromPlaylistResponse, error) {
	return h.removeSongHandler.Handle(ctx, req)
}

// HandleMoveSongInPlaylist delegates to ReorderSongHandler.
func (h *Handler) HandleMoveSongInPlaylist(ctx context.Context, req *pb.MoveSongInPlaylistRequest) (*pb.MoveSongInPlaylistResponse, error) {
	return h.reorderSongHandler.HandleMoveSong(ctx, req)
}

// HandleReorderPlaylistSong delegates to ReorderSongHandler.
func (h *Handler) HandleReorderPlaylistSong(ctx context.Context, req *pb.ReorderPlaylistSongRequest) (*pb.ReorderPlaylistSongResponse, error) {
	return h.reorderSongHandler.Handle(ctx, req)
}

// HandleGetPlaylist delegates to GetPlaylistHandler.
func (h *Handler) HandleGetPlaylist(ctx context.Context, req *pb.GetPlaylistRequest) (*pb.GetPlaylistResponse, error) {
	return h.getPlaylistHandler.Handle(ctx, req)
}

// HandleListPlaylists delegates to ListPlaylistsHandler.
func (h *Handler) HandleListPlaylists(ctx context.Context, req *pb.ListPlaylistsRequest) (*pb.ListPlaylistsResponse, error) {
	return h.listPlaylistsHandler.Handle(ctx, req)
}

// HandleDeletePlaylist delegates to DeletePlaylistHandler.
func (h *Handler) HandleDeletePlaylist(ctx context.Context, req *pb.DeletePlaylistRequest) (*pb.DeletePlaylistResponse, error) {
	return h.deletePlaylistHandler.Handle(ctx, req)
}

// HandleTransferPlaylistOwnership delegates to MembershipHandler.
func (h *Handler) HandleTransferPlaylistOwnership(ctx context.Context, req *pb.TransferPlaylistOwnershipRequest) (*pb.TransferPlaylistOwnershipResponse, error) {
	return h.membershipHandler.HandleTransferOwnership(ctx, req)
}

// HandleInviteToPlaylist delegates to MembershipHandler.
func (h *Handler) HandleInviteToPlaylist(ctx context.Context, req *pb.InviteToPlaylistRequest) (*pb.InviteToPlaylistResponse, error) {
	return h.membershipHandler.HandleInvite(ctx, req)
}

// HandleSetPlaylistCover delegates to CoverHandler.
func (h *Handler) HandleSetPlaylistCover(ctx context.Context, req *pb.SetPlaylistCoverRequest) (*pb.SetPlaylistCoverResponse, error) {
	return h.coverHandler.HandleSetCover(ctx, req)
}

// HandleDeletePlaylistCover delegates to CoverHandler.
func (h *Handler) HandleDeletePlaylistCover(ctx context.Context, req *pb.DeletePlaylistCoverRequest) (*pb.DeletePlaylistCoverResponse, error) {
	return h.coverHandler.HandleDeleteCover(ctx, req)
}

// HandleListPlaylistOpsSince delegates to ListPlaylistOpsSinceHandler.
func (h *Handler) HandleListPlaylistOpsSince(ctx context.Context, req *pb.ListPlaylistOpsSinceRequest) (*pb.ListPlaylistOpsSinceResponse, error) {
	return h.opsSinceHandler.Handle(ctx, req)
}
