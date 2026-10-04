"""SetEventPlayback(is_paused=False) est légal même quand events.status ==
'paused' (la garde autorise live OU paused, internal/event/playback.go) --
mais si elle programmait le minuteur d'auto-advance sans vérifier le statut
de la SESSION, ce minuteur aurait plus tard fait remonter l'événement en
'live' tout seul (playNext -> MarkEventLive), défaisant PauseEvent sans que
personne n'appelle ResumeEvent. Trouvé en auditant la cohérence de la
branche feat/event, corrigé en dérivant la décision de programmation du
minuteur de la même façon que playbackStateDTO.IsPaused (event.Status ==
Live), plutôt que de la seule colonne event_playback_states.is_paused."""

import time


def test_resuming_the_song_while_the_event_is_paused_does_not_revive_it(
    make_user, make_song, create_event, start_event, suggest, pause_event, set_playback, get_event
):
    host = make_user()
    _, body = create_event(host)
    event_id = int(body["event"]["id"])
    start_event(event_id, host)
    # Court exprès : le minuteur, s'il était programmé à tort, aurait le
    # temps de se déclencher pendant ce test. Un deuxième morceau reste en
    # file -- indispensable pour que le minuteur, s'il tire, ait quelque
    # chose vers quoi avancer (playNext) : sans lui, la file vide prend un
    # autre chemin qui ne touche jamais events.status, et ce test ne
    # prouverait rien.
    suggest(event_id, host, make_song(duration_seconds=1))
    suggest(event_id, host, make_song())
    status, _ = pause_event(event_id, host)
    assert status == 200

    # Légal (live OU paused) : on "reprend" le morceau alors que la SESSION,
    # elle, reste en pause.
    status, _ = set_playback(event_id, host, is_paused=False, position_ms=0)
    assert status == 200

    time.sleep(1.5)  # laisse au minuteur, s'il avait été programmé, le temps de tirer.

    status, body = get_event(event_id, host)
    assert status == 200
    assert body["event"]["status"] == "paused"  # pas remonté tout seul à "live".
