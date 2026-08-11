// This is a generated file - do not edit.
//
// Generated from app/v1/contracts.proto.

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

import 'contracts.pb.dart' as $0;

export 'contracts.pb.dart';

@$pb.GrpcServiceName('app.v1.MusicService')
class MusicServiceClient extends $grpc.Client {
  /// The hostname for this service.
  static const $core.String defaultHost = '';

  /// OAuth scopes needed for the client.
  static const $core.List<$core.String> oauthScopes = [
    '',
  ];

  MusicServiceClient(super.channel, {super.options, super.interceptors});

  $grpc.ResponseFuture<$0.GetPlaylistsResponse> getPlaylists(
    $0.GetPlaylistsRequest request, {
    $grpc.CallOptions? options,
  }) {
    return $createUnaryCall(_$getPlaylists, request, options: options);
  }

  $grpc.ResponseFuture<$0.GetSongResponse> getSong(
    $0.GetSongRequest request, {
    $grpc.CallOptions? options,
  }) {
    return $createUnaryCall(_$getSong, request, options: options);
  }

  $grpc.ResponseFuture<$0.SearchSongsResponse> searchSongs(
    $0.SearchSongsRequest request, {
    $grpc.CallOptions? options,
  }) {
    return $createUnaryCall(_$searchSongs, request, options: options);
  }

  $grpc.ResponseFuture<$0.GetSongsResponse> getSongs(
    $0.GetSongsRequest request, {
    $grpc.CallOptions? options,
  }) {
    return $createUnaryCall(_$getSongs, request, options: options);
  }

  $grpc.ResponseStream<$0.WatchSongsResponse> watchSongs(
    $0.WatchSongsRequest request, {
    $grpc.CallOptions? options,
  }) {
    return $createStreamingCall(
        _$watchSongs, $async.Stream.fromIterable([request]),
        options: options);
  }

  $grpc.ResponseStream<$0.SyncSongsResponse> syncSongs(
    $async.Stream<$0.SyncSongsRequest> request, {
    $grpc.CallOptions? options,
  }) {
    return $createStreamingCall(_$syncSongs, request, options: options);
  }

  $grpc.ResponseFuture<$0.GetSongDetailResponse> getSongDetail(
    $0.GetSongDetailRequest request, {
    $grpc.CallOptions? options,
  }) {
    return $createUnaryCall(_$getSongDetail, request, options: options);
  }

  $grpc.ResponseStream<$0.WatchSongDetailResponse> watchSongDetail(
    $0.WatchSongDetailRequest request, {
    $grpc.CallOptions? options,
  }) {
    return $createStreamingCall(
        _$watchSongDetail, $async.Stream.fromIterable([request]),
        options: options);
  }

  $grpc.ResponseStream<$0.SyncSongDetailResponse> syncSongDetail(
    $async.Stream<$0.SyncSongDetailRequest> request, {
    $grpc.CallOptions? options,
  }) {
    return $createStreamingCall(_$syncSongDetail, request, options: options);
  }

  // method descriptors

  static final _$getPlaylists =
      $grpc.ClientMethod<$0.GetPlaylistsRequest, $0.GetPlaylistsResponse>(
          '/app.v1.MusicService/GetPlaylists',
          ($0.GetPlaylistsRequest value) => value.writeToBuffer(),
          $0.GetPlaylistsResponse.fromBuffer);
  static final _$getSong =
      $grpc.ClientMethod<$0.GetSongRequest, $0.GetSongResponse>(
          '/app.v1.MusicService/GetSong',
          ($0.GetSongRequest value) => value.writeToBuffer(),
          $0.GetSongResponse.fromBuffer);
  static final _$searchSongs =
      $grpc.ClientMethod<$0.SearchSongsRequest, $0.SearchSongsResponse>(
          '/app.v1.MusicService/SearchSongs',
          ($0.SearchSongsRequest value) => value.writeToBuffer(),
          $0.SearchSongsResponse.fromBuffer);
  static final _$getSongs =
      $grpc.ClientMethod<$0.GetSongsRequest, $0.GetSongsResponse>(
          '/app.v1.MusicService/GetSongs',
          ($0.GetSongsRequest value) => value.writeToBuffer(),
          $0.GetSongsResponse.fromBuffer);
  static final _$watchSongs =
      $grpc.ClientMethod<$0.WatchSongsRequest, $0.WatchSongsResponse>(
          '/app.v1.MusicService/WatchSongs',
          ($0.WatchSongsRequest value) => value.writeToBuffer(),
          $0.WatchSongsResponse.fromBuffer);
  static final _$syncSongs =
      $grpc.ClientMethod<$0.SyncSongsRequest, $0.SyncSongsResponse>(
          '/app.v1.MusicService/SyncSongs',
          ($0.SyncSongsRequest value) => value.writeToBuffer(),
          $0.SyncSongsResponse.fromBuffer);
  static final _$getSongDetail =
      $grpc.ClientMethod<$0.GetSongDetailRequest, $0.GetSongDetailResponse>(
          '/app.v1.MusicService/GetSongDetail',
          ($0.GetSongDetailRequest value) => value.writeToBuffer(),
          $0.GetSongDetailResponse.fromBuffer);
  static final _$watchSongDetail =
      $grpc.ClientMethod<$0.WatchSongDetailRequest, $0.WatchSongDetailResponse>(
          '/app.v1.MusicService/WatchSongDetail',
          ($0.WatchSongDetailRequest value) => value.writeToBuffer(),
          $0.WatchSongDetailResponse.fromBuffer);
  static final _$syncSongDetail =
      $grpc.ClientMethod<$0.SyncSongDetailRequest, $0.SyncSongDetailResponse>(
          '/app.v1.MusicService/SyncSongDetail',
          ($0.SyncSongDetailRequest value) => value.writeToBuffer(),
          $0.SyncSongDetailResponse.fromBuffer);
}

