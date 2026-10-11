import 'package:chihuahua/chihuahua.dart';

import 'package:app/core/mapping/event.mapping.dart';
import 'package:app/core/models/event/event_playback.dart';
import 'package:app/gen/chihuahua/v1/chihuahua.event.dart' as app_events;
import 'package:app/gen/music_room/v1/services/music_provider_service.pb.dart';

abstract interface class SongSearchApi {
  Future<List<EventTrack>> searchSongs(String query);
}

/// Chihuahua-native song catalog service for searching Deezer tracks.
class CatalogService implements SongSearchApi {
  final ChihuahuaClient client;

  CatalogService(this.client);

  @override
  Future<List<EventTrack>> searchSongs(String query) async {
    final (response, _) = await client.commandContext.call<SearchSongsRequest, SearchSongsResponse>(
      event: app_events.EventRegistry.musicProviderService_searchSongs,
      request: SearchSongsRequest(query: query),
    );
    return [for (final song in response.songs) song.toTrack()];
  }
}

typedef SongSearchSource = CatalogService;
