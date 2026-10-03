import 'package:app/core/errors/app_error.dart';
import 'package:app/core/models/event/event_details.dart';
import 'package:app/core/models/event/event_playback.dart';
import 'package:app/core/models/event/event_summary.dart';
import 'package:app/features/event/data/event_source.dart';

import '../home/fake_home_apis.dart' as home;
import 'fake_live_event_api.dart';

/// A song that played, suggested by [by], with [votes].
PlayedSong played(String title, {int votes = 0, String? by, bool skipped = false}) =>
    PlayedSong(track: track(title), voteCount: votes, suggestedBy: by, skipped: skipped);

/// In-memory [EventInfoApi]. Answers with [eventSummary], [queued],
/// [guestList] and [eventRecap]; throws [failure] from every call, or
/// [recapFailure] from recap only.
class FakeEventInfoApi implements EventInfoApi {
  EventSummary eventSummary = home.event('e1');
  List<QueueEntry> queued = const [];
  List<EventMember> guestList = const [];
  EventRecap eventRecap = const EventRecap();
  AppError? failure;
  AppError? recapFailure;

  void _fail() {
    if (failure != null) {
      throw failure!;
    }
  }

  @override
  Future<EventSummary> event(String eventPublicId, String viewerPublicId) async {
    _fail();
    return eventSummary;
  }

  @override
  Future<List<QueueEntry>> queue(String eventPublicId, String viewerPublicId) async {
    _fail();
    return queued;
  }

  @override
  Future<List<EventMember>> members(String eventPublicId, String viewerPublicId) async {
    _fail();
    return guestList;
  }

  @override
  Future<EventRecap> recap(String eventPublicId, String viewerPublicId) async {
    _fail();
    if (recapFailure != null) {
      throw recapFailure!;
    }
    return eventRecap;
  }
}
