// import 'dart:async';
// import 'dart:typed_data';
// import 'package:protobuf/protobuf.dart' as $pb;


// import '../core/core.dart';


// class ActiveStream<T extends $pb.GeneratedMessage> {
//   final StreamController<SocketResponse<T>> controller;
//   final T targetInstance;

//   ActiveStream(this.controller, this.targetInstance);

//   bool handleMessage(Uint8List rawPayload) {
//     if (controller.isClosed) return false;

//     // T is preserved in this scope, making SocketResponse<T> type-safe
//     final response = SocketResponse<T>.fromBinary(
//       rawPayload,
//       targetInstance: targetInstance,
//     );

//     controller.add(response);
//     return true;
//   }
// }