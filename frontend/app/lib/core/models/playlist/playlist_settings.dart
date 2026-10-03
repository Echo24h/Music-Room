/// Who can find and open a playlist (`playlists.visibility`).
enum PlaylistVisibility {
  public('public', 'Public', 'Anyone can find and open it.'),
  private('private', 'Private', 'Only people you invite can open it.');

  final String wire;
  final String label;
  final String description;

  const PlaylistVisibility(this.wire, this.label, this.description);
}

/// Who can add and remove songs (`playlists.edit_license`). Independent of
/// [PlaylistVisibility]: on a private playlist "everyone" still means only
/// the people who can see it, that is its members.
enum EditLicense {
  everyone('everyone', 'Anyone who can see it'),
  invitedOnly('invited_only', 'Only people I invite');

  final String wire;
  final String label;

  const EditLicense(this.wire, this.label);
}
