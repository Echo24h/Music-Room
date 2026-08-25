// This is a generated file - do not edit.
//
// Generated from music_room/v1/services/music_provider_service.proto.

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

import 'music_provider_service.pb.dart' as $0;

export 'music_provider_service.pb.dart';

@$pb.GrpcServiceName('music_room.v1.MusicProviderService')
class MusicProviderServiceClient extends $grpc.Client {
  /// The hostname for this service.
  static const $core.String defaultHost = '';

  /// OAuth scopes needed for the client.
  static const $core.List<$core.String> oauthScopes = [
    '',
  ];

  MusicProviderServiceClient(super.channel,
      {super.options, super.interceptors});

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

  // method descriptors

  static final _$getSong =
      $grpc.ClientMethod<$0.GetSongRequest, $0.GetSongResponse>(
          '/music_room.v1.MusicProviderService/GetSong',
          ($0.GetSongRequest value) => value.writeToBuffer(),
          $0.GetSongResponse.fromBuffer);
  static final _$searchSongs =
      $grpc.ClientMethod<$0.SearchSongsRequest, $0.SearchSongsResponse>(
          '/music_room.v1.MusicProviderService/SearchSongs',
          ($0.SearchSongsRequest value) => value.writeToBuffer(),
          $0.SearchSongsResponse.fromBuffer);
}

@$pb.GrpcServiceName('music_room.v1.MusicProviderService')
abstract class MusicProviderServiceBase extends $grpc.Service {
  $core.String get $name => 'music_room.v1.MusicProviderService';

  MusicProviderServiceBase() {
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
  }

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
}
