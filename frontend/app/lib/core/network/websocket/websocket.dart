import 'dart:typed_data';
import 'package:protobuf/protobuf.dart';
import 'package:app/gen/music_room/v1/dto/common.pb.dart';
import 'package:protobuf/protobuf.dart' as $pb;
import 'package:protobuf/well_known_types/google/protobuf/any.pb.dart' as $any;

import 'dart:async';

class ActiveStream<T extends $pb.GeneratedMessage> {
  final StreamController<SocketResponse<T>> controller;
  final T targetInstance;

  ActiveStream(this.controller, this.targetInstance);

  bool handleMessage(Uint8List rawPayload) {
    if (controller.isClosed) return false;

    // T is preserved in this scope, making SocketResponse<T> type-safe
    final response = SocketResponse<T>.fromBinary(
      rawPayload,
      targetInstance: targetInstance,
    );

    controller.add(response);
    return true;
  }
}

/// Returns the fully qualified Protobuf type name (e.g., 'app.v1.WatchSongsRequest').
String getWebsocketEvent({required GeneratedMessage request}) {
  return request.info_.qualifiedMessageName;
}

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

/// Represents an incoming WebSocket RPC response envelope.
///
/// Contains the correlation [id] matching the original [SocketRequest],
/// execution [statusCode], optional response [data], and error metadata.
class SocketResponse<T> {
  /// The correlation identifier matching the request that initiated this response.
  final String id;

  /// HTTP-style status code returned by the server endpoint (e.g., 200, 404, 500).
  final int statusCode;

  /// Payload data returned on successful execution, or `null` if empty.
  final T? data;

  /// Human-readable error description provided by the server when [statusCode] indicates failure.
  final String? errorMessage;

  /// Creates an immutable [SocketResponse] instance.
  const SocketResponse({
    required this.id,
    required this.statusCode,
    this.data,
    this.errorMessage,
  });

  /// Constructs a [SocketResponse] from a deserialized JSON map.
  ///
  /// Defaults [statusCode] to 500 if missing or unparseable.
  /// Constructs a [SocketResponse] from a deserialized JSON map.
  factory SocketResponse.fromJson(
    Map<String, dynamic> json, {
    T Function(Map<String, dynamic> data)? parser,
  }) {
    final rawData = json['data'] as Map<String, dynamic>?;

    return SocketResponse<T>(
      id: json['id'] as String? ?? '',
      statusCode: json['status_code'] as int? ?? 500,
      data: rawData != null && parser != null ? parser(rawData) : rawData as T?,
      errorMessage: json['error_message'] as String?,
    );
  }

  /// Constructs a [SocketResponse] from Protobuf binary bytes.
  ///
  /// Unpacks the `$any.Any` payload into the provided [targetInstance] if present.
  factory SocketResponse.fromBinary(
    Uint8List bytes, {
    required $pb.GeneratedMessage targetInstance,
  }) {
    final dto = SocketResponseDTO.fromBuffer(bytes);

    $pb.GeneratedMessage? unpackedPayload;
    if (dto.hasData() && dto.data.canUnpackInto(targetInstance)) {
      unpackedPayload = dto.data.unpackInto(targetInstance);
    }

    return SocketResponse<T>(
      id: dto.id,
      statusCode: dto.statusCode,
      data: unpackedPayload as T?,
      errorMessage: dto.hasErrorMessage() ? dto.errorMessage : null,
    );
  }

  /// Converts the response envelope back into a JSON-compatible Map.
  Map<String, dynamic> toJson() => {
        'id': id,
        'status_code': statusCode,
        'data': data is $pb.GeneratedMessage ? (data as $pb.GeneratedMessage).toProto3Json() : data,
        'error_message': errorMessage,
      };

  bool get hasError => !isSuccess || errorMessage != null;

  bool get isFailure => !isSuccess;

  /// Indicates whether the server response status code falls in the 2xx success range (200-299).
  bool get isSuccess => statusCode >= 200 && statusCode < 300;
}

// -----------------------------------------------------------------------------
// 2. EXCEPTIONS
// -----------------------------------------------------------------------------

/// Exception thrown when a WebSocket RPC call fails due to a network error,
/// request timeout, or non-2xx server status code.
class WebSocketException implements Exception {
  /// Explanatory message detailing the reason for failure.
  final String message;

  /// HTTP-style status code associated with the error, if applicable.
  final int? statusCode;

  /// The event type targeted when the error occurred.
  final String? event;

  /// Creates a [WebSocketException] with an optional [statusCode] and target [event].
  const WebSocketException(this.message, {this.statusCode, this.event});

  @override
  String toString() => 'WebSocketException: $message (Event: $event, Status: $statusCode)';
}
