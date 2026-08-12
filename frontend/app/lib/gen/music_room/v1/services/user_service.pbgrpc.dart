// This is a generated file - do not edit.
//
// Generated from music_room/v1/services/user_service.proto.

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

import 'user_service.pb.dart' as $0;

export 'user_service.pb.dart';

@$pb.GrpcServiceName('music_room.v1.UserService')
class UserServiceClient extends $grpc.Client {
  /// The hostname for this service.
  static const $core.String defaultHost = '';

  /// OAuth scopes needed for the client.
  static const $core.List<$core.String> oauthScopes = [
    '',
  ];

  UserServiceClient(super.channel, {super.options, super.interceptors});

  $grpc.ResponseFuture<$0.GetFriendsResponse> getFriends(
    $0.GetFriendsRequest request, {
    $grpc.CallOptions? options,
  }) {
    return $createUnaryCall(_$getFriends, request, options: options);
  }

  $grpc.ResponseFuture<$0.GetFriendResponse> getFriend(
    $0.GetFriendRequest request, {
    $grpc.CallOptions? options,
  }) {
    return $createUnaryCall(_$getFriend, request, options: options);
  }

  $grpc.ResponseFuture<$0.GetUserResponse> getUser(
    $0.GetUserRequest request, {
    $grpc.CallOptions? options,
  }) {
    return $createUnaryCall(_$getUser, request, options: options);
  }

  // method descriptors

  static final _$getFriends =
      $grpc.ClientMethod<$0.GetFriendsRequest, $0.GetFriendsResponse>(
          '/music_room.v1.UserService/GetFriends',
          ($0.GetFriendsRequest value) => value.writeToBuffer(),
          $0.GetFriendsResponse.fromBuffer);
  static final _$getFriend =
      $grpc.ClientMethod<$0.GetFriendRequest, $0.GetFriendResponse>(
          '/music_room.v1.UserService/GetFriend',
          ($0.GetFriendRequest value) => value.writeToBuffer(),
          $0.GetFriendResponse.fromBuffer);
  static final _$getUser =
      $grpc.ClientMethod<$0.GetUserRequest, $0.GetUserResponse>(
          '/music_room.v1.UserService/GetUser',
          ($0.GetUserRequest value) => value.writeToBuffer(),
          $0.GetUserResponse.fromBuffer);
}

@$pb.GrpcServiceName('music_room.v1.UserService')
abstract class UserServiceBase extends $grpc.Service {
  $core.String get $name => 'music_room.v1.UserService';

  UserServiceBase() {
    $addMethod($grpc.ServiceMethod<$0.GetFriendsRequest, $0.GetFriendsResponse>(
        'GetFriends',
        getFriends_Pre,
        false,
        false,
        ($core.List<$core.int> value) => $0.GetFriendsRequest.fromBuffer(value),
        ($0.GetFriendsResponse value) => value.writeToBuffer()));
    $addMethod($grpc.ServiceMethod<$0.GetFriendRequest, $0.GetFriendResponse>(
        'GetFriend',
        getFriend_Pre,
        false,
        false,
        ($core.List<$core.int> value) => $0.GetFriendRequest.fromBuffer(value),
        ($0.GetFriendResponse value) => value.writeToBuffer()));
    $addMethod($grpc.ServiceMethod<$0.GetUserRequest, $0.GetUserResponse>(
        'GetUser',
        getUser_Pre,
        false,
        false,
        ($core.List<$core.int> value) => $0.GetUserRequest.fromBuffer(value),
        ($0.GetUserResponse value) => value.writeToBuffer()));
  }

  $async.Future<$0.GetFriendsResponse> getFriends_Pre($grpc.ServiceCall $call,
      $async.Future<$0.GetFriendsRequest> $request) async {
    return getFriends($call, await $request);
  }

  $async.Future<$0.GetFriendsResponse> getFriends(
      $grpc.ServiceCall call, $0.GetFriendsRequest request);

  $async.Future<$0.GetFriendResponse> getFriend_Pre($grpc.ServiceCall $call,
      $async.Future<$0.GetFriendRequest> $request) async {
    return getFriend($call, await $request);
  }

  $async.Future<$0.GetFriendResponse> getFriend(
      $grpc.ServiceCall call, $0.GetFriendRequest request);

  $async.Future<$0.GetUserResponse> getUser_Pre($grpc.ServiceCall $call,
      $async.Future<$0.GetUserRequest> $request) async {
    return getUser($call, await $request);
  }

  $async.Future<$0.GetUserResponse> getUser(
      $grpc.ServiceCall call, $0.GetUserRequest request);
}