@$pb.GrpcServiceName('app.v1.MusicService')
abstract class MusicServiceBase extends $grpc.Service {
  $core.String get $name => 'app.v1.MusicService';

  MusicServiceBase() {
    $addMethod(
        $grpc.ServiceMethod<$0.GetPlaylistsRequest, $0.GetPlaylistsResponse>(
            'GetPlaylists',
            getPlaylists_Pre,
            false,
            false,
            ($core.List<$core.int> value) =>
                $0.GetPlaylistsRequest.fromBuffer(value),
            ($0.GetPlaylistsResponse value) => value.writeToBuffer()));
    $addMethod($grpc.ServiceMethod<$0.GetSongRequest, $0.GetSongResponse>(
        'GetSong',
        getSong_Pre,
        false,
        false,
        ($core.List<$core.int> value) => $0.GetSongRequest.fromBuffer(value),
        ($0.GetSongResponse value) => value.writeToBuffer()));
    $addMethod(
        $grpc.ServiceMethod<$0.SearchSongsRequest, $0.SearchSongsResponse>(
            'SearchSongs',
            searchSongs_Pre,
            false,
            false,
            ($core.List<$core.int> value) =>
                $0.SearchSongsRequest.fromBuffer(value),
            ($0.SearchSongsResponse value) => value.writeToBuffer()));
    $addMethod($grpc.ServiceMethod<$0.GetSongsRequest, $0.GetSongsResponse>(
        'GetSongs',
        getSongs_Pre,
        false,
        false,
        ($core.List<$core.int> value) => $0.GetSongsRequest.fromBuffer(value),
        ($0.GetSongsResponse value) => value.writeToBuffer()));
    $addMethod($grpc.ServiceMethod<$0.WatchSongsRequest, $0.WatchSongsResponse>(
        'WatchSongs',
        watchSongs_Pre,
        false,
        true,
        ($core.List<$core.int> value) => $0.WatchSongsRequest.fromBuffer(value),
        ($0.WatchSongsResponse value) => value.writeToBuffer()));
    $addMethod($grpc.ServiceMethod<$0.SyncSongsRequest, $0.SyncSongsResponse>(
        'SyncSongs',
        syncSongs,
        true,
        true,
        ($core.List<$core.int> value) => $0.SyncSongsRequest.fromBuffer(value),
        ($0.SyncSongsResponse value) => value.writeToBuffer()));
    $addMethod(
        $grpc.ServiceMethod<$0.GetSongDetailRequest, $0.GetSongDetailResponse>(
            'GetSongDetail',
            getSongDetail_Pre,
            false,
            false,
            ($core.List<$core.int> value) =>
                $0.GetSongDetailRequest.fromBuffer(value),
            ($0.GetSongDetailResponse value) => value.writeToBuffer()));
    $addMethod($grpc.ServiceMethod<$0.WatchSongDetailRequest,
            $0.WatchSongDetailResponse>(
        'WatchSongDetail',
        watchSongDetail_Pre,
        false,
        true,
        ($core.List<$core.int> value) =>
            $0.WatchSongDetailRequest.fromBuffer(value),
        ($0.WatchSongDetailResponse value) => value.writeToBuffer()));
    $addMethod($grpc.ServiceMethod<$0.SyncSongDetailRequest,
            $0.SyncSongDetailResponse>(
        'SyncSongDetail',
        syncSongDetail,
        true,
        true,
        ($core.List<$core.int> value) =>
            $0.SyncSongDetailRequest.fromBuffer(value),
        ($0.SyncSongDetailResponse value) => value.writeToBuffer()));
  }

