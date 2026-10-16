import 'package:flutter/foundation.dart';

import 'package:app/core/models/event/event_playback.dart';

/// Someone invited to an event, or its host (ListEventMembers).
@immutable
class EventMember {
  final String displayName;

  /// What opens their profile (`/users/:id`). Null only if the server sent
  /// none.
  final String? publicId;

  /// Absolute URL of their picture, or null if they have none.
  final String? avatarUrl;

  /// owner | admin | editor | viewer, as the server sends it. The host is
  /// the owner; an invited user is a viewer.
  final String role;

  final DateTime? joinedAt;

  const EventMember({
    required this.displayName,
    required this.role,
    this.publicId,
    this.avatarUrl,
    this.joinedAt,
  });

  bool get isHost => role == 'owner';

  @override
  bool operator ==(Object other) =>
      other is EventMember &&
      other.displayName == displayName &&
      other.publicId == publicId &&
      other.avatarUrl == avatarUrl &&
      other.role == role &&
      other.joinedAt == joinedAt;

  @override
  int get hashCode => Object.hash(displayName, publicId, avatarUrl, role, joinedAt);
}

/// A song an event played (or skipped), for its recap.
@immutable
class PlayedSong {
  final EventTrack track;

  /// The votes it had when it played: voting stops once a song leaves the
  /// queue.
  final int voteCount;

  /// Null when the server did not record it.
  final DateTime? playedAt;
  final bool skipped;

  /// Who suggested it; null when their account is gone.
  final String? suggestedBy;

  const PlayedSong({
    required this.track,
    required this.voteCount,
    this.playedAt,
    this.skipped = false,
    this.suggestedBy,
  });

  @override
  bool operator ==(Object other) =>
      other is PlayedSong &&
      other.track == track &&
      other.voteCount == voteCount &&
      other.playedAt == playedAt &&
      other.skipped == skipped &&
      other.suggestedBy == suggestedBy;

  @override
  int get hashCode => Object.hash(track, voteCount, playedAt, skipped, suggestedBy);
}

/// What an event has been (GetEventRecap): the songs it played, in order, and
/// its totals. The highlights are worked out here rather than sent, since
/// they only need [played].
@immutable
class EventRecap {
  final List<PlayedSong> played;
  final int votesCast;

  /// Every song suggested, played or not.
  final int songsSuggested;

  /// Distinct people who suggested a song or voted. On a public event they
  /// need not be [members], so this can be the larger number.
  final int participants;

  /// The host plus everyone invited.
  final int members;

  const EventRecap({
    this.played = const [],
    this.votesCast = 0,
    this.songsSuggested = 0,
    this.participants = 0,
    this.members = 0,
  });

  /// How long music played, if every song that was not skipped played to its
  /// end — the server does not record when a song stopped.
  Duration get listeningTime => played
      .where((song) => !song.skipped)
      .fold(Duration.zero, (total, song) => total + song.track.duration);

  /// The played song with the most votes; on a tie, the first to play. Null
  /// when nothing played.
  PlayedSong? get mostVoted {
    PlayedSong? best;
    for (final song in played) {
      if (best == null || song.voteCount > best.voteCount) {
        best = song;
      }
    }
    return best;
  }

  /// Whoever suggested the most played songs; on a tie, whoever got there
  /// first. Null when nothing played, or no suggester is known.
  ({String name, int songs})? get topSuggester {
    final counts = <String, int>{};
    for (final song in played) {
      final name = song.suggestedBy;
      if (name != null) {
        counts[name] = (counts[name] ?? 0) + 1;
      }
    }
    ({String name, int songs})? top;
    // A map keeps insertion order, so the first to reach a count wins a tie.
    counts.forEach((name, songs) {
      if (top == null || songs > top!.songs) {
        top = (name: name, songs: songs);
      }
    });
    return top;
  }

  @override
  bool operator ==(Object other) =>
      other is EventRecap &&
      listEquals(other.played, played) &&
      other.votesCast == votesCast &&
      other.songsSuggested == songsSuggested &&
      other.participants == participants &&
      other.members == members;

  @override
  int get hashCode =>
      Object.hash(Object.hashAll(played), votesCast, songsSuggested, participants, members);
}
