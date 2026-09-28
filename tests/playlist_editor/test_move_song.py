"""MoveSongInPlaylist (docs/todo.md §2) : déplace un morceau vers un index
0-based parmi les morceaux de la playlist. base_revision doit correspondre à
la revision actuelle, sinon la requête est refusée (ABORTED) plutôt
qu'appliquée sur un ordre que le client n'a plus sous les yeux."""


def test_moves_a_song_to_a_new_position(make_user, make_song, create_playlist, add_song, move_song):
    owner = make_user()
    _, body = create_playlist(owner)
    playlist_id = int(body["playlist"]["id"])

    ids = []
    for _ in range(3):
        status, body = add_song(playlist_id, make_song(), owner)
        ids.append(int(body["songs"][0]["id"]))
    a, b, c = ids
    assert int(body["playlist"]["revision"]) == 3

    # A, B, C -> B, C, A (A vers la fin, index 2).
    status, body = move_song(playlist_id, a, to_position=2, base_revision=3, user_id=owner)
    assert status == 200
    assert [int(s["id"]) for s in body["songs"]] == [b, c, a]
    assert int(body["playlist"]["revision"]) == 4
    # Les positions renvoyées restent des entiers propres et consécutifs
    # (voir le commentaire de UpdatePlaylistSongPosition : renumérotation,
    # pas de valeur fractionnaire au milieu de deux voisines).
    assert [s["position"] for s in body["songs"]] == [1, 2, 3]

    # C, B, A -> A vers le début (index 0).
    status, body = move_song(playlist_id, a, to_position=0, base_revision=4, user_id=owner)
    assert status == 200
    assert [int(s["id"]) for s in body["songs"]] == [a, b, c]


def test_stale_base_revision_is_rejected(
    make_user, make_song, create_playlist, add_song, move_song, get_playlist
):
    owner = make_user()
    _, body = create_playlist(owner)
    playlist_id = int(body["playlist"]["id"])
    _, body = add_song(playlist_id, make_song(), owner)
    a = int(body["songs"][0]["id"])
    _, body = add_song(playlist_id, make_song(), owner)
    b = int(body["songs"][0]["id"])
    assert int(body["playlist"]["revision"]) == 2

    status, _ = move_song(playlist_id, a, to_position=1, base_revision=1, user_id=owner)
    assert status == 409  # ABORTED

    # L'ordre et la revision n'ont pas bougé : la requête n'a pas été appliquée.
    status, body = get_playlist(playlist_id, owner)
    assert status == 200
    assert int(body["playlist"]["revision"]) == 2
    assert [int(s["id"]) for s in body["songs"]] == [a, b]


def test_unknown_playlist_song_id_is_not_found(make_user, create_playlist, move_song):
    owner = make_user()
    _, body = create_playlist(owner)
    playlist_id = int(body["playlist"]["id"])

    status, _ = move_song(playlist_id, 999_999_999, to_position=0, base_revision=0, user_id=owner)
    assert status == 404


def test_non_member_cannot_move_a_song(make_user, make_song, create_playlist, add_song, move_song):
    """add_song / remove_song / move_song sont une seule permission
    (authz/model.fga) : ce qui refuse déjà AddSongToPlaylist à un outsider
    refuse aussi le déplacement."""
    owner = make_user()
    outsider = make_user()
    _, body = create_playlist(owner, edit_license="invited_only")
    playlist_id = int(body["playlist"]["id"])
    _, body = add_song(playlist_id, make_song(), owner)
    a = int(body["songs"][0]["id"])

    status, _ = move_song(playlist_id, a, to_position=0, base_revision=1, user_id=outsider)
    assert status == 403
