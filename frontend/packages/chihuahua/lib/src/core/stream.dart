import 'dart:async';
import 'dart:typed_data';
import 'package:protobuf/protobuf.dart' as $pb;

import 'response.dart';
import '../log.dart';

class ActiveStream<T extends $pb.GeneratedMessage> {
  final StreamController<SocketResponse<T>> controller;
  final T targetInstance;

  static final _log = createLogger('ActiveStream');

  ActiveStream(this.controller, this.targetInstance);

  bool handleMessage(Uint8List rawPayload) {
    if (controller.isClosed) {
      _log.warning(
        'The controller used to manage the active stream was closed. The request cannot be handled.',
      );
      return false;
    }

    try {
      final response = SocketResponse<T>.fromBinary(
        rawPayload,
        targetInstance: targetInstance,
      );

      controller.add(response);
      return true;
    } on $pb.InvalidProtocolBufferException catch (e, st) {
      _log.warning('Failed to parse binary payload', e, st);
      return false;
    } on TypeError catch (e, st) {
      _log.warning('Payload type mismatch for $T', e, st);
      return false;
    } on StateError catch (e, st) {
      _log.warning('Controller closed during event dispatch', e, st);
      return false;
    } catch (e, st) {
      _log.warning('Unexpected error handling socket message', e, st);
      return false;
    }
  }
}
