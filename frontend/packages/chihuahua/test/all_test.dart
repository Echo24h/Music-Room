import 'package:test/test.dart';
import 'core/core_test.dart' as core_test;
import 'stream/simplex_manager_test.dart' as simplex_test;
import 'stream/duplex_manager_test.dart' as duplex_test;
import 'stream/unary_manager_test.dart' as unary_test;
import 'websocket/websocket_client_test.dart' as client_test;
import 'websocket/websocket_config_test.dart' as config_test;
import 'websocket/websocket_service_test.dart' as service_test;

void main() {
  group('All Chihuahua Tests', () {
    core_test.main();
    simplex_test.main();
    duplex_test.main();
    unary_test.main();
    client_test.main();
    config_test.main();
    service_test.main();
  });
}
