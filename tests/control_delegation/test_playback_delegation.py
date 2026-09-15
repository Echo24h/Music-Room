"""Le point d'intégration avec EventService : un appareil délégué peut piloter
la radio d'un événement, mais seulement dans la portée du don (permanent, ou
limité à un event précis). Pour le cas symétrique (délégation permanente,
valable sur tout event), voir test_standing_grant.py."""


def test_delegated_device_can_control_playback_but_only_for_its_scope(
    api, make_user, make_friendship, make_song, register_device
):
    """Une délégation créée avec event_id=X (pas une délégation permanente)
    ne doit donner le contrôle QUE sur l'event X : ce test crée deux
    événements, vérifie qu'aucun n'est contrôlable par l'ami avant la
    délégation, accorde une délégation limitée au premier, puis vérifie que
    ça marche sur le premier mais échoue toujours sur le second -- la portée
    du don doit être respectée dans les deux sens, pas seulement "accordée
    quelque part = accordée partout"."""
    host = make_user()
    friend = make_user()
    make_friendship(host, friend)
    _, body = register_device(host)
    device_id = int(body["device"]["id"])

    _, event_body = api.post("/v1/events", json={"host_id": host, "name": "Delegated"})
    event_id = int(event_body["event"]["id"])
    _, other_event_body = api.post("/v1/events", json={"host_id": host, "name": "Other event"})
    other_event_id = int(other_event_body["event"]["id"])
    api.post(
        f"/v1/events/{event_id}/queue",
        json={"deezer_song_id": make_song()["deezer_song_id"], "user_id": host},
    )
    api.post(
        f"/v1/events/{other_event_id}/queue",
        json={"deezer_song_id": make_song()["deezer_song_id"], "user_id": host},
    )

    # No delegation yet: the friend cannot touch either event's playback.
    status, _ = api.patch(
        f"/v1/events/{event_id}/playback",
        json={"user_id": friend, "is_paused": True, "device_id": device_id},
    )
    assert status == 403

    # Grant scoped to `event_id` only (not a standing grant).
    api.post(
        f"/v1/devices/{device_id}/control-licenses",
        json={"granter_user_id": host, "grantee_user_id": friend, "event_id": event_id},
    )

    # Fonctionne sur l'event ciblé par la délégation...
    status, body = api.patch(
        f"/v1/events/{event_id}/playback",
        json={"user_id": friend, "is_paused": True, "device_id": device_id},
    )
    assert status == 200
    assert body["playback"]["isPaused"] is True

    # The grant does not carry over to a different event.
    status, _ = api.patch(
        f"/v1/events/{other_event_id}/playback",
        json={"user_id": friend, "is_paused": True, "device_id": device_id},
    )
    assert status == 403
