"""Un id qui n'existe pas (par opposition à un id existant mais interdit,
couvert par test_visibility.py) reste un 404 simple."""

NONEXISTENT_ID = 999_999_999


def test_get_playlist_with_unknown_id_is_not_found(api, make_user):
    """Lecture simple sur un playlist_id qui n'a jamais existé : doit
    répondre 404 proprement plutôt que de planter (ex. sur un scan
    NULL/erreur SQL non gérée)."""
    viewer = make_user()
    status, _ = api.get(f"/v1/playlists/{NONEXISTENT_ID}", viewer_id=viewer)
    assert status == 404


def test_remove_song_from_unknown_playlist_is_not_found(api, make_user):
    """Même chose côté mutation : essayer de retirer un morceau d'une
    playlist qui n'existe pas doit échouer avec 404 (la vérification
    d'appartenance à la playlist échoue avant même d'atteindre la
    suppression elle-même), pas avec une erreur 500 générique."""
    owner = make_user()
    status, _ = api.delete(
        f"/v1/playlists/{NONEXISTENT_ID}/songs/1?user_id={owner}"
    )
    assert status == 404
