"""ListPlaylistOpsSince (docs/todo.md §2) : rejoue le journal playlist_ops
pour qu'un client reconnecté rattrape les mutations manquées plutôt que de
tout recharger. Même garde que GetPlaylist (playlist#can_view)."""

import json


def test_lists_ops_after_the_given_revision(make_user, make_song, create_playlist, add_song, list_ops):
    owner = make_user()
    _, body = create_playlist(owner)
    playlist_id = int(body["playlist"]["id"])

    status, body = list_ops(playlist_id, owner)
    assert status == 200
    assert body["ops"] == []

    status, body = add_song(playlist_id, make_song(), owner)
    assert status == 200
    playlist_song_id = int(body["songs"][0]["id"])

    status, body = list_ops(playlist_id, owner, since_revision=0)
    assert status == 200
    assert len(body["ops"]) == 1
    op = body["ops"][0]
    assert int(op["revision"]) == 1
    assert op["opType"] == "add_song"
    assert json.loads(op["payload"])["playlist_song_id"] == playlist_song_id

    # since_revision exclut la revision donnée : rien de plus récent qu'elle-même.
    status, body = list_ops(playlist_id, owner, since_revision=1)
    assert status == 200
    assert body["ops"] == []


def test_private_playlist_ops_are_hidden_from_non_member(
    make_user, make_song, create_playlist, add_song, list_ops
):
    owner = make_user()
    outsider = make_user()
    _, body = create_playlist(owner, visibility="private")
    playlist_id = int(body["playlist"]["id"])
    add_song(playlist_id, make_song(), owner)

    status, _ = list_ops(playlist_id, outsider)
    assert status == 404
