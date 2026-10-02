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
