"""V.2.3 : par défaut tout le monde peut éditer ; avec "invited_only" seuls
les membres invités le peuvent."""


def test_invited_only_restricts_editing(
    make_user, make_song, create_playlist, invite_to_playlist, add_song, eventually
):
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
    status, _ = invite_to_playlist(playlist_id, owner, member)
    assert status == 200
    song = make_song()

    # Non-membre : refusé.
    status, _ = add_song(playlist_id, song, outsider)
    assert status == 403

    # Membre invité : accepté (la tuple viewer/editor écrite par l'invitation
    # passe par l'outbox, voir tests/conftest.py:eventually).
    status, body = eventually(
        lambda: add_song(playlist_id, song, member), lambda status, _: status == 200
    )
    assert status == 200
    assert body["playlist"]["songCount"] == 1
