import 'dart:async';
import 'dart:typed_data';
import 'package:protobuf/protobuf.dart' as $pb;
import 'package:protobuf/well_known_types/google/protobuf/any.pb.dart' as $any;

import 'response.dart';

import '../log.dart';
import '../socket_dto.dart';

/// Represents an outgoing WebSocket RPC request envelope.
///
/// Encapsulates the unique correlation [id], target [event], and serializable [payload].
class SocketRequest {
  /// Unique identifier generated per request to map responses asynchronously.
  final String id;

  /// Event type.
  final String event;

  /// Request payload arguments represented as a JSON-serializable Map.
  final $pb.GeneratedMessage payload;

  /// Creates an immutable [SocketRequest] envelope.
  const SocketRequest({
    required this.id,
    required this.event,
    required this.payload,
  });

  /// Converts the request envelope into a JSON-compatible Map representation.
  Map<String, dynamic> toJson() => {
        'id': id,
        'event': event,
        'payload': payload.toProto3Json(),
      };

  /// Serializes the request envelope to Protobuf binary bytes.
  Uint8List toBinary() {
    final dto = SocketRequestDTO(
      id: id,
      event: event,
      payload: $any.Any.pack(payload),
    );

    return dto.writeToBuffer();
  }
}

/// Wraps a pending completer along with its target Protobuf response template instance
/// to preserve type safety across asynchronous deserialization boundaries.
class ActiveRequest<T extends $pb.GeneratedMessage> {
  final T targetInstance;
  final Completer<SocketResponse<T>> completer;

  static final _log = createLogger('ActiveRequest');

  ActiveRequest(this.completer, this.targetInstance);

  /// Deserializes [rawPayload] into a typed [SocketResponse<T>] and completes the future.
  bool handleMessage(Uint8List rawPayload) {
    if (completer.isCompleted) return false;

    try {
      final response = SocketResponse<T>.fromBinary(
        rawPayload,
        targetInstance: targetInstance,
      );
      completer.complete(response);
      return true;
    } on $pb.InvalidProtocolBufferException catch (e, st) {
      _log.warning('Failed to parse binary socket payload', e, st);
      completer.completeError(e, st);
      return false;
    } on TypeError catch (e, st) {
      _log.warning('Payload type mismatch for $T', e, st);
      completer.completeError(e, st);
      return false;
    } catch (e, st) {
       _log.warning('Unexpected error handling socket message', e, st);
      completer.completeError(e, st);
      return false;
    }
  }

  void completeError(Object error, [StackTrace? stackTrace]) {
    if (!completer.isCompleted) {
      completer.completeError(error, stackTrace);
    }
  }
}
