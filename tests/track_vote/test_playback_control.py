"""Piloter la radio (pause/skip) est réservé à l'hôte, ou à un appareil
délégué -- voir tests/control_delegation/test_playback_delegation.py pour le
scénario complet de délégation."""


def test_requires_host_or_delegation(api, make_user, make_song, create_event, suggest):
    """Sans device_id délégué (V.2.2), seul l'hôte peut agir sur la lecture :
    ni SetEventPlayback (pause/reprise/seek) ni PlayNextInEventQueue (skip)
    ne doivent accepter un utilisateur quelconque. Ce test ne couvre que le
    cas "pas de délégation du tout" -- le cas où quelqu'un a reçu une
    délégation valide est dans control_delegation/test_playback_delegation.py."""
    host = make_user()
    stranger = make_user()
    _, body = create_event(host)
    event_id = int(body["event"]["id"])
    suggest(event_id, host, make_song())

    # Un inconnu ne peut pas mettre en pause...
    status, _ = api.patch(
        f"/v1/events/{event_id}/playback", json={"user_id": stranger, "is_paused": True}
    )
    assert status == 403

    # ...alors que l'hôte le peut.
    status, body = api.patch(
        f"/v1/events/{event_id}/playback", json={"user_id": host, "is_paused": True}
    )
    assert status == 200
    assert body["playback"]["isPaused"] is True

    # Même chose pour "passer au morceau suivant".
    status, _ = api.post(f"/v1/events/{event_id}/playback/next", json={"user_id": stranger})
    assert status == 403
