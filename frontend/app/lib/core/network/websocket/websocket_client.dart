import 'dart:async';
import 'package:web_socket_channel/web_socket_channel.dart';
import 'package:flutter/foundation.dart';
import 'bidirectional_stream_manager.dart';
import 'server_stream_manager.dart';
import './websocket.dart';

import 'package:app/gen/music_room/v1/dto/common.pb.dart';

/// ARCHITECTURE NOTE: WebSockets vs. gRPC for Web Platforms
///
/// We use WebSockets instead of gRPC when running in a web browser.
/// However, native gRPC and raw WebSockets handle execution flow differently:
///
/// 1. Native gRPC (Unified Execution Flow):
///    The request and response share the same asynchronous scope. You simply
///    `await` the response directly in place.
///
///    Future<GetSongsResponse> fetchSongsGrpc(GetSongsRequest request) async {
///      return await grpcClient.getSongs(request);
///    }
///
/// 2. Raw WebSockets (Decoupled Flow):
///    The flow is split between an outgoing sink and an incoming stream.
///    The function sending the request cannot directly await its response:
///
///    // Step 1: Send request (Fire-and-forget)
///    channel.sink.add(jsonEncode({'event': 'getSongs', 'data': request}));
///
///    // Step 2: Catch response somewhere else on a global listener
///    channel.stream.listen((incomingData) {
///      if (incomingData['event'] == 'getSongs') {
///        handleResponse(incomingData);
///      }
///    });
///
/// ---------------------------------------------------------------------------
/// SOLUTION: RPC WebSocket Multiplexer
/// ---------------------------------------------------------------------------
/// To mimic gRPC behavior over WebSockets, we use a custom `WebSocketClient`
/// that bridges this gap using three main principles:
///
/// A. Correlation IDs: Assign a unique ID (UUID) to every outgoing request.
/// B. Completer Pattern: Create a pending `Completer` for each request ID.
///    When a message with a matching ID arrives on the incoming stream,
///    the completer is fulfilled, resuming the calling `await` block.
/// C. Exception Mapping: Convert non-2xx status codes or socket errors into
///    thrown exceptions rather than passing raw status objects downstream.
///
/// ---------------------------------------------------------------------------
/// UNDER THE HOOD: Dart Event Loop Architecture & Microtask Execution Flow
/// ---------------------------------------------------------------------------
/// Dart executes code on a single thread driven by an Event Loop operating on
/// two distinct FIFO queues: the Event Queue and the Microtask Queue.
///
/// Queue Definitions & Mechanics:
/// - Event Queue:
///   Handles external asynchronous events, including user tap inputs, I/O
///   stream chunks (such as raw WebSocket socket data), timer triggers, and
///   Isolate message ports.
///
/// - Microtask Queue:
///   Handles internal, high-priority asynchronous continuations. Microtasks
///   take absolute precedence over external events. The Event Loop will NEVER
///   process the next event from the Event Queue until the Microtask Queue is
///   completely empty.
///
/// ---------------------------------------------------------------------------
/// DETAILED EXECUTION LIFECYCLE
/// ---------------------------------------------------------------------------
///
/// 1. Initiating the Call & Awaiting the Future:
///    - When `await completer.future` is reached, the Dart runtime splits the
///      enclosing `async` function into two parts: the synchronous code prior
///      to the `await`, and an implicit closure containing the code *after* it
///      (known as the continuation callback).
///    - Execution of this specific function pauses immediately. The function
///      returns an uncompleted `Future` to its original call stack.
///    - Control yields instantly back to the main thread's Event Loop. Because
///      the stack is now cleared, the thread remains open to render UI frames
///      at 60/120 FPS, respond to user gestures, and process socket data.
///
/// 2. Arrival of External Data (Event Queue):
///    - When a packet arrives over the underlying OS-level WebSocket socket,
///      the operating system notifies Dart's engine.
///    - The engine enqueues an I/O event into Dart's primary **Event Queue**.
///    - When the Event Loop processes this socket event, it triggers the
///      `_onMessageReceived` listener callback.
///
/// 3. Fulfilling the Completer & Scheduling the Microtask:
///    - Inside the socket callback, the incoming correlation ID matches a
///      pending request, triggering `completer.complete(response)`.
///    - Invoking `complete()` does NOT preemptively pause or interrupt the
///      currently executing `_onMessageReceived` function block.
///    - Instead, `complete()` marks the internal future as resolved and takes
///      the continuation closure (the code saved after the `await`) and places
///      it directly into the high-priority **Microtask Queue**.
///
/// 4. Microtask Queue Processing & Continuation Resumption:
///    - Once `_onMessageReceived` finishes its current synchronous block, the
///      synchronous execution stack becomes empty.
///    - Before taking the next item from the main Event Queue (or drawing the
///      next UI frame), the Event Loop inspects the Microtask Queue.
///    - The Event Loop dequeues the waiting continuation closure and executes
///      it immediately.
///    - The function's local scope, variable state, and stack frame are
///      restored, and execution resumes seamlessly right after the `await`
///      statement, holding the returned result as a localized value.
///
/// Performance Guarantee:
/// Because the response continuation is scheduled as a Microtask rather than a
/// standard Event, the code downstream of your `await` executes on the exact
/// same event-loop tick as the socket listener. This eliminates event-loop
/// latency and guarantees near-instantaneous response handling without ever
/// blocking UI rendering or causing frame drops.
///
/// ---------------------------------------------------------------------------
/// WEBSOCKET CLIENT: The documentation
/// ---------------------------------------------------------------------------
///
///
/// A multiplexing WebSocket client that coordinates unary Websocket requests,
/// bidirectional streaming sessions, and unsolicited global server events over
/// a single persistent socket connection.
///
/// This client acts as the centralized transport router, delegating
/// message fulfillment to specialized sub-managers ([UnaryRequestManager] and
/// [BidirectionalStreamManager]) based on message correlation IDs.
///
/// ARCHITECTURE OVERVIEW: WebSocket Demultiplexing Engine
///
/// This module provides a single, high-performance multiplexed WebSocket client
/// designed to emulate gRPC-style messaging patterns over standard WebSockets.
///
/// Physical frames arriving from the TCP connection are demultiplexed into three
/// distinct execution channels based on payload correlation IDs:
///
/// ```text
///                       [ Physical WebSocket TCP Channel ]
///                                       │
///                                       ▼  (Single Raw Stream)
///                            ┌─────────────────────┐
///                            │   WebSocketClient   │
///                            └──────────┬──────────┘
///                                       │
///             ┌─────────────────────────┼─────────────────────────┐
///             │                         │                         │
///             ▼                         ▼                         ▼
///  ┌─────────────────────┐   ┌─────────────────────┐   ┌─────────────────────┐
///  │ UnaryRequestManager │   │ BidirectionalManager│   │    serverEvents     │
///  └──────────┬──────────┘   └──────────┬──────────┘   └──────────┬──────────┘
///             │                         │                         │
///      Matches Unary ID          Matches Stream ID         No ID / Fallback
///             │                         │                         │
///             ▼                         ▼                         ▼
///   Future<SocketResponse>    Stream<Map<String, dynamic>> Global Broadcast Stream
///   (Single-use Completer)    (Active Stream Controller)   (Application Listener)
/// ```
///
/// Execution Tier Breakdown:
/// 1. Unary Requests: Handled by [UnaryRequestManager]. Generates single-use
///    [Completer] instances tied to a UUID. Fulfills a [Future] once a response arrives.
/// 2. Server Streams: Handled by [ServerStreamManager]. Maps long-lived session keys to
///    active [StreamController] instances for 1-request -> continuous stream-out flows.
/// 3. Bidirectional Streams: Handled by [BidirectionalStreamManager]. Maps long-lived
///    `streamId` session keys to active [StreamController] instances, supporting continuous
///    two-way streaming.
/// 4. Server Events: Fallback broadcast stream ([serverEvents]) emitting unsolicited
///    system-wide pushes or events lacking correlation IDs.
class WebSocketClient {
  /// The underlying physical WebSocket channel transport.
  final WebSocketChannel _channel;

