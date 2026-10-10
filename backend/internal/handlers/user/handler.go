package user

import (
	"context"

	dobermann_gen "example.com/music-app/gen/dobermann_gen"
	pb "example.com/music-app/gen/go/music_room/v1"
	"example.com/music-app/internal/handlers/user/commands"
	"example.com/music-app/internal/handlers/user/queries"
	"example.com/music-app/internal/repositories"
	"example.com/music-app/internal/toolbox"
)

var _ dobermann_gen.UserServiceHandlers = (*Handler)(nil)

// Handler routes UserService RPC calls through decoupled commands and queries.
type Handler struct {
	tools *toolbox.Toolbox

	// Command handlers
	profileCmd *commands.ProfileCommandHandler
	socialCmd  *commands.SocialCommandHandler

	// Query handlers
	profileQuery *queries.ProfileQueryHandler
	socialQuery  *queries.SocialQueryHandler
}

// NewHandler constructs a UserService handler wired with the Toolbox and decoupled CQRS sub-handlers.
func NewHandler(tools *toolbox.Toolbox, repo *repositories.UserRepository) *Handler {
	return &Handler{
		tools:        tools,
		profileCmd:   commands.NewProfileCommandHandler(tools, repo),
		socialCmd:    commands.NewSocialCommandHandler(tools, repo),
		profileQuery: queries.NewProfileQueryHandler(tools),
		socialQuery:  queries.NewSocialQueryHandler(tools),
	}
}

// HandleGetUser retrieves the profile information of a user.
func (h *Handler) HandleGetUser(ctx context.Context, req *pb.GetUserRequest) (*pb.GetUserResponse, error) {
	return h.profileQuery.HandleGetUser(ctx, req)
}

// HandleUpdateUserProfile updates user display name, bio, and other profile details.
func (h *Handler) HandleUpdateUserProfile(ctx context.Context, req *pb.UpdateUserProfileRequest) (*pb.UpdateUserProfileResponse, error) {
	return h.profileCmd.HandleUpdateUserProfile(ctx, req)
}

// HandleSetMusicPreferences updates music genre and artist affinities.
func (h *Handler) HandleSetMusicPreferences(ctx context.Context, req *pb.SetMusicPreferencesRequest) (*pb.SetMusicPreferencesResponse, error) {
	return h.profileCmd.HandleSetMusicPreferences(ctx, req)
}

// HandleUploadAvatar uploads and processes an avatar image.
func (h *Handler) HandleUploadAvatar(ctx context.Context, req *pb.UploadAvatarRequest) (*pb.UploadAvatarResponse, error) {
	return h.profileCmd.HandleUploadAvatar(ctx, req)
}

// HandleDeleteAvatar removes the user's avatar image.
func (h *Handler) HandleDeleteAvatar(ctx context.Context, req *pb.DeleteAvatarRequest) (*pb.DeleteAvatarResponse, error) {
	return h.profileCmd.HandleDeleteAvatar(ctx, req)
}

// HandleGetFriends lists all mutual friends of a user.
func (h *Handler) HandleGetFriends(ctx context.Context, req *pb.GetFriendsRequest) (*pb.GetFriendsResponse, error) {
	return h.socialQuery.HandleGetFriends(ctx, req)
}

// HandleGetFriend returns detailed information about a single friend.
func (h *Handler) HandleGetFriend(ctx context.Context, req *pb.GetFriendRequest) (*pb.GetFriendResponse, error) {
	return h.socialQuery.HandleGetFriend(ctx, req)
}

// HandleSendFriendRequest sends a friend request to another user.
func (h *Handler) HandleSendFriendRequest(ctx context.Context, req *pb.SendFriendRequestRequest) (*pb.SendFriendRequestResponse, error) {
	return h.socialCmd.HandleSendFriendRequest(ctx, req)
}

// HandleListFriendRequests lists inbound and outbound pending friend requests.
func (h *Handler) HandleListFriendRequests(ctx context.Context, req *pb.ListFriendRequestsRequest) (*pb.ListFriendRequestsResponse, error) {
	return h.socialQuery.HandleListFriendRequests(ctx, req)
}

// HandleAcceptFriendRequest accepts a pending friend request.
func (h *Handler) HandleAcceptFriendRequest(ctx context.Context, req *pb.AcceptFriendRequestRequest) (*pb.AcceptFriendRequestResponse, error) {
	return h.socialCmd.HandleAcceptFriendRequest(ctx, req)
}

// HandleDeclineFriendRequest declines a pending friend request.
func (h *Handler) HandleDeclineFriendRequest(ctx context.Context, req *pb.DeclineFriendRequestRequest) (*pb.DeclineFriendRequestResponse, error) {
	return h.socialCmd.HandleDeclineFriendRequest(ctx, req)
}

// HandleBlockUser blocks another user account.
func (h *Handler) HandleBlockUser(ctx context.Context, req *pb.BlockUserRequest) (*pb.BlockUserResponse, error) {
	return h.socialCmd.HandleBlockUser(ctx, req)
}

// HandleUnblockUser removes a block against an account.
func (h *Handler) HandleUnblockUser(ctx context.Context, req *pb.UnblockUserRequest) (*pb.UnblockUserResponse, error) {
	return h.socialCmd.HandleUnblockUser(ctx, req)
}

// HandleListBlockedUsers lists accounts blocked by the user.
func (h *Handler) HandleListBlockedUsers(ctx context.Context, req *pb.ListBlockedUsersRequest) (*pb.ListBlockedUsersResponse, error) {
	return h.socialQuery.HandleListBlockedUsers(ctx, req)
}

// HandleGetUserRelationship returns the mutual relationship state between two users.
func (h *Handler) HandleGetUserRelationship(ctx context.Context, req *pb.GetUserRelationshipRequest) (*pb.GetUserRelationshipResponse, error) {
	return h.profileQuery.HandleGetUserRelationship(ctx, req)
}

// HandleRemoveFriend un-friends an existing friend.
func (h *Handler) HandleRemoveFriend(ctx context.Context, req *pb.RemoveFriendRequest) (*pb.RemoveFriendResponse, error) {
	return h.socialCmd.HandleRemoveFriend(ctx, req)
}

// HandleSearchUsers performs user search by query string.
func (h *Handler) HandleSearchUsers(ctx context.Context, req *pb.SearchUsersRequest) (*pb.SearchUsersResponse, error) {
	return h.profileQuery.HandleSearchUsers(ctx, req)
}
