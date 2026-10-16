/// Who can find and open an event (`events.visibility`).
enum EventVisibility {
  public('public', 'Public', 'Anyone can find it and join in.'),
  private('private', 'Private', 'Only invited people can find it and vote.');

  final String wire;
  final String label;
  final String description;

  const EventVisibility(this.wire, this.label, this.description);

  /// An unknown value is [public], the server's default.
  static EventVisibility fromWire(String value) =>
      values.firstWhere((v) => v.wire == value, orElse: () => public);
}

/// Who can suggest songs and vote (`events.vote_license`). Like a playlist's
/// edit licence, on a private event "everyone" still means only the people
/// who can see it.
///
/// The server's third licence, `location_time` (only at the venue, during a
/// time window), is not offered: it needs a venue, a radius and a vote
/// window, which means a map and geolocation (docs/todo.md §10).
enum VoteLicense {
  everyone(
    'everyone',
    'Anyone who can see it',
    'Anyone who can find it can suggest songs and vote.',
  ),
  invitedOnly(
    'invited_only',
    'Only invited people',
    'Only the people invited to it can suggest songs and vote. Everyone else can listen.',
  );

  final String wire;
  final String label;

  /// What the choice means, in a sentence, under the picker.
  final String description;

  const VoteLicense(this.wire, this.label, this.description);

  /// Null for `location_time`, which only the create form sets.
  static VoteLicense? fromWire(String value) => values.where((l) => l.wire == value).firstOrNull;
}

/// Who can vote, in words, for any licence the server sends ([VoteLicense]
/// only lists the ones the create form offers). An unknown value reads as the
/// server's default.
String voteLicenseLabel(String wire) => switch (wire) {
      'invited_only' => 'Only invited people can vote',
      'location_time' => 'Only at the venue, during the vote window',
      _ => 'Anyone who can see it can vote',
    };
