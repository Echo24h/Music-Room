import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import 'package:app/core/models/playlist/library_playlist.dart';
import 'package:app/core/sources/source_state.dart';
import 'package:app/core/widgets/filter_pills.dart';
import 'package:app/features/auth/presentation/stores/session_store.dart';
import 'package:app/features/home/presentation/widgets/home_section.dart';
import 'package:app/features/music/playlist/data/playlist_source.dart';
import 'package:app/features/music/playlist/presentation/stores/library_store.dart';
import 'package:app/features/music/playlist/presentation/widgets/create_playlist_sheet.dart';
import 'package:app/features/music/playlist/presentation/widgets/library_playlist_tile.dart';
import 'package:app/globals/app_router.dart';
import 'package:app/pages/main_app_bar.dart';

/// The Playlists tab: pills to pick which playlists to show (All, Mine,
/// Shared with me, Friends', Public), and the list under them.
///
/// The selected pill is the page's address (`/playlists?filter=mine`), so
/// tapping a pill is a navigation. Two consequences: another screen can open
/// the page on a given pill, and arriving through the tab bar, which always
/// goes to `/playlists`, shows All. Changing the address rebuilds this widget
/// with a new [filter] but keeps its state, so the library is loaded once.
class PlaylistsPage extends StatefulWidget {
  final LibraryFilter filter;

  const PlaylistsPage({super.key, this.filter = LibraryFilter.all});

  @override
  State<PlaylistsPage> createState() => _PlaylistsPageState();
}

class _PlaylistsPageState extends State<PlaylistsPage> {
  late final LibraryStore _store;
  final _search = TextEditingController();

  @override
  void initState() {
    super.initState();
    // The router only lets a signed-in user reach the tabs.
    final user = (context.read<SessionStore>().state.value as SignedIn).user;
    _store = LibraryStore(context.read<PlaylistApi>(), user.publicId, user.displayName)..start();
    _onFilter();
  }

  @override
  void didUpdateWidget(PlaylistsPage old) {
    super.didUpdateWidget(old);
    if (old.filter != widget.filter) {
      _onFilter();
    }
  }

  void _onFilter() {
    if (widget.filter == LibraryFilter.public) {
      _store.ensurePublicLoaded();
    }
  }

  @override
  void dispose() {
    _store.stop();
    _search.dispose();
    super.dispose();
  }

  /// Tapping the selected pill goes back to All, like Spotify's clear button.
  void _select(LibraryFilter tapped) {
    final next = tapped == widget.filter ? LibraryFilter.all : tapped;
    final value = next.queryValue;
    context.go(Uri(
      path: playlistsRoute,
      queryParameters: value == null ? null : {'filter': value},
    ).toString());
  }

  /// Opens the new playlist once created, as Spotify does; back from it, it
  /// is at the top of the list.
  Future<void> _create() async {
    final created = await showCreatePlaylistSheet(context, _store.create);
    if (created != null && mounted) {
      context.push(playlistPath(created.publicId));
    }
  }

  @override
  Widget build(BuildContext context) {
    final public = widget.filter == LibraryFilter.public;
    return Scaffold(
      appBar: const MainAppBar(),
      body: Column(
        children: [
          FilterPills(
            values: LibraryFilter.values,
            selected: widget.filter,
            label: (filter) => filter.label,
            onTap: _select,
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: SizedBox(
              width: double.infinity,
              child: FilledButton.tonalIcon(
                onPressed: _create,
                icon: const Icon(Icons.add),
                label: const Text('Create playlist'),
              ),
            ),
          ),
          if (public) _SearchField(controller: _search, onChanged: _store.search),
          Expanded(child: public ? _publicList() : _libraryList()),
        ],
      ),
    );
  }

  Widget _libraryList() {
    return ValueListenableBuilder(
      valueListenable: _store.library,
      builder: (context, state, _) {
        final filter = widget.filter;
        return _PlaylistList(
          state: state,
          items: state.data?.where(filter.matches).toList(),
          empty: switch (filter) {
            LibraryFilter.mine => 'You have no playlists yet.',
            LibraryFilter.shared => 'Playlists people invite you to edit show up here.',
            LibraryFilter.friends => "Your friends' public playlists show up here.",
            _ => 'Your playlists, the ones shared with you and your friends\' show up here.',
          },
          onRefresh: _store.reloadLibrary,
          onRetry: _store.reloadLibrary,
        );
      },
    );
  }

