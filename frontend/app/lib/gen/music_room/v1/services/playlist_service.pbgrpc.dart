// This is a generated file - do not edit.
//
// Generated from music_room/v1/services/playlist_service.proto.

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

import 'playlist_service.pb.dart' as $0;

export 'playlist_service.pb.dart';

@$pb.GrpcServiceName('music_room.v1.PlaylistService')
class PlaylistServiceClient extends $grpc.Client {
  /// The hostname for this service.
  static const $core.String defaultHost = '';

  /// OAuth scopes needed for the client.
  static const $core.List<$core.String> oauthScopes = [
    '',
  ];

  PlaylistServiceClient(super.channel, {super.options, super.interceptors});

  $grpc.ResponseFuture<$0.CreatePlaylistResponse> createPlaylist(
    $0.CreatePlaylistRequest request, {
    $grpc.CallOptions? options,
  }) {
    return $createUnaryCall(_$createPlaylist, request, options: options);
  }

  $grpc.ResponseFuture<$0.SetPlaylistVisibilityResponse> setPlaylistVisibility(
    $0.SetPlaylistVisibilityRequest request, {
    $grpc.CallOptions? options,
  }) {
    return $createUnaryCall(_$setPlaylistVisibility, request, options: options);
  }

  $grpc.ResponseFuture<$0.AddSongToPlaylistResponse> addSongToPlaylist(
    $0.AddSongToPlaylistRequest request, {
    $grpc.CallOptions? options,
  }) {
    return $createUnaryCall(_$addSongToPlaylist, request, options: options);
  }

  $grpc.ResponseFuture<$0.RemoveSongFromPlaylistResponse>
      removeSongFromPlaylist(
    $0.RemoveSongFromPlaylistRequest request, {
    $grpc.CallOptions? options,
  }) {
    return $createUnaryCall(_$removeSongFromPlaylist, request,
        options: options);
  }

  $grpc.ResponseFuture<$0.GetPlaylistResponse> getPlaylist(
    $0.GetPlaylistRequest request, {
    $grpc.CallOptions? options,
  }) {
    return $createUnaryCall(_$getPlaylist, request, options: options);
  }

  // method descriptors

  static final _$createPlaylist =
      $grpc.ClientMethod<$0.CreatePlaylistRequest, $0.CreatePlaylistResponse>(
          '/music_room.v1.PlaylistService/CreatePlaylist',
          ($0.CreatePlaylistRequest value) => value.writeToBuffer(),
          $0.CreatePlaylistResponse.fromBuffer);
  static final _$setPlaylistVisibility = $grpc.ClientMethod<
          $0.SetPlaylistVisibilityRequest, $0.SetPlaylistVisibilityResponse>(
      '/music_room.v1.PlaylistService/SetPlaylistVisibility',
      ($0.SetPlaylistVisibilityRequest value) => value.writeToBuffer(),
      $0.SetPlaylistVisibilityResponse.fromBuffer);
  static final _$addSongToPlaylist = $grpc.ClientMethod<
          $0.AddSongToPlaylistRequest, $0.AddSongToPlaylistResponse>(
      '/music_room.v1.PlaylistService/AddSongToPlaylist',
      ($0.AddSongToPlaylistRequest value) => value.writeToBuffer(),
      $0.AddSongToPlaylistResponse.fromBuffer);
  static final _$removeSongFromPlaylist = $grpc.ClientMethod<
          $0.RemoveSongFromPlaylistRequest, $0.RemoveSongFromPlaylistResponse>(
      '/music_room.v1.PlaylistService/RemoveSongFromPlaylist',
      ($0.RemoveSongFromPlaylistRequest value) => value.writeToBuffer(),
      $0.RemoveSongFromPlaylistResponse.fromBuffer);
  static final _$getPlaylist =
      $grpc.ClientMethod<$0.GetPlaylistRequest, $0.GetPlaylistResponse>(
          '/music_room.v1.PlaylistService/GetPlaylist',
          ($0.GetPlaylistRequest value) => value.writeToBuffer(),
          $0.GetPlaylistResponse.fromBuffer);
}

@$pb.GrpcServiceName('music_room.v1.PlaylistService')
abstract class PlaylistServiceBase extends $grpc.Service {
  $core.String get $name => 'music_room.v1.PlaylistService';

