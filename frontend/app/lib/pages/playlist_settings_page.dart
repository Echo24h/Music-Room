import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import 'package:app/core/errors/app_error.dart';
import 'package:app/core/models/playlist/playlist_details.dart';
import 'package:app/core/models/playlist/playlist_member.dart';
import 'package:app/core/models/playlist/playlist_settings.dart';
import 'package:app/core/models/user/friend_summary.dart';
import 'package:app/core/widgets/busy_state.dart';
import 'package:app/core/widgets/user_avatar.dart';
import 'package:app/features/auth/presentation/stores/session_store.dart';
import 'package:app/features/music/playlist/data/playlist_source.dart';
import 'package:app/features/music/playlist/presentation/stores/playlist_settings_store.dart';
import 'package:app/features/user/data/user_source.dart';
import 'package:app/globals/app_router.dart';

/// A playlist's settings (`/playlists/:id/settings`), opened from its page:
/// its name, who can see it, who can edit its songs, and its people.
///
/// Everyone who can open the playlist sees all of it; the controls follow
/// the signed-in user's role (PlaylistRole): the owner and admins change the
/// settings and the members' roles, editors may invite too, only the owner
/// deletes. The server checks each change again.
///
/// Pops with true once the playlist is deleted, so its page closes as well.
class PlaylistSettingsPage extends StatefulWidget {
  final String publicId;

  const PlaylistSettingsPage({super.key, required this.publicId});

  @override
  State<PlaylistSettingsPage> createState() => _PlaylistSettingsPageState();
}

class _PlaylistSettingsPageState extends State<PlaylistSettingsPage>
    with BusyState<PlaylistSettingsPage> {
  late final PlaylistSettingsStore _store;
  late final String _userPublicId;

  @override
  void initState() {
    super.initState();
    // The router only lets a signed-in user reach this page.
    _userPublicId = (context.read<SessionStore>().state.value as SignedIn).user.publicId;
    _store = PlaylistSettingsStore(
      context.read<PlaylistEditorApi>(),
      context.read<PlaylistSettingsApi>(),
      context.read<SocialApi>(),
      widget.publicId,
      _userPublicId,
    )..start();
  }

  @override
  void dispose() {
    _store.stop();
    super.dispose();
  }

  Future<void> _rename(String current) async {
    final name = await showDialog<String>(
      context: context,
      builder: (context) => _RenameDialog(initial: current),
    );
    if (name != null && name.trim().isNotEmpty && name.trim() != current) {
      await run(() => _store.rename(name), message: _errorMessage);
    }
  }

  Future<void> _invite() async {
    final List<FriendSummary> friends;
    try {
      friends = await _store.invitableFriends();
    } on AppError catch (error) {
      showError(_errorMessage(error));
      return;
    }
    if (!mounted) {
      return;
    }
    final picked = await showModalBottomSheet<FriendSummary>(
      context: context,
      showDragHandle: true,
      builder: (context) => _InviteSheet(friends: friends),
    );
    if (picked != null && await run(() => _store.invite(picked), message: _errorMessage)) {
      showInfo('${picked.displayName} is in the playlist now.');
    }
  }

  Future<void> _delete(String name) async {
    final sure = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Delete $name?'),
        content: const Text('It disappears for everyone in it. This cannot be undone.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.of(context).pop(false), child: const Text('Cancel')),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Theme.of(context).colorScheme.error),
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if ((sure ?? false) && await run(_store.delete, message: _errorMessage) && mounted) {
      // Opened from its page, which closes too; reached directly (a link),
      // the playlists list is what is left.
      context.canPop() ? context.pop(true) : context.go(playlistsRoute);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Playlist settings')),
      body: ListenableBuilder(
        listenable: Listenable.merge([_store.details, _store.members]),
        builder: (context, _) {
          final details = _store.details.value;
          final playlist = details.data;
          if (playlist == null) {
            return details.hasError
                ? Center(
                    child: TextButton(onPressed: _store.refresh, child: const Text('Try again')),
                  )
                : const Center(child: CircularProgressIndicator());
          }
          return RefreshIndicator(
            onRefresh: _store.refresh,
            child: _settings(playlist, _store.myRole),
          );
        },
      ),
    );
  }

  Widget _settings(PlaylistDetails playlist, PlaylistRole role) {
    final theme = Theme.of(context);
    final hint = theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant);
    final manage = role.canManage && !busy;
    final members = _store.members.value.data;
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
      children: [
        ListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('Name'),
          subtitle: Text(playlist.name),
          trailing: role.canManage ? const Icon(Icons.edit_outlined) : null,
          onTap: manage ? () => _rename(playlist.name) : null,
        ),
        const SizedBox(height: 8),
        Text('Who can see it', style: theme.textTheme.titleSmall),
        const SizedBox(height: 8),
        SegmentedButton<PlaylistVisibility>(
          segments: [
            for (final v in PlaylistVisibility.values)
              ButtonSegment(value: v, label: Text(v.label)),
          ],
          selected: {playlist.visibility},
          onSelectionChanged: manage
              ? (picked) => run(() => _store.setVisibility(picked.single), message: _errorMessage)
              : null,
        ),
        const SizedBox(height: 4),
        Text(playlist.visibility.description, style: hint),
        const SizedBox(height: 16),
        Text('Who can edit songs', style: theme.textTheme.titleSmall),
        const SizedBox(height: 8),
        SegmentedButton<EditLicense>(
          segments: [
            for (final l in EditLicense.values) ButtonSegment(value: l, label: Text(l.label)),
          ],
          selected: {playlist.editLicense},
          onSelectionChanged: manage
              ? (picked) => run(() => _store.setEditLicense(picked.single), message: _errorMessage)
              : null,
        ),
        const SizedBox(height: 4),
        Text(playlist.editLicense.description, style: hint),
        if (!role.canManage) ...[
          const SizedBox(height: 4),
          Text('Only its owner and admins can change these.', style: hint),
        ],
        const SizedBox(height: 24),
        Row(
          children: [
            Expanded(
              child: Text(
                members == null ? 'Invited people' : 'Invited people (${members.length})',
                style: theme.textTheme.titleMedium,
              ),
            ),
            if (role.canInvite)
              TextButton.icon(
                onPressed: busy ? null : _invite,
                icon: const Icon(Icons.person_add_alt_1_outlined),
                label: const Text('Invite'),
              ),
          ],
        ),
        if (members == null)
          _store.members.value.hasError
              ? const Padding(
                  padding: EdgeInsets.symmetric(vertical: 16),
                  child: Text('The invited people could not be loaded. Pull to retry.'),
                )
              : const Padding(
                  padding: EdgeInsets.all(16),
                  child: Center(child: CircularProgressIndicator()),
                )
        else
          for (final member in members)
            _MemberTile(
              member: member,
              me: member.publicId == _userPublicId,
              onOpen: () => context.push(userPath(member.publicId)),
            ),
        if (role.canDelete) ...[
          const SizedBox(height: 32),
          Center(
            child: TextButton.icon(
              onPressed: busy ? null : () => _delete(playlist.name),
              style: TextButton.styleFrom(foregroundColor: theme.colorScheme.error),
              icon: const Icon(Icons.delete_outline),
              label: const Text('Delete playlist'),
            ),
          ),
        ],
      ],
    );
  }
}