  /// Handles 1-request -> continuous-stream-out execution flows (Server Streaming).
  late final ServerStreamManager server;

  /// Handles real-time, two-way streaming (duplex) session management.
  late final BidirectionalStreamManager duplex;

  /// Main raw binary stream subscription delegating bytes to active managers.
  late final StreamSubscription<dynamic> _streamSubscription;

  /// Broadcast controller for handling unsolicited server-pushed events
  /// that carry no correlation ID.
  final StreamController<SocketResponse> _serverEventsController =
      StreamController<SocketResponse>.broadcast();

  WebSocketClient(this._channel) {
    server = ServerStreamManager(
      sendData: (Uint8List data) => _channel.sink.add(data),
    );

    duplex = BidirectionalStreamManager(
      sendData: (Uint8List data) => _channel.sink.add(data),
    );

    // 2. Listen to the raw WebSocket stream
    _streamSubscription = _channel.stream.listen(
      _onMessageReceived,
      onError: _onSocketError,
      onDone: dispose,
    );
  }

  /// Global events pushed by the server without a correlation ID
  Stream<SocketResponse> get serverEvents => _serverEventsController.stream;

  // ---------------------------------------------------------------------------
  // ROUTING LOGIC
  // ---------------------------------------------------------------------------

  /// Callback called when any event or response sent by the server is received
  void _onMessageReceived(dynamic data) {
    if (data is! Uint8List) return;

    try {
      final envelope = SocketResponseDTO.fromBuffer(data);
      final responseId = envelope.id;

      if (responseId.isNotEmpty) {
        // Attempt to route to the Server Stream Manager
        if (server.tryHandleMessage(responseId, data)) return;

        // Attempt to route to the Duplex Stream Manager
        if (duplex.tryHandleMessage(responseId, data)) return;
      }

      // Fallback: If no correlation ID matched, route to global event listener
      final unhandledResponse = SocketResponse<RawPayloadDTO>.fromBinary(
        data,
        targetInstance: RawPayloadDTO(),
      );
      _serverEventsController.add(unhandledResponse);
    } catch (e) {
      debugPrint('Failed to parse incoming binary socket frame: $e');
    }
  }

  // ---------------------------------------------------------------------------
  // LIFECYCLE & CLEANUP
  // ---------------------------------------------------------------------------

  void _onSocketError(dynamic error) {
    server.closeAll('Underlying socket error occurred');
    duplex.closeAll('Underlying socket error occurred');
  }

  void dispose() {
    server.closeAll('Socket connection closed');
    duplex.closeAll('Socket connection closed');

    _streamSubscription.cancel();
    _serverEventsController.close();
    _channel.sink.close();
  }
}


