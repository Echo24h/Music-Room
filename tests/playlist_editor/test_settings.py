"""SetPlaylistVisibility : changer public/privé après création."""


def test_owner_can_change_visibility_after_creation(api, make_user, create_playlist):
    """La visibilité n'est pas figée à la création : ce test vérifie que le
    changement a un effet réel sur les lectures suivantes (un outsider qui
    voyait la playlist publique doit en être exclu une fois qu'elle passe en
    privé), pas juste que l'appel renvoie 200.

    Note : contrairement à SetEventVoteLicense (EventService), cet endpoint
    n'a aujourd'hui AUCUNE vérification que l'appelant est bien le
    propriétaire -- c'est un écart connu (docs/api.md), donc ce test ne
    couvre volontairement que le chemin nominal (le propriétaire change sa
    propre playlist), sans prétendre qu'un tiers serait refusé."""
    owner = make_user()
    outsider = make_user()
    _, body = create_playlist(owner)
    playlist_id = int(body["playlist"]["id"])
    assert api.get(f"/v1/playlists/{playlist_id}", viewer_id=outsider)[0] == 200

    status, body = api.patch(
        f"/v1/playlists/{playlist_id}/visibility", json={"visibility": "private"}
    )
    assert status == 200
    assert body["playlist"]["visibility"] == "private"

    # The change actually takes effect for future reads.
    assert api.get(f"/v1/playlists/{playlist_id}", viewer_id=outsider)[0] == 404
    assert api.get(f"/v1/playlists/{playlist_id}", viewer_id=owner)[0] == 200