String _errorMessage(AppError error) => switch (error) {
      UnauthorizedError() => "You can't change this playlist.",
      NotFoundError() => 'This playlist or this person no longer exists.',
      NetworkError() => 'Cannot reach the server. Check your connection.',
      _ => 'Something went wrong. Please try again.',
    };

/// One invited person. The subject knows two kinds only -- the owner and
/// the people invited -- so that is all the list says; an admin (an invited
/// person who may also change these settings) says so.
class _MemberTile extends StatelessWidget {
  final PlaylistMember member;
  final bool me;
  final VoidCallback onOpen;

  const _MemberTile({required this.member, required this.me, required this.onOpen});

  @override
  Widget build(BuildContext context) {
    final muted = TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant);
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: UserAvatar(url: member.avatarUrl, name: member.displayName),
      title: Text(me ? '${member.displayName} (you)' : member.displayName,
          maxLines: 1, overflow: TextOverflow.ellipsis),
      onTap: me ? null : onOpen,
      trailing: Text(
        switch (member.role) {
          PlaylistRole.owner => 'Owner',
          PlaylistRole.admin => 'Invited · can manage',
          _ => 'Invited',
        },
        style: muted,
      ),
    );
  }
}

class _RenameDialog extends StatefulWidget {
  final String initial;

  const _RenameDialog({required this.initial});

  @override
  State<_RenameDialog> createState() => _RenameDialogState();
}

class _RenameDialogState extends State<_RenameDialog> {
  late final _name = TextEditingController(text: widget.initial);

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Rename playlist'),
      content: TextField(
        controller: _name,
        autofocus: true,
        textCapitalization: TextCapitalization.sentences,
        decoration: const InputDecoration(labelText: 'Name'),
        onSubmitted: (value) => Navigator.of(context).pop(value),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Cancel')),
        TextButton(
          onPressed: () => Navigator.of(context).pop(_name.text),
          child: const Text('Rename'),
        ),
      ],
    );
  }
}

/// The friends who can be invited; picking one closes the sheet with them.
class _InviteSheet extends StatelessWidget {
  final List<FriendSummary> friends;

  const _InviteSheet({required this.friends});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: Text('Invite a friend', style: Theme.of(context).textTheme.titleMedium),
          ),
          if (friends.isEmpty)
            const Padding(
              padding: EdgeInsets.fromLTRB(16, 8, 16, 24),
              child: Text('All your friends are already in it, or you have none yet.'),
            )
          else
            Flexible(
              child: ListView(
                shrinkWrap: true,
                children: [
                  for (final friend in friends)
                    ListTile(
                      leading: UserAvatar(url: friend.avatarUrl, name: friend.displayName),
                      title: Text(friend.displayName),
                      onTap: () => Navigator.of(context).pop(friend),
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
