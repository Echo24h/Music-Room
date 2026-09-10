"""Une délégation "permanente" (event_id omis/0, "you can drive my speaker")
doit fonctionner sur n'importe quel événement de l'hôte, contrairement à une
délégation limitée à un event précis (voir test_playback_delegation.py). Et
révoquer une délégation doit vraiment couper l'accès, pas seulement
disparaître de la liste (voir test_revoking.py pour la vérification côté
liste)."""


def test_standing_grant_controls_any_event(api, make_user, make_friendship, make_song, register_device):
    """GrantDeviceControl sans event_id ("standing grant") doit donner à
    l'ami le contrôle de la lecture pour TOUS les événements de l'hôte,
    présents et futurs -- pas seulement celui qui existait au moment du
    don. On le vérifie sur deux events créés APRÈS la délégation, pour
    prouver que ce n'est pas une portée figée sur un event particulier."""
    host = make_user()
    friend = make_user()
    make_friendship(host, friend)
    _, body = register_device(host)
    device_id = int(body["device"]["id"])

    # Standing grant: no event_id at all.
    status, _ = api.post(
        f"/v1/devices/{device_id}/control-licenses",
        json={"granter_user_id": host, "grantee_user_id": friend},
    )
    assert status == 200

    for name in ("First event", "Second event"):
        _, event_body = api.post("/v1/events", json={"host_id": host, "name": name})
        event_id = int(event_body["event"]["id"])
        api.post(
            f"/v1/events/{event_id}/queue",
            json={"deezer_song_id": make_song()["deezer_song_id"], "user_id": host},
        )

        # L'ami contrôle la lecture de CE event alors que la délégation ne
        # cite aucun event précis.
        status, body = api.patch(
            f"/v1/events/{event_id}/playback",
            json={"user_id": friend, "is_paused": True, "device_id": device_id},
        )
        assert status == 200
        assert body["playback"]["isPaused"] is True


def test_revoking_a_standing_grant_removes_playback_control(
    api, make_user, make_friendship, make_song, register_device
):
    """Complément fonctionnel de test_revoking.py::test_grant_then_revoke_round_trip
    (qui ne vérifie que la liste des délégations) : ici on prouve que la
    révocation a un EFFET réel -- l'ami contrôle la lecture avant, puis se
    fait refuser (403) exactement la même action juste après la révocation,
    sur le même event, avec le même device_id."""
    host = make_user()
    friend = make_user()
    make_friendship(host, friend)
    _, body = register_device(host)
    device_id = int(body["device"]["id"])

    _, license_body = api.post(
        f"/v1/devices/{device_id}/control-licenses",
        json={"granter_user_id": host, "grantee_user_id": friend},
    )
    license_id = int(license_body["license"]["id"])

    _, event_body = api.post("/v1/events", json={"host_id": host, "name": "Revocable"})
    event_id = int(event_body["event"]["id"])
    api.post(
        f"/v1/events/{event_id}/queue",
        json={"deezer_song_id": make_song()["deezer_song_id"], "user_id": host},
    )

    # Avant révocation : l'ami contrôle la lecture normalement.
    status, _ = api.patch(
        f"/v1/events/{event_id}/playback",
        json={"user_id": friend, "is_paused": True, "device_id": device_id},
    )
    assert status == 200

    status, _ = api.delete(
        f"/v1/devices/{device_id}/control-licenses/{license_id}?revoker_user_id={host}"
    )
    assert status == 200

    # Après révocation, la même action est refusée.
    status, _ = api.patch(
        f"/v1/events/{event_id}/playback",
        json={"user_id": friend, "is_paused": False, "device_id": device_id},
    )
    assert status == 403
