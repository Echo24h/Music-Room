// import 'package:app/core/network/app_network.dart';
// import 'package:grpc/grpc.dart';

// import 'package:app/core/sources/source.dart';
// import 'package:app/core/commands/command_executor.dart';

// /// Abstract base class for gRPC data sources.
// abstract class GrpcSource<T, ClientType> extends DataSource<T>
//     with CommandExecutor<List<T>, ClientType> {
//   final ClientChannel channel;

//   GrpcSource(this.channel);

//   /// Generates gRPC call options with a Bearer authentication token.
//   CallOptions optionsWithAuth(String token) {
//     return CallOptions(metadata: {'Authorization': 'Bearer $token'});
//   }

//   // ---------------------------- Factory ---------------------------------------------------

//   /// Instantiates a [GrpcSource] subtype from [AppNetwork].
//   static S create<S extends GrpcSource>(
//     AppNetwork appNetwork,
//     S Function(ClientChannel channel) sourceFactory,
//   ) =>
//       sourceFactory(appNetwork.grpcService.channel);
// }
