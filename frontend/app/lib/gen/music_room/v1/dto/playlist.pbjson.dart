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
    {'1': 'title', '3': 4, '4': 1, '5': 9, '10': 'title'},
    {'1': 'image_url', '3': 5, '4': 1, '5': 9, '10': 'imageUrl'},
    {'1': 'track_count', '3': 6, '4': 1, '5': 5, '10': 'trackCount'},
    {'1': 'is_my_playlist', '3': 7, '4': 1, '5': 8, '10': 'isMyPlaylist'},
    {
      '1': 'participant_avatars',
      '3': 8,
      '4': 3,
      '5': 9,
      '10': 'participantAvatars'
    },
  ],
};

/// Descriptor for `PlaylistDTO`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List playlistDTODescriptor = $convert.base64Decode(
    'CgtQbGF5bGlzdERUTxIOCgJpZBgBIAEoA1ICaWQSGwoJcHVibGljX2lkGAIgASgJUghwdWJsaW'
    'NJZBIZCghvd25lcl9pZBgDIAEoA1IHb3duZXJJZBIUCgV0aXRsZRgEIAEoCVIFdGl0bGUSGwoJ'
    'aW1hZ2VfdXJsGAUgASgJUghpbWFnZVVybBIfCgt0cmFja19jb3VudBgGIAEoBVIKdHJhY2tDb3'
    'VudBIkCg5pc19teV9wbGF5bGlzdBgHIAEoCFIMaXNNeVBsYXlsaXN0Ei8KE3BhcnRpY2lwYW50'
    'X2F2YXRhcnMYCCADKAlSEnBhcnRpY2lwYW50QXZhdGFycw==');
