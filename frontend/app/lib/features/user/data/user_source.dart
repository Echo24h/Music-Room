import 'package:app/core/mapping/user.mapping.dart';
import 'package:app/core/models/user/profile_update.dart';
import 'package:app/core/network/app_network.dart';
import 'package:app/core/sources/grpc_source.dart';
import 'package:app/features/user/data/commands/user_grpc_commands.dart';
import 'package:app/gen/music_room/v1/services/user_service.pbgrpc.dart';

/// What the app needs from UserService. An interface so stores can be tested
/// without a channel.
abstract interface class UserApi {
  /// Writes the non-null fields of [profile] for the signed-in user. The
  /// server checks [userPublicId] against the session.
  Future<void> updateProfile(String userPublicId, ProfileUpdate profile);
}

/// Native gRPC implementation of [UserApi]. Built with the network's
/// interceptors, so the session token is attached.
class UserGrpcSource extends GrpcSource<void, UserServiceClient> implements UserApi {
  @override
  final UserServiceClient client;

  UserGrpcSource(super.channel, super.interceptors)
      : client = UserServiceClient(channel, interceptors: interceptors);

  static UserGrpcSource from(AppNetwork appNetwork) =>
      GrpcSource.create(appNetwork, UserGrpcSource.new);

  @override
  Future<void> updateProfile(String userPublicId, ProfileUpdate profile) async {
    await UpdateUserProfileCommand(profile.toRequest(userPublicId))(client);
  }
}
