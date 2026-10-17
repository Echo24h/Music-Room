import 'package:app/core/commands/categories/grpc_commands.dart';
import 'package:app/gen/music_room/v1/services/delegation_service.pbgrpc.dart';

// One command per DelegationService RPC the app calls. The licence RPCs come
// with the grant / revoke screen (docs/todo.md §4).

class RegisterDeviceCommand extends RpcCallCommand<RegisterDeviceRequest,
    RegisterDeviceResponse, DelegationServiceClient> {
  const RegisterDeviceCommand(super.request);

  @override
  Future<RegisterDeviceResponse> execute(
    DelegationServiceClient client,
    RegisterDeviceRequest request,
  ) =>
      client.registerDevice(request);
}
