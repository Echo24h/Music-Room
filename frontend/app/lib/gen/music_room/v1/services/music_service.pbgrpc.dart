// This is a generated file - do not edit.
//
// Generated from music_room/v1/services/music_service.proto.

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

import 'music_service.pb.dart' as $0;

export 'music_service.pb.dart';

@$pb.GrpcServiceName('music_room.v1.MusicService')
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
          '/music_room.v1.MusicService/GetPlaylists',
          ($0.GetPlaylistsRequest value) => value.writeToBuffer(),
          $0.GetPlaylistsResponse.fromBuffer);
  static final _$getSong =
      $grpc.ClientMethod<$0.GetSongRequest, $0.GetSongResponse>(
          '/music_room.v1.MusicService/GetSong',
          ($0.GetSongRequest value) => value.writeToBuffer(),
          $0.GetSongResponse.fromBuffer);
  static final _$searchSongs =
      $grpc.ClientMethod<$0.SearchSongsRequest, $0.SearchSongsResponse>(
          '/music_room.v1.MusicService/SearchSongs',
          ($0.SearchSongsRequest value) => value.writeToBuffer(),
          $0.SearchSongsResponse.fromBuffer);
  static final _$getSongs =
      $grpc.ClientMethod<$0.GetSongsRequest, $0.GetSongsResponse>(
          '/music_room.v1.MusicService/GetSongs',
          ($0.GetSongsRequest value) => value.writeToBuffer(),
          $0.GetSongsResponse.fromBuffer);
  static final _$watchSongs =
      $grpc.ClientMethod<$0.WatchSongsRequest, $0.WatchSongsResponse>(
          '/music_room.v1.MusicService/WatchSongs',
          ($0.WatchSongsRequest value) => value.writeToBuffer(),
          $0.WatchSongsResponse.fromBuffer);
  static final _$syncSongs =
      $grpc.ClientMethod<$0.SyncSongsRequest, $0.SyncSongsResponse>(
          '/music_room.v1.MusicService/SyncSongs',
          ($0.SyncSongsRequest value) => value.writeToBuffer(),
          $0.SyncSongsResponse.fromBuffer);
  static final _$getSongDetail =
      $grpc.ClientMethod<$0.GetSongDetailRequest, $0.GetSongDetailResponse>(
          '/music_room.v1.MusicService/GetSongDetail',
          ($0.GetSongDetailRequest value) => value.writeToBuffer(),
          $0.GetSongDetailResponse.fromBuffer);
  static final _$watchSongDetail =
      $grpc.ClientMethod<$0.WatchSongDetailRequest, $0.WatchSongDetailResponse>(
          '/music_room.v1.MusicService/WatchSongDetail',
          ($0.WatchSongDetailRequest value) => value.writeToBuffer(),
          $0.WatchSongDetailResponse.fromBuffer);
  static final _$syncSongDetail =
      $grpc.ClientMethod<$0.SyncSongDetailRequest, $0.SyncSongDetailResponse>(
          '/music_room.v1.MusicService/SyncSongDetail',
          ($0.SyncSongDetailRequest value) => value.writeToBuffer(),
          $0.SyncSongDetailResponse.fromBuffer);
}

@$pb.GrpcServiceName('music_room.v1.MusicService')
abstract class MusicServiceBase extends $grpc.Service {
  $core.String get $name => 'music_room.v1.MusicService';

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