  $async.Future<$0.GetPlaylistsResponse> getPlaylists_Pre(
      $grpc.ServiceCall $call,
      $async.Future<$0.GetPlaylistsRequest> $request) async {
    return getPlaylists($call, await $request);
  }

  $async.Future<$0.GetPlaylistsResponse> getPlaylists(
      $grpc.ServiceCall call, $0.GetPlaylistsRequest request);

  $async.Future<$0.GetSongResponse> getSong_Pre($grpc.ServiceCall $call,
      $async.Future<$0.GetSongRequest> $request) async {
    return getSong($call, await $request);
  }

  $async.Future<$0.GetSongResponse> getSong(
      $grpc.ServiceCall call, $0.GetSongRequest request);

  $async.Future<$0.SearchSongsResponse> searchSongs_Pre($grpc.ServiceCall $call,
      $async.Future<$0.SearchSongsRequest> $request) async {
    return searchSongs($call, await $request);
  }

  $async.Future<$0.SearchSongsResponse> searchSongs(
      $grpc.ServiceCall call, $0.SearchSongsRequest request);

  $async.Future<$0.GetSongsResponse> getSongs_Pre($grpc.ServiceCall $call,
      $async.Future<$0.GetSongsRequest> $request) async {
    return getSongs($call, await $request);
  }

  $async.Future<$0.GetSongsResponse> getSongs(
      $grpc.ServiceCall call, $0.GetSongsRequest request);

  $async.Stream<$0.WatchSongsResponse> watchSongs_Pre($grpc.ServiceCall $call,
      $async.Future<$0.WatchSongsRequest> $request) async* {
    yield* watchSongs($call, await $request);
  }

  $async.Stream<$0.WatchSongsResponse> watchSongs(
      $grpc.ServiceCall call, $0.WatchSongsRequest request);

  $async.Stream<$0.SyncSongsResponse> syncSongs(
      $grpc.ServiceCall call, $async.Stream<$0.SyncSongsRequest> request);

  $async.Future<$0.GetSongDetailResponse> getSongDetail_Pre(
      $grpc.ServiceCall $call,
      $async.Future<$0.GetSongDetailRequest> $request) async {
    return getSongDetail($call, await $request);
  }

  $async.Future<$0.GetSongDetailResponse> getSongDetail(
      $grpc.ServiceCall call, $0.GetSongDetailRequest request);

  $async.Stream<$0.WatchSongDetailResponse> watchSongDetail_Pre(
      $grpc.ServiceCall $call,
      $async.Future<$0.WatchSongDetailRequest> $request) async* {
    yield* watchSongDetail($call, await $request);
  }

  $async.Stream<$0.WatchSongDetailResponse> watchSongDetail(
      $grpc.ServiceCall call, $0.WatchSongDetailRequest request);

  $async.Stream<$0.SyncSongDetailResponse> syncSongDetail(
      $grpc.ServiceCall call, $async.Stream<$0.SyncSongDetailRequest> request);
}

@$pb.GrpcServiceName('app.v1.UserService')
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
          '/app.v1.UserService/GetFriends',
          ($0.GetFriendsRequest value) => value.writeToBuffer(),
          $0.GetFriendsResponse.fromBuffer);
  static final _$getFriend =
      $grpc.ClientMethod<$0.GetFriendRequest, $0.GetFriendResponse>(
          '/app.v1.UserService/GetFriend',
          ($0.GetFriendRequest value) => value.writeToBuffer(),
          $0.GetFriendResponse.fromBuffer);
  static final _$getUser =
      $grpc.ClientMethod<$0.GetUserRequest, $0.GetUserResponse>(
          '/app.v1.UserService/GetUser',
          ($0.GetUserRequest value) => value.writeToBuffer(),
          $0.GetUserResponse.fromBuffer);
}

@$pb.GrpcServiceName('app.v1.UserService')
abstract class UserServiceBase extends $grpc.Service {
  $core.String get $name => 'app.v1.UserService';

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

@$pb.GrpcServiceName('app.v1.EventService')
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
          '/app.v1.EventService/GetMusicEvents',
          ($0.GetMusicEventsRequest value) => value.writeToBuffer(),
          $0.GetMusicEventsResponse.fromBuffer);
  static final _$getMusicEvent =
      $grpc.ClientMethod<$0.GetMusicEventRequest, $0.GetMusicEventResponse>(
          '/app.v1.EventService/GetMusicEvent',
          ($0.GetMusicEventRequest value) => value.writeToBuffer(),
          $0.GetMusicEventResponse.fromBuffer);
}

@$pb.GrpcServiceName('app.v1.EventService')
abstract class EventServiceBase extends $grpc.Service {
  $core.String get $name => 'app.v1.EventService';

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
