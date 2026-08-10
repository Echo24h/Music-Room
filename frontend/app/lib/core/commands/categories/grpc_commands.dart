import '../commands.dart';
import 'package:app/core/errors/error_mapper.dart';
import 'package:app/core/errors/domain_errors.dart';
import 'package:app/core/errors/not_implemented_errors.dart';

// -----------------------------------------------------------------------------
// RPC (gRPC) COMMANDS
// -----------------------------------------------------------------------------

abstract class RpcCallCommand<Req, Res, ClientType> extends RemoteCommand<Req, Res, ClientType> {
  const RpcCallCommand(super.request);

  @override
  Future<Res> call(ClientType client) async {
    try {
      final response = await execute(client, request);

      if (response == null) {
        final context = captureContext();
        throw NoResponseError.fromCommand('grpc', context);
      }
      return response;
    } catch (error, stackTrace) {
      throw ErrorMapper.from(error, stackTrace);
    }
  }
}

abstract class RpcWatchCommand<Req, Res, ClientType>
    extends RemoteStreamCommand<Req, Res, ClientType> {
  const RpcWatchCommand(super.request);

  Stream<Res> execute(ClientType client, Req request) => throw const NeedsOverrideError();

  @override
  Stream<Res> call(ClientType client) => execute(client, request);
}

class RpcSyncCommand<Req, Res, ClientType> extends RemoteSyncCommand<Req, Res, ClientType> {
  const RpcSyncCommand(super.requestStream);

  Stream<Res> execute(ClientType client, Stream<Req> actions) => throw const NeedsOverrideError();

  @override
  Stream<Res> call(ClientType client, Stream<Req> actions) => execute(client, actions);
}
