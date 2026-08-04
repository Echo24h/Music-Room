import 'package:grpc/grpc_or_grpcweb.dart';

import '../../gen/app/v1/contracts.pbgrpc.dart';

class MusicGrpcClient {
  MusicGrpcClient({
    String host = 'localhost',
    int port = 50051,
  }) : _channel = GrpcOrGrpcWebClientChannel.toSingleEndpoint(
          host: host,
          port: port,
          transportSecure: false,
        ),
        _host = host,
        _port = port {
    _client = MusicServiceClient(_channel);
  }

  final GrpcOrGrpcWebClientChannel _channel;
  late final MusicServiceClient _client;
  final String _host;
  final int _port;

  Future<String> pingSong(String id) async {
    try {
      final response = await _client.getSong(GetSongRequest()..id = id);
      return 'OK ($_host:$_port) song: ${response.song.title}';
    } catch (e) {
      return 'Erreur gRPC ($_host:$_port): $e';
    }
  }

  Future<void> dispose() async {
    await _channel.shutdown();
  }
}