  Widget _publicList() {
    return ValueListenableBuilder(
      valueListenable: _store.publicResults,
      builder: (context, state, _) {
        final query = _store.resultsQuery;
        return _PlaylistList(
          state: state,
          items: state.data,
          empty:
              query.isEmpty ? 'No public playlists yet.' : 'No public playlist matches “$query”.',
          onRefresh: _store.reloadPublic,
          onRetry: _store.retryPublic,
          onNearEnd: _store.loadMorePublic,
        );
      },
    );
  }
}

class _SearchField extends StatelessWidget {
  final TextEditingController controller;
  final ValueChanged<String> onChanged;

  const _SearchField({required this.controller, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
      child: TextField(
        controller: controller,
        onChanged: onChanged,
        textInputAction: TextInputAction.search,
        decoration: InputDecoration(
          hintText: 'Search public playlists',
          prefixIcon: const Icon(Icons.search),
          border: const OutlineInputBorder(),
          isDense: true,
          // Rebuilt with the text, so the clear button shows only when there
          // is something to clear.
          suffixIcon: ListenableBuilder(
            listenable: controller,
            builder: (context, _) => controller.text.isEmpty
                ? const SizedBox.shrink()
                : IconButton(
                    tooltip: 'Clear search',
                    icon: const Icon(Icons.clear),
                    onPressed: () {
                      controller.clear();
                      onChanged('');
                    },
                  ),
          ),
        ),
      ),
    );
  }
}

/// The list under the pills, with its loading, error and empty states. Always
/// scrollable, so pull-to-refresh works on an empty or failed list too.
class _PlaylistList extends StatelessWidget {
  final ListState<LibraryPlaylist> state;

  /// What to show; null until the first load succeeds.
  final List<LibraryPlaylist>? items;
  final String empty;
  final Future<void> Function() onRefresh;
  final Future<void> Function() onRetry;

  /// Called as the last rows are built, to fetch the next page.
  final Future<void> Function()? onNearEnd;

  const _PlaylistList({
    required this.state,
    required this.items,
    required this.empty,
    required this.onRefresh,
    required this.onRetry,
    this.onNearEnd,
  });

  static const _placeholderHeight = 240.0;

  @override
  Widget build(BuildContext context) {
    final items = this.items;
    final error = state.error;
    final List<Widget> fallback;
    if (items == null) {
      fallback = [
        if (error != null)
          SectionPlaceholder.error(error, height: _placeholderHeight, onRetry: onRetry)
        else
          const SectionPlaceholder.loading(height: _placeholderHeight),
      ];
    } else if (items.isEmpty && error == null) {
      fallback = [SectionPlaceholder.message(empty, height: _placeholderHeight)];
    } else {
      fallback = const [];
    }

    // After the rows: a spinner while the next page loads, or the error of
    // the last request with its retry (the rows above are still valid).
    final footer = <Widget>[
      if (items != null && state.isFetchingMore)
        const SectionPlaceholder.loading(height: 72)
      else if (items != null && error != null)
        SectionPlaceholder.error(error, height: 96, onRetry: onRetry),
    ];
    final rows = items ?? const <LibraryPlaylist>[];

    return RefreshIndicator(
      onRefresh: onRefresh,
      child: ListView.builder(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.only(bottom: 24),
        itemCount: fallback.length + rows.length + footer.length,
        itemBuilder: (context, i) {
          if (i < fallback.length) {
            return fallback[i];
          }
          final row = i - fallback.length;
          if (row < rows.length) {
            // Building one of the last rows means the user is near the end.
            // After the frame: the store's state must not change mid-build.
            final onNearEnd = this.onNearEnd;
            if (onNearEnd != null && row >= rows.length - 5) {
              WidgetsBinding.instance.addPostFrameCallback((_) => onNearEnd());
            }
            return LibraryPlaylistTile(playlist: rows[row]);
          }
          return footer[row - rows.length];
        },
      ),
    );
  }
}
