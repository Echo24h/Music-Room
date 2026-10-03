import 'package:app/core/commands/categories/grpc_commands.dart';
import 'package:app/gen/music_room/v1/services/user_service.pbgrpc.dart';

// One command per UserService RPC the app calls. Add the rest as pages need them.

class UpdateUserProfileCommand extends RpcCallCommand<UpdateUserProfileRequest,
    UpdateUserProfileResponse, UserServiceClient> {
  const UpdateUserProfileCommand(super.request);

  @override
  Future<UpdateUserProfileResponse> execute(
    UserServiceClient client,
    UpdateUserProfileRequest request,
  ) =>
      client.updateUserProfile(request);
}

class GetUserCommand
    extends RpcCallCommand<GetUserRequest, GetUserResponse, UserServiceClient> {
  const GetUserCommand(super.request);

  @override
  Future<GetUserResponse> execute(UserServiceClient client, GetUserRequest request) =>
      client.getUser(request);
}

class UploadAvatarCommand
    extends RpcCallCommand<UploadAvatarRequest, UploadAvatarResponse, UserServiceClient> {
  const UploadAvatarCommand(super.request);

  @override
  Future<UploadAvatarResponse> execute(UserServiceClient client, UploadAvatarRequest request) =>
      client.uploadAvatar(request);
}

class DeleteAvatarCommand
    extends RpcCallCommand<DeleteAvatarRequest, DeleteAvatarResponse, UserServiceClient> {
  const DeleteAvatarCommand(super.request);

  @override
  Future<DeleteAvatarResponse> execute(UserServiceClient client, DeleteAvatarRequest request) =>
      client.deleteAvatar(request);
}

class GetFriendsCommand
    extends RpcCallCommand<GetFriendsRequest, GetFriendsResponse, UserServiceClient> {
  const GetFriendsCommand(super.request);

  @override
  Future<GetFriendsResponse> execute(UserServiceClient client, GetFriendsRequest request) =>
      client.getFriends(request);
}
