"""CreateEvent : valeurs par défaut et validation des paramètres."""


def test_defaults_to_public_everyone(api, make_user, create_event):
    """Le sujet est explicite : "By default, your event is public" et "By
    default, everyone can vote" -- si on ne précise ni visibility ni
    vote_license à la création, l'API doit appliquer ces deux défauts
    elle-même plutôt que de renvoyer une erreur "champ requis"."""
    host = make_user()
    status, body = create_event(host)
    assert status == 200
    event = body["event"]
    assert event["visibility"] == "public"
    assert event["voteLicense"] == "everyone"
    assert int(event["hostId"]) == host
    assert int(event["revision"]) == 0


def test_rejects_invalid_visibility(api, make_user, create_event):
    """Une valeur de visibility qui n'est ni "public" ni "private" doit être
    rejetée à la création (400), pas silencieusement acceptée ou retombée sur
    un défaut."""
    host = make_user()
    status, _ = create_event(host, visibility="bogus")
    assert status == 400


def test_location_time_requires_venue_fields(api, make_user, create_event):
    """La licence "location_time" a besoin d'un lieu et d'un créneau pour
    avoir un sens (sans ça, "vote autorisé si vous êtes au bon endroit à la
    bonne heure" ne veut rien dire) : la choisir sans fournir
    venue_latitude/venue_longitude/venue_radius_meters/vote_window_* doit
    échouer à la création plutôt que de créer un event à moitié configuré
    que la contrainte SQL rejettera plus tard de façon plus obscure."""
    host = make_user()
    status, _ = create_event(host, vote_license="location_time")
    assert status == 400


def test_seeds_the_queue_from_a_source_playlist_and_starts_playing(
    api, make_user, make_song, create_event
):
    """CreateEvent(source_playlist_id=...) copie les morceaux d'une playlist
    existante dans la file de vote, ce qui la rend non-vide dès la création
    -- et donc démarre la radio toute seule (autoStartIfIdle), sans qu'un
    client ait besoin d'appeler PlayNextInEventQueue juste après."""
    host = make_user()
    # Une playlist normale, créée via PlaylistService (V.2.3), avec deux
    # morceaux -- c'est elle que CreateEvent va copier dans la file de vote.
    _, playlist_body = api.post(
        "/v1/playlists", json={"owner_id": host, "name": "Source Mix"}
    )
    playlist_id = int(playlist_body["playlist"]["id"])
    song_a = make_song()
    song_b = make_song()
    api.post(
        f"/v1/playlists/{playlist_id}/songs",
        json={"deezer_song_id": song_a["deezer_song_id"], "user_id": host},
    )
    api.post(
        f"/v1/playlists/{playlist_id}/songs",
        json={"deezer_song_id": song_b["deezer_song_id"], "user_id": host},
    )

    status, body = create_event(host, source_playlist_id=playlist_id)
    assert status == 200
    assert int(body["event"]["sourcePlaylistId"]) == playlist_id
    # Le premier morceau copié est déjà en train de jouer (radio démarrée
    # toute seule), le second attend son tour dans la file.
    assert body["playback"] is not None
    assert len(body["queue"]) == 1
