"""V.2.3 : par défaut tout le monde peut éditer ; avec "invited_only" seuls
les membres invités le peuvent."""


def test_invited_only_restricts_editing(api, make_user, make_song, create_playlist):
    """Avec edit_license="invited_only", ajouter un morceau doit être réservé
    aux membres (propriétaire inclus) : un utilisateur quelconque, même s'il
    peut voir la playlist (ici publique par défaut côté visibilité -- seule
    l'édition est restreinte), ne peut pas y ajouter de morceau tant qu'il
    n'a pas été invité."""
    owner = make_user()
    member = make_user()
    outsider = make_user()
    _, body = create_playlist(owner, edit_license="invited_only")
    playlist_id = int(body["playlist"]["id"])
    api.post(
        f"/v1/playlists/{playlist_id}/members",
        json={"inviter_user_id": owner, "invitee_user_id": member},
    )
    song = make_song()

    # Non-membre : refusé.
    status, _ = api.post(
        f"/v1/playlists/{playlist_id}/songs",
        json={"deezer_song_id": song["deezer_song_id"], "user_id": outsider},
    )
    assert status == 403

    # Membre invité : accepté.
    status, body = api.post(
        f"/v1/playlists/{playlist_id}/songs",
        json={"deezer_song_id": song["deezer_song_id"], "user_id": member},
    )
    assert status == 200
    assert body["playlist"]["songCount"] == 1
