// This is a generated file - do not edit.
//
// Generated from music_room/v1/services/music_provider_service.proto.

// @dart = 3.3

// ignore_for_file: annotate_overrides, camel_case_types, comment_references
// ignore_for_file: constant_identifier_names
// ignore_for_file: curly_braces_in_flow_control_structures
// ignore_for_file: deprecated_member_use_from_same_package, library_prefixes
// ignore_for_file: non_constant_identifier_names, prefer_relative_imports
// ignore_for_file: unused_import

import 'dart:convert' as $convert;
import 'dart:core' as $core;
import 'dart:typed_data' as $typed_data;

@$core.Deprecated('Use getSongRequestDescriptor instead')
const GetSongRequest$json = {
  '1': 'GetSongRequest',
  '2': [
    {'1': 'id', '3': 1, '4': 1, '5': 9, '10': 'id'},
  ],
};

/// Descriptor for `GetSongRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getSongRequestDescriptor =
    $convert.base64Decode('Cg5HZXRTb25nUmVxdWVzdBIOCgJpZBgBIAEoCVICaWQ=');

@$core.Deprecated('Use getSongResponseDescriptor instead')
const GetSongResponse$json = {
  '1': 'GetSongResponse',
  '2': [
    {
      '1': 'song',
      '3': 1,
      '4': 1,
      '5': 11,
      '6': '.music_room.v1.SongDTO',
      '10': 'song'
    },
  ],
};

/// Descriptor for `GetSongResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getSongResponseDescriptor = $convert.base64Decode(
    'Cg9HZXRTb25nUmVzcG9uc2USKgoEc29uZxgBIAEoCzIWLm11c2ljX3Jvb20udjEuU29uZ0RUT1'
    'IEc29uZw==');

@$core.Deprecated('Use searchSongsRequestDescriptor instead')
const SearchSongsRequest$json = {
  '1': 'SearchSongsRequest',
  '2': [
    {'1': 'query', '3': 1, '4': 1, '5': 9, '10': 'query'},
  ],
};

/// Descriptor for `SearchSongsRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List searchSongsRequestDescriptor = $convert
    .base64Decode('ChJTZWFyY2hTb25nc1JlcXVlc3QSFAoFcXVlcnkYASABKAlSBXF1ZXJ5');

@$core.Deprecated('Use searchSongsResponseDescriptor instead')
const SearchSongsResponse$json = {
  '1': 'SearchSongsResponse',
  '2': [
    {
      '1': 'songs',
      '3': 1,
      '4': 3,
      '5': 11,
      '6': '.music_room.v1.SongDTO',
      '10': 'songs'
    },
  ],
};

/// Descriptor for `SearchSongsResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List searchSongsResponseDescriptor = $convert.base64Decode(
    'ChNTZWFyY2hTb25nc1Jlc3BvbnNlEiwKBXNvbmdzGAEgAygLMhYubXVzaWNfcm9vbS52MS5Tb2'
    '5nRFRPUgVzb25ncw==');
