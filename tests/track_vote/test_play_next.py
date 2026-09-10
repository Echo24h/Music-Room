"""PlayNextInEventQueue : avancer manuellement la file (l'hôte "skip"), et ce
qui se passe quand il n'y a plus rien à jouer. Complète test_radio.py, qui
teste le même mécanisme d'arrêt/redémarrage mais déclenché par le vrai
minuteur (donc lent, ~3s) -- ici tout est déclenché à la main, donc rapide et
déterministe."""


def test_host_can_skip_to_the_next_song(api, make_user, make_song, create_event, suggest):
    """L'hôte peut passer au morceau suivant avant même que le morceau en
    cours soit terminé (un vrai "skip", pas juste l'avance automatique en
    fin de morceau) : le morceau sauté est marqué joué et disparaît de la
    file, celui d'après devient "current"."""
    host = make_user()
    _, body = create_event(host)
    event_id = int(body["event"]["id"])
    first_song = make_song()
    second_song = make_song()
    suggest(event_id, host, first_song)  # devient "current" tout de suite (radio silencieuse).
    suggest(event_id, host, second_song)  # reste en file, prêt à prendre le relais.

    status, body = api.post(f"/v1/events/{event_id}/playback/next", json={"user_id": host})
    assert status == 200
    assert int(body["playback"]["currentSong"]["id"]) == second_song["id"]
    # The song that was skipped is gone from the queue (it's "played" now),
    # and nothing else was queued behind it.
    assert body["queue"] == []


def test_skip_with_nothing_queued_fails_and_leaves_playback_untouched(
    api, make_user, create_event
):
    """Demander explicitement "morceau suivant" alors qu'il n'y a jamais eu
    de morceau du tout (rien ne joue, rien n'est en file) doit échouer
    proprement (400, la file est vide) sans modifier l'état de lecture --
    pas de morceau "current" à effacer puisqu'il n'y en avait pas."""
    host = make_user()
    _, body = create_event(host)
    event_id = int(body["event"]["id"])

    status, _ = api.post(f"/v1/events/{event_id}/playback/next", json={"user_id": host})
    assert status == 400  # FailedPrecondition: "the queue is empty"

    status, body = api.get(f"/v1/events/{event_id}/playback", viewer_id=host)
    assert status == 200
    assert int(body["playback"]["currentQueueEntryId"]) == 0


def test_radio_restarts_when_a_song_is_suggested_after_the_queue_ran_dry(
    api, make_user, make_song, create_event, suggest
):
    """Version rapide (sans attendre de vrai temps, contrairement à
    test_radio.py) du même scénario "la radio s'arrête proprement puis
    redémarre toute seule" : on force l'arrêt en demandant explicitement
    "morceau suivant" alors que la file est vide (au lieu d'attendre la fin
    réelle du morceau), puis on vérifie qu'une nouvelle suggestion relance
    la lecture sans appel explicite à PlayNextInEventQueue."""
    host = make_user()
    _, body = create_event(host)
    event_id = int(body["event"]["id"])
    suggest(event_id, host, make_song())  # becomes "current", queue now empty

    # Explicit skip with nothing queued behind it: the radio stops cleanly
    # (current_song cleared) instead of leaving a finished song looking
    # "current" forever.
    status, _ = api.post(f"/v1/events/{event_id}/playback/next", json={"user_id": host})
    assert status == 400

    status, body = api.get(f"/v1/events/{event_id}/playback", viewer_id=host)
    assert body["playback"]["currentSong"] is None
    assert body["playback"]["isPaused"] is True

    # A new suggestion to a silent event should start playing on its own
    # (autoStartIfIdle), with no explicit PlayNextInEventQueue call needed.
    status, body = suggest(event_id, host, make_song())
    assert status == 200
    assert body["playback"] is not None
