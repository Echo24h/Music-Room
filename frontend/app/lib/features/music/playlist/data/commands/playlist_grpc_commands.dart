import 'package:app/core/commands/categories/grpc_commands.dart';
import 'package:app/gen/music_room/v1/services/playlist_service.pbgrpc.dart';

// One command per PlaylistService RPC the app calls. Add the rest as pages need them.

class CreatePlaylistCommand
    extends RpcCallCommand<CreatePlaylistRequest, CreatePlaylistResponse, PlaylistServiceClient> {
  const CreatePlaylistCommand(super.request);

  @override
  Future<CreatePlaylistResponse> execute(
    PlaylistServiceClient client,
    CreatePlaylistRequest request,
  ) =>
      client.createPlaylist(request);
}
