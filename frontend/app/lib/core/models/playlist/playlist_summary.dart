import 'package:flutter/foundation.dart';

/// A playlist as a list shows it.
@immutable
class PlaylistSummary {
  final String publicId;
  final String name;
  final String? coverUrl;
  final int songCount;

  const PlaylistSummary({
    required this.publicId,
    required this.name,
    required this.songCount,
    this.coverUrl,
  });

  @override
  bool operator ==(Object other) =>
      other is PlaylistSummary &&
      other.publicId == publicId &&
      other.name == name &&
      other.coverUrl == coverUrl &&
      other.songCount == songCount;

  @override
  int get hashCode => Object.hash(publicId, name, coverUrl, songCount);
}
