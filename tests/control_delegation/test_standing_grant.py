"""Une délégation "permanente" (event_id omis, "you can drive my speaker")
doit fonctionner sur n'importe quel événement de l'hôte, contrairement à une
délégation limitée à un event précis (voir test_playback_delegation.py). Et
révoquer une délégation doit vraiment couper l'accès, pas seulement
disparaître de la liste (voir test_revoking.py pour la vérification côté
liste)."""


def test_standing_grant_controls_any_event(
    make_user, make_friendship, make_song, register_device, grant_control, create_event, suggest,
    play_next, set_event_playback, eventually,
):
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
    status, _ = grant_control(device_id, host, friend)
    assert status == 200

    for i, name in enumerate(("First event", "Second event")):
        _, event_body = create_event(host, name=name)
        event_id = int(event_body["event"]["id"])
        suggest(event_id, host, make_song())
        play_next(event_id, host)  # l'hôte appuie sur lecture : rien ne démarre tout seul (D3).

        # L'ami contrôle la lecture de CE event alors que la délégation ne
        # cite aucun event précis. La tuple play_pause_grant du don passe
        # par l'outbox (asynchrone) : le premier essai peut courir contre le
        # worker, pas les suivants (voir tests/conftest.py:eventually).
        call = lambda: set_event_playback(event_id, friend, device_id=device_id, is_paused=True)
        status, body = eventually(call, lambda status, _: status == 200) if i == 0 else call()
        assert status == 200
        assert body["playback"]["isPaused"] is True


def test_revoking_a_standing_grant_removes_playback_control(
    make_user, make_friendship, make_song, register_device, grant_control, create_event, suggest,
    play_next, set_event_playback, revoke_control, eventually,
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

    _, license_body = grant_control(device_id, host, friend)
    license_id = int(license_body["license"]["id"])

    _, event_body = create_event(host, name="Revocable")
    event_id = int(event_body["event"]["id"])
    suggest(event_id, host, make_song())
    play_next(event_id, host)  # l'hôte appuie sur lecture : rien ne démarre tout seul (D3).

    # Avant révocation : l'ami contrôle la lecture normalement (la tuple du
    # don passe par l'outbox, asynchrone -- voir tests/conftest.py:eventually).
    status, _ = eventually(
        lambda: set_event_playback(event_id, friend, device_id=device_id, is_paused=True),
        lambda status, _: status == 200,
    )
    assert status == 200

    status, _ = revoke_control(device_id, license_id, host)
    assert status == 200

    # Après révocation, la même action est refusée -- la suppression de la
    # tuple passe elle aussi par l'outbox (asynchrone), donc le premier essai
    # peut encore voir l'ancien don le temps que le worker la supprime.
    status, _ = eventually(
        lambda: set_event_playback(event_id, friend, device_id=device_id, is_paused=False),
        lambda status, _: status == 403,
    )
    assert status == 403
