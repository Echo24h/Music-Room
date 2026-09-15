"""V.2.3 : une playlist publique se trouve par tout le monde ; une privée
seulement par son propriétaire ou un membre invité via InviteToPlaylist."""


def test_private_playlist_is_hidden_from_non_member(api, make_user, create_playlist):
    """Une playlist privée doit être invisible pour quiconque n'y a pas été
    invité -- 404, pas 403, pour ne pas révéler son existence à un
    outsider -- alors que le propriétaire y accède toujours normalement."""
    owner = make_user()
    outsider = make_user()
    _, body = create_playlist(owner, visibility="private")
    playlist_id = int(body["playlist"]["id"])

    status, _ = api.get(f"/v1/playlists/{playlist_id}", viewer_id=outsider)
    assert status == 404

    status, _ = api.get(f"/v1/playlists/{playlist_id}", viewer_id=owner)
    assert status == 200


def test_invite_by_non_owner_is_forbidden(api, make_user, create_playlist):
    """Seul le propriétaire peut inviter quelqu'un à une playlist privée --
    un tiers ne peut pas élargir la liste des membres à sa place, même s'il
    connaît le playlist_id."""
    owner = make_user()
    someone_else = make_user()
    target = make_user()
    _, body = create_playlist(owner, visibility="private")
    playlist_id = int(body["playlist"]["id"])

    status, _ = api.post(
        f"/v1/playlists/{playlist_id}/members",
        json={"inviter_user_id": someone_else, "invitee_user_id": target},
    )
    assert status == 403


def test_invite_makes_private_playlist_visible_to_invitee(api, make_user, create_playlist):
    """Chemin nominal : avant l'invitation, l'ami ne voit rien (comme dans
    test_private_playlist_is_hidden_from_non_member) ; après, il y accède
    normalement -- InviteToPlaylist doit réellement débloquer l'accès, pas
    juste renvoyer un succès sans effet."""
    owner = make_user()
    friend = make_user()
    _, body = create_playlist(owner, visibility="private")
    playlist_id = int(body["playlist"]["id"])

    status, _ = api.get(f"/v1/playlists/{playlist_id}", viewer_id=friend)
    assert status == 404

    status, _ = api.post(
        f"/v1/playlists/{playlist_id}/members",
        json={"inviter_user_id": owner, "invitee_user_id": friend},
    )
    assert status == 200

    status, _ = api.get(f"/v1/playlists/{playlist_id}", viewer_id=friend)
    assert status == 200