  PlaylistServiceBase() {
    $addMethod($grpc.ServiceMethod<$0.CreatePlaylistRequest,
            $0.CreatePlaylistResponse>(
        'CreatePlaylist',
        createPlaylist_Pre,
        false,
        false,
        ($core.List<$core.int> value) =>
            $0.CreatePlaylistRequest.fromBuffer(value),
        ($0.CreatePlaylistResponse value) => value.writeToBuffer()));
    $addMethod($grpc.ServiceMethod<$0.SetPlaylistVisibilityRequest,
            $0.SetPlaylistVisibilityResponse>(
        'SetPlaylistVisibility',
        setPlaylistVisibility_Pre,
        false,
        false,
        ($core.List<$core.int> value) =>
            $0.SetPlaylistVisibilityRequest.fromBuffer(value),
        ($0.SetPlaylistVisibilityResponse value) => value.writeToBuffer()));
    $addMethod($grpc.ServiceMethod<$0.AddSongToPlaylistRequest,
            $0.AddSongToPlaylistResponse>(
        'AddSongToPlaylist',
        addSongToPlaylist_Pre,
        false,
        false,
        ($core.List<$core.int> value) =>
            $0.AddSongToPlaylistRequest.fromBuffer(value),
        ($0.AddSongToPlaylistResponse value) => value.writeToBuffer()));
    $addMethod($grpc.ServiceMethod<$0.RemoveSongFromPlaylistRequest,
            $0.RemoveSongFromPlaylistResponse>(
        'RemoveSongFromPlaylist',
        removeSongFromPlaylist_Pre,
        false,
        false,
        ($core.List<$core.int> value) =>
            $0.RemoveSongFromPlaylistRequest.fromBuffer(value),
        ($0.RemoveSongFromPlaylistResponse value) => value.writeToBuffer()));
    $addMethod(
        $grpc.ServiceMethod<$0.GetPlaylistRequest, $0.GetPlaylistResponse>(
            'GetPlaylist',
            getPlaylist_Pre,
            false,
            false,
            ($core.List<$core.int> value) =>
                $0.GetPlaylistRequest.fromBuffer(value),
            ($0.GetPlaylistResponse value) => value.writeToBuffer()));
  }

  $async.Future<$0.CreatePlaylistResponse> createPlaylist_Pre(
      $grpc.ServiceCall $call,
      $async.Future<$0.CreatePlaylistRequest> $request) async {
    return createPlaylist($call, await $request);
  }

  $async.Future<$0.CreatePlaylistResponse> createPlaylist(
      $grpc.ServiceCall call, $0.CreatePlaylistRequest request);

  $async.Future<$0.SetPlaylistVisibilityResponse> setPlaylistVisibility_Pre(
      $grpc.ServiceCall $call,
      $async.Future<$0.SetPlaylistVisibilityRequest> $request) async {
    return setPlaylistVisibility($call, await $request);
  }

  $async.Future<$0.SetPlaylistVisibilityResponse> setPlaylistVisibility(
      $grpc.ServiceCall call, $0.SetPlaylistVisibilityRequest request);

  $async.Future<$0.AddSongToPlaylistResponse> addSongToPlaylist_Pre(
      $grpc.ServiceCall $call,
      $async.Future<$0.AddSongToPlaylistRequest> $request) async {
    return addSongToPlaylist($call, await $request);
  }

  $async.Future<$0.AddSongToPlaylistResponse> addSongToPlaylist(
      $grpc.ServiceCall call, $0.AddSongToPlaylistRequest request);

  $async.Future<$0.RemoveSongFromPlaylistResponse> removeSongFromPlaylist_Pre(
      $grpc.ServiceCall $call,
      $async.Future<$0.RemoveSongFromPlaylistRequest> $request) async {
    return removeSongFromPlaylist($call, await $request);
  }

  $async.Future<$0.RemoveSongFromPlaylistResponse> removeSongFromPlaylist(
      $grpc.ServiceCall call, $0.RemoveSongFromPlaylistRequest request);

  $async.Future<$0.GetPlaylistResponse> getPlaylist_Pre($grpc.ServiceCall $call,
      $async.Future<$0.GetPlaylistRequest> $request) async {
    return getPlaylist($call, await $request);
  }

  $async.Future<$0.GetPlaylistResponse> getPlaylist(
      $grpc.ServiceCall call, $0.GetPlaylistRequest request);
}
