// This is a generated file - do not edit.
//
// Generated from music_room/v1/services/event_service.proto.

// @dart = 3.3

// ignore_for_file: annotate_overrides, camel_case_types, comment_references
// ignore_for_file: constant_identifier_names
// ignore_for_file: curly_braces_in_flow_control_structures
// ignore_for_file: deprecated_member_use_from_same_package, library_prefixes
// ignore_for_file: non_constant_identifier_names, prefer_relative_imports

import 'dart:async' as $async;
import 'dart:core' as $core;

import 'package:grpc/service_api.dart' as $grpc;
import 'package:protobuf/protobuf.dart' as $pb;

import 'event_service.pb.dart' as $0;

export 'event_service.pb.dart';

@$pb.GrpcServiceName('music_room.v1.EventService')
class EventServiceClient extends $grpc.Client {
  /// The hostname for this service.
  static const $core.String defaultHost = '';

  /// OAuth scopes needed for the client.
  static const $core.List<$core.String> oauthScopes = [
    '',
  ];

  EventServiceClient(super.channel, {super.options, super.interceptors});

  $grpc.ResponseFuture<$0.GetMusicEventsResponse> getMusicEvents(
    $0.GetMusicEventsRequest request, {
    $grpc.CallOptions? options,
  }) {
    return $createUnaryCall(_$getMusicEvents, request, options: options);
  }

  $grpc.ResponseFuture<$0.GetMusicEventResponse> getMusicEvent(
    $0.GetMusicEventRequest request, {
    $grpc.CallOptions? options,
  }) {
    return $createUnaryCall(_$getMusicEvent, request, options: options);
  }

  // method descriptors

  static final _$getMusicEvents =
      $grpc.ClientMethod<$0.GetMusicEventsRequest, $0.GetMusicEventsResponse>(
          '/music_room.v1.EventService/GetMusicEvents',
          ($0.GetMusicEventsRequest value) => value.writeToBuffer(),
          $0.GetMusicEventsResponse.fromBuffer);
  static final _$getMusicEvent =
      $grpc.ClientMethod<$0.GetMusicEventRequest, $0.GetMusicEventResponse>(
          '/music_room.v1.EventService/GetMusicEvent',
          ($0.GetMusicEventRequest value) => value.writeToBuffer(),
          $0.GetMusicEventResponse.fromBuffer);
}

@$pb.GrpcServiceName('music_room.v1.EventService')
abstract class EventServiceBase extends $grpc.Service {
  $core.String get $name => 'music_room.v1.EventService';

  EventServiceBase() {
    $addMethod($grpc.ServiceMethod<$0.GetMusicEventsRequest,
            $0.GetMusicEventsResponse>(
        'GetMusicEvents',
        getMusicEvents_Pre,
        false,
        false,
        ($core.List<$core.int> value) =>
            $0.GetMusicEventsRequest.fromBuffer(value),
        ($0.GetMusicEventsResponse value) => value.writeToBuffer()));
    $addMethod(
        $grpc.ServiceMethod<$0.GetMusicEventRequest, $0.GetMusicEventResponse>(
            'GetMusicEvent',
            getMusicEvent_Pre,
            false,
            false,
            ($core.List<$core.int> value) =>
                $0.GetMusicEventRequest.fromBuffer(value),
            ($0.GetMusicEventResponse value) => value.writeToBuffer()));
  }

  $async.Future<$0.GetMusicEventsResponse> getMusicEvents_Pre(
      $grpc.ServiceCall $call,
      $async.Future<$0.GetMusicEventsRequest> $request) async {
    return getMusicEvents($call, await $request);
  }

  $async.Future<$0.GetMusicEventsResponse> getMusicEvents(
      $grpc.ServiceCall call, $0.GetMusicEventsRequest request);

  $async.Future<$0.GetMusicEventResponse> getMusicEvent_Pre(
      $grpc.ServiceCall $call,
      $async.Future<$0.GetMusicEventRequest> $request) async {
    return getMusicEvent($call, await $request);
  }

  $async.Future<$0.GetMusicEventResponse> getMusicEvent(
      $grpc.ServiceCall call, $0.GetMusicEventRequest request);
}
