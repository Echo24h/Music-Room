import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import 'package:app/core/models/playlist/library_playlist.dart';
import 'package:app/core/sources/source_state.dart';
import 'package:app/core/widgets/filter_pills.dart';
import 'package:app/core/widgets/search_field.dart';
import 'package:app/features/auth/presentation/stores/session_store.dart';
import 'package:app/features/home/presentation/widgets/home_section.dart';
import 'package:app/features/music/playlist/data/playlist_source.dart';
import 'package:app/features/music/playlist/presentation/stores/library_store.dart';
import 'package:app/features/music/playlist/presentation/widgets/create_playlist_sheet.dart';
import 'package:app/features/music/playlist/presentation/widgets/library_playlist_tile.dart';
import 'package:app/globals/app_router.dart';
import 'package:app/pages/main_app_bar.dart';
import 'package:app/pages/main_shell.dart';

/// The Playlists tab: two pills, the user's Library and every Public
/// playlist (searched), and the list under them.
///
/// The selected pill is the page's address (`/playlists?filter=public`), so
/// tapping a pill is a navigation. Two consequences: another screen can open
/// the page on a given pill, and arriving through the tab bar, which always
/// goes to `/playlists`, shows the Library. Changing the address rebuilds this widget
/// with a new [filter] but keeps its state, so the library is loaded once.
class PlaylistsPage extends StatefulWidget {
  final LibraryFilter filter;

  const PlaylistsPage({super.key, this.filter = LibraryFilter.library});

  @override
  State<PlaylistsPage> createState() => _PlaylistsPageState();
}

class _PlaylistsPageState extends State<PlaylistsPage> with ReloadWhenShown<PlaylistsPage> {
  late final LibraryStore _store;
  final _search = TextEditingController();

  /// The list's pull-to-refresh, which the top bar's button runs: the same
  /// spinner, and the list of the pill shown (only one is built at a time).
  final _refresh = GlobalKey<RefreshIndicatorState>();

  @override
  void initState() {
    super.initState();
    // The router only lets a signed-in user reach the tabs.
    final user = (context.read<SessionStore>().state.value as SignedIn).user;
    _store = LibraryStore(context.read<PlaylistApi>(), user.publicId, user.displayName)..start();
    _onFilter();
    // Back on the tab, what changed elsewhere shows: a playlist deleted from
    // Home, one shared with the user. The pill and the search stay.
    watchTab();
  }

  @override
  int get tabIndex => 1;

  @override
  void onShownAgain() => _store.reloadLibrary();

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

  void _select(LibraryFilter tapped) {
    final value = tapped.queryValue;
    context.go(Uri(
      path: playlistsRoute,
      queryParameters: value == null ? null : {'filter': value},
    ).toString());
  }

  /// Opens the new playlist once created, as Spotify does; back from it, it
  /// is at the top of the list, with the songs added meanwhile.
  Future<void> _create() async {
    final created = await showCreatePlaylistSheet(context, _store.create);
    if (created != null && mounted) {
      await context.push(playlistPath(created.publicId));
      _store.reloadLibrary();
    }
  }

  @override
  Widget build(BuildContext context) {
    final public = widget.filter == LibraryFilter.public;
    return Scaffold(
      appBar: MainAppBar(onRefresh: () => _refresh.currentState?.show()),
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
          if (public) ...[
            SearchField(
              controller: _search,
              onChanged: _store.search,
              hintText: 'Search public playlists',
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 4),
              child: Align(
                alignment: Alignment.centerLeft,
                // V.2.3: "people with the same musical tastes".
                child: FilterChip(
                  avatar: const Icon(Icons.auto_awesome, size: 18),
                  // The icon stays: a check over it reads as a grey blot.
                  showCheckmark: false,
                  label: const Text('My taste'),
                  tooltip: 'Only playlists by people who like a genre you like',
                  selected: _store.myTaste,
                  onSelected: (on) {
                    setState(() {}); // the chip and the empty text follow
                    _store.setMyTaste(on);
                  },
                ),
              ),
            ),
          ],
          Expanded(child: public ? _publicList() : _libraryList()),
        ],
      ),
    );
  }

  Widget _libraryList() {
    return ValueListenableBuilder(
      valueListenable: _store.library,
      builder: (context, state, _) {
        return _PlaylistList(
          refreshKey: _refresh,
          state: state,
          items: state.data,
          empty: 'Your playlists, the ones shared with you and your friends\' show up here.',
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
          refreshKey: _refresh,
          state: state,
          items: state.data,
          empty: switch ((query.isEmpty, _store.myTaste)) {
            (true, false) => 'No public playlists yet.',
            (false, false) => 'No public playlist matches “$query”.',
            // Also what someone sees who picked no genres: say where to.
            (_, true) => 'No public playlist by someone with your taste'
                '${query.isEmpty ? '' : ' matches “$query”'}. '
                'Your music preferences, in your profile, decide what matches.',
          },
          onRefresh: _store.reloadPublic,
          onRetry: _store.retryPublic,
          onNearEnd: _store.loadMorePublic,
        );
      },
    );
  }
}

/// The list under the pills, with its loading, error and empty states. Always
/// scrollable, so pull-to-refresh works on an empty or failed list too.
class _PlaylistList extends StatelessWidget {
  final Key refreshKey;
  final ListState<LibraryPlaylist> state;

  /// What to show; null until the first load succeeds.
  final List<LibraryPlaylist>? items;
  final String empty;
  final Future<void> Function() onRefresh;
  final Future<void> Function() onRetry;

  /// Called as the last rows are built, to fetch the next page.
  final Future<void> Function()? onNearEnd;

  const _PlaylistList({
    required this.refreshKey,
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
      key: refreshKey,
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
            // Back from the playlist, read the list again: the counts and the
            // cover shown here are from before what was done there.
            return LibraryPlaylistTile(playlist: rows[row], onReturn: onRefresh);
          }
          return footer[row - rows.length];
        },
      ),
    );
  }
}
