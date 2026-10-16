"""GetEventPlayback.is_paused n'est pas un miroir brut de la colonne
event_playback_states.is_paused : il est vrai aussi dès que l'événement
n'est pas 'live' (scheduled, paused, ended) -- dérivé à la lecture
(playbackStateDTO, internal/event/playback.go), pas synchronisé à
l'écriture. Trouvé en se demandant si PauseEvent/ResumeEvent faisaient
doublon avec SetEventPlayback : sans ce fix, un event mis en pause via
PauseEvent affichait quand même isPaused=false, laissant un client
extrapoler la position du morceau indéfiniment (docs/api/event-service.md
§Radio : "position_ms + (now - updated_at) quand !is_paused")."""


def test_pausing_the_event_reports_playback_as_paused(
    make_user, make_song, create_event, start_event, suggest, play_next, pause_event, get_playback
):
    host = make_user()
    _, body = create_event(host)
    event_id = int(body["event"]["id"])
    start_event(event_id, host)
    suggest(event_id, host, make_song())
    play_next(event_id, host)  # l'hôte appuie sur lecture : rien ne démarre tout seul (D3).

    status, body = get_playback(event_id, host)
    assert status == 200
    assert body["playback"]["isPaused"] is False  # live, morceau non explicitement en pause.

    status, _ = pause_event(event_id, host)
    assert status == 200

    status, body = get_playback(event_id, host)
    assert status == 200
    assert body["playback"]["isPaused"] is True


def test_resuming_the_event_reports_playback_as_unpaused(
    make_user, make_song, create_event, start_event, suggest, play_next, pause_event, resume_event,
    get_playback,
):
    host = make_user()
    _, body = create_event(host)
    event_id = int(body["event"]["id"])
    start_event(event_id, host)
    suggest(event_id, host, make_song())
    play_next(event_id, host)  # l'hôte appuie sur lecture : rien ne démarre tout seul (D3).
    pause_event(event_id, host)

    status, _ = resume_event(event_id, host)
    assert status == 200

    status, body = get_playback(event_id, host)
    assert status == 200
    assert body["playback"]["isPaused"] is False


def test_ending_the_event_reports_playback_as_paused(
    make_user, make_song, create_event, start_event, suggest, end_event, get_playback
):
    host = make_user()
    _, body = create_event(host)
    event_id = int(body["event"]["id"])
    start_event(event_id, host)
    suggest(event_id, host, make_song())

    status, _ = end_event(event_id, host)
    assert status == 200

    status, body = get_playback(event_id, host)
    assert status == 200
    assert body["playback"]["isPaused"] is True
