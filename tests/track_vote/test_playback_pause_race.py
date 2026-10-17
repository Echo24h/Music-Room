"""SetEventPlayback(is_paused=False) sur un événement dont la SESSION est en
pause (events.status == 'paused', après PauseEvent ou le seed) : l'app n'a
qu'un bouton lecture, donc l'hôte qui appuie dessus reprend aussi la
session (internal/event/playback.go). Sans ça, le morceau restait affiché en
pause pour tout le monde, playbackStateDTO dérivant "en pause" du statut.

Une pause, elle, laisse la session comme elle est : seul un appui sur
lecture la fait remonter en 'live', jamais un minuteur tout seul."""


def test_play_on_a_paused_event_resumes_it(
    make_user, make_song, create_event, start_event, suggest, pause_event, set_playback,
    get_event, get_playback,
):
    host = make_user()
    _, body = create_event(host)
    event_id = int(body["event"]["id"])
    start_event(event_id, host)
    suggest(event_id, host, make_song())
    suggest(event_id, host, make_song())
    status, _ = pause_event(event_id, host)
    assert status == 200

    status, _ = set_playback(event_id, host, is_paused=False, position_ms=0)
    assert status == 200

    status, body = get_event(event_id, host)
    assert status == 200
    assert body["event"]["status"] == "live"
    status, body = get_playback(event_id, host)
    assert status == 200
    assert body["playback"]["isPaused"] is False


def test_pausing_the_song_leaves_the_event_paused(
    make_user, make_song, create_event, start_event, suggest, pause_event, set_playback, get_event
):
    host = make_user()
    _, body = create_event(host)
    event_id = int(body["event"]["id"])
    start_event(event_id, host)
    suggest(event_id, host, make_song())
    status, _ = pause_event(event_id, host)
    assert status == 200

    status, _ = set_playback(event_id, host, is_paused=True, position_ms=0)
    assert status == 200

    status, body = get_event(event_id, host)
    assert status == 200
    assert body["event"]["status"] == "paused"
