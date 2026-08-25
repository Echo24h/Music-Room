// This is a generated file - do not edit.
//
// Generated from music_room/v1/dto/playlist.proto.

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

@$core.Deprecated('Use playlistDTODescriptor instead')
const PlaylistDTO$json = {
  '1': 'PlaylistDTO',
  '2': [
    {'1': 'id', '3': 1, '4': 1, '5': 3, '10': 'id'},
    {'1': 'public_id', '3': 2, '4': 1, '5': 9, '10': 'publicId'},
    {'1': 'owner_id', '3': 3, '4': 1, '5': 3, '10': 'ownerId'},
    {'1': 'name', '3': 4, '4': 1, '5': 9, '10': 'name'},
    {'1': 'cover_image_id', '3': 5, '4': 1, '5': 9, '10': 'coverImageId'},
    {'1': 'visibility', '3': 6, '4': 1, '5': 9, '10': 'visibility'},
    {'1': 'song_count', '3': 7, '4': 1, '5': 5, '10': 'songCount'},
    {
      '1': 'total_duration_seconds',
      '3': 8,
      '4': 1,
      '5': 5,
      '10': 'totalDurationSeconds'
    },
    {'1': 'deleted_at', '3': 9, '4': 1, '5': 3, '10': 'deletedAt'},
    {'1': 'created_at', '3': 10, '4': 1, '5': 3, '10': 'createdAt'},
    {'1': 'updated_at', '3': 11, '4': 1, '5': 3, '10': 'updatedAt'},
  ],
};

/// Descriptor for `PlaylistDTO`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List playlistDTODescriptor = $convert.base64Decode(
    'CgtQbGF5bGlzdERUTxIOCgJpZBgBIAEoA1ICaWQSGwoJcHVibGljX2lkGAIgASgJUghwdWJsaW'
    'NJZBIZCghvd25lcl9pZBgDIAEoA1IHb3duZXJJZBISCgRuYW1lGAQgASgJUgRuYW1lEiQKDmNv'
    'dmVyX2ltYWdlX2lkGAUgASgJUgxjb3ZlckltYWdlSWQSHgoKdmlzaWJpbGl0eRgGIAEoCVIKdm'
    'lzaWJpbGl0eRIdCgpzb25nX2NvdW50GAcgASgFUglzb25nQ291bnQSNAoWdG90YWxfZHVyYXRp'
    'b25fc2Vjb25kcxgIIAEoBVIUdG90YWxEdXJhdGlvblNlY29uZHMSHQoKZGVsZXRlZF9hdBgJIA'
    'EoA1IJZGVsZXRlZEF0Eh0KCmNyZWF0ZWRfYXQYCiABKANSCWNyZWF0ZWRBdBIdCgp1cGRhdGVk'
    'X2F0GAsgASgDUgl1cGRhdGVkQXQ=');

@$core.Deprecated('Use playlistSongDTODescriptor instead')
const PlaylistSongDTO$json = {
  '1': 'PlaylistSongDTO',
  '2': [
    {'1': 'id', '3': 1, '4': 1, '5': 3, '10': 'id'},
    {'1': 'playlist_id', '3': 2, '4': 1, '5': 3, '10': 'playlistId'},
    {'1': 'song_id', '3': 3, '4': 1, '5': 3, '10': 'songId'},
    {'1': 'position', '3': 4, '4': 1, '5': 5, '10': 'position'},
    {'1': 'added_by_id', '3': 5, '4': 1, '5': 3, '10': 'addedById'},
    {'1': 'created_at', '3': 6, '4': 1, '5': 3, '10': 'createdAt'},
    {
      '1': 'song',
      '3': 7,
      '4': 1,
      '5': 11,
      '6': '.music_room.v1.SongDTO',
      '10': 'song'
    },
  ],
};

/// Descriptor for `PlaylistSongDTO`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List playlistSongDTODescriptor = $convert.base64Decode(
    'Cg9QbGF5bGlzdFNvbmdEVE8SDgoCaWQYASABKANSAmlkEh8KC3BsYXlsaXN0X2lkGAIgASgDUg'
    'pwbGF5bGlzdElkEhcKB3NvbmdfaWQYAyABKANSBnNvbmdJZBIaCghwb3NpdGlvbhgEIAEoBVII'
    'cG9zaXRpb24SHgoLYWRkZWRfYnlfaWQYBSABKANSCWFkZGVkQnlJZBIdCgpjcmVhdGVkX2F0GA'
    'YgASgDUgljcmVhdGVkQXQSKgoEc29uZxgHIAEoCzIWLm11c2ljX3Jvb20udjEuU29uZ0RUT1IE'
    'c29uZw==');
