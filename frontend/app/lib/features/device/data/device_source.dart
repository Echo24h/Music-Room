import 'package:app/core/device/device_info.dart';
import 'package:app/core/network/app_network.dart';
import 'package:app/core/sources/grpc_source.dart';
import 'package:app/features/device/data/commands/device_grpc_commands.dart';
import 'package:app/gen/music_room/v1/services/delegation_service.pbgrpc.dart';

/// What the app needs from DelegationService's device half. An interface so
/// [DeviceStore] can be tested without a channel.
abstract interface class DeviceApi {
  /// Registers (or updates) this install on [userPublicId]'s account and binds
  /// the current session to it. Returns the device's public id.
  Future<String> registerDevice(String userPublicId, String identifier, DeviceInfo device);
}

/// Native gRPC implementation of [DeviceApi]. Built with the network's
/// interceptors: RegisterDevice binds *the calling session*, so it must carry
/// the session token.
class DeviceGrpcSource extends GrpcSource<void, DelegationServiceClient> implements DeviceApi {
  @override
  final DelegationServiceClient client;

  DeviceGrpcSource(super.channel, super.interceptors)
      : client = DelegationServiceClient(channel, interceptors: interceptors);

  static DeviceGrpcSource from(AppNetwork appNetwork) =>
      GrpcSource.create(appNetwork, DeviceGrpcSource.new);

  @override
  Future<String> registerDevice(String userPublicId, String identifier, DeviceInfo device) async {
    final response = await RegisterDeviceCommand(RegisterDeviceRequest(
      userPublicId: userPublicId,
      deviceIdentifier: identifier,
      name: device.name,
      platform: device.platform,
      model: device.model,
      appVersion: device.appVersion,
    ))(client);
    return response.device.publicId;
  }
}
