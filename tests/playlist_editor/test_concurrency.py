"""Exigence explicite du sujet : "You should especially care about the
management of competition problematics: for instance, if several people
move different tracks or the same one in a playlist." Comme pour
track_vote/test_concurrency.py, ce test envoie de vrais ajouts HTTP en
parallèle plutôt que de simuler la concurrence : c'est le seul moyen de
vérifier que le verrouillage de ligne (BumpPlaylistRevision, cf.
db/query/playlists.sql) fait effectivement son travail."""

from concurrent.futures import ThreadPoolExecutor


def test_concurrent_additions_from_different_members_all_land(
    api, make_user, make_song, create_playlist
):
    """8 membres différents ajoutent chacun un morceau à la MÊME playlist en
    même temps. BumpPlaylistRevision prend un verrou exclusif sur la ligne
    playlists avant chaque ajout, ce qui sérialise les écritures : les 8
    ajouts doivent tous réussir, revision doit finir exactement à 8 (pas de
    saut ni de collision sur le même numéro), et les 8 morceaux doivent tous
    être présents -- aucun perdu par une écriture concurrente."""
    owner = make_user()
    editors = [make_user() for _ in range(8)]
    _, body = create_playlist(owner)
    playlist_id = int(body["playlist"]["id"])
    for editor in editors:
        api.post(
            f"/v1/playlists/{playlist_id}/members",
            json={"inviter_user_id": owner, "invitee_user_id": editor},
        )
    songs = [make_song() for _ in editors]

    def add(pair):
        editor, song = pair
        return api.post(
            f"/v1/playlists/{playlist_id}/songs",
            json={"deezer_song_id": song["deezer_song_id"], "user_id": editor},
        )

    # Un thread par éditeur, tous lancés en même temps.
    with ThreadPoolExecutor(max_workers=len(editors)) as pool:
        results = list(pool.map(add, zip(editors, songs)))

    assert all(status == 200 for status, _ in results)

    status, body = api.get(f"/v1/playlists/{playlist_id}", viewer_id=owner)
    assert status == 200
    assert body["playlist"]["songCount"] == len(editors)
    assert int(body["playlist"]["revision"]) == len(editors)
    assert len(body["songs"]) == len(editors)
