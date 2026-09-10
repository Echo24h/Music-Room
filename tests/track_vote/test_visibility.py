"""V.2.1 : un événement public se trouve par tout le monde ; un événement
privé seulement par son hôte ou un membre invité via InviteToEvent."""


def test_private_event_is_hidden_from_non_member(api, make_user, make_song, create_event):
    """Un event privé doit être invisible sur TOUS les points d'entrée qui
    en dépendent (lecture directe, file, radio, liste des membres, et même
    la tentative de suggérer un morceau) -- pas seulement sur l'un d'eux. La
    réponse est un 404 générique plutôt qu'un 403 : ça évite de révéler à un
    outsider que l'event existe même si son contenu reste caché."""
    host = make_user()
    outsider = make_user()
    _, body = create_event(host, visibility="private")
    event_id = int(body["event"]["id"])

    assert api.get(f"/v1/events/{event_id}", viewer_id=outsider)[0] == 404
    assert api.get(f"/v1/events/{event_id}/queue", viewer_id=outsider)[0] == 404
    assert api.get(f"/v1/events/{event_id}/playback", viewer_id=outsider)[0] == 404
    assert api.get(f"/v1/events/{event_id}/members", viewer_id=outsider)[0] == 404
    status, _ = api.post(
        f"/v1/events/{event_id}/queue",
        json={"deezer_song_id": make_song()["deezer_song_id"], "user_id": outsider},
    )
    assert status == 404

    # Host always sees their own event.
    assert api.get(f"/v1/events/{event_id}", viewer_id=host)[0] == 200


def test_invite_by_non_host_is_forbidden(api, make_user, create_event):
    """Seul l'hôte peut inviter quelqu'un à un event privé -- un autre
    utilisateur (même s'il existe, même si la cible existe) ne peut pas
    élargir la liste des invités à sa place."""
    host = make_user()
    someone_else = make_user()
    target = make_user()
    _, body = create_event(host, visibility="private")
    event_id = int(body["event"]["id"])

    status, _ = api.post(
        f"/v1/events/{event_id}/members",
        json={"inviter_user_id": someone_else, "invitee_user_id": target},
    )
    assert status == 403


def test_invite_makes_private_event_visible_and_listed(api, make_user, create_event):
    """Le chemin nominal de la visibilité privée : avant l'invitation, un
    utilisateur ne voit rien (comme dans test_private_event_is_hidden_...) ;
    après, il voit l'event ET apparaît dans la liste des membres aux côtés de
    l'hôte (qui y est depuis la création, avec le rôle "owner")."""
    host = make_user()
    friend = make_user()
    _, body = create_event(host, visibility="private")
    event_id = int(body["event"]["id"])

    assert api.get(f"/v1/events/{event_id}", viewer_id=friend)[0] == 404

    status, _ = api.post(
        f"/v1/events/{event_id}/members",
        json={"inviter_user_id": host, "invitee_user_id": friend},
    )
    assert status == 200

    assert api.get(f"/v1/events/{event_id}", viewer_id=friend)[0] == 200

    status, body = api.get(f"/v1/events/{event_id}/members", viewer_id=friend)
    assert status == 200
    assert {int(m["userId"]) for m in body["members"]} == {host, friend}


def test_invite_a_nonexistent_user_is_not_found(api, make_user, create_event):
    """InviteToEvent vérifie que l'invité existe réellement avant d'insérer
    la ligne d'appartenance -- inviter un user_id inventé ne doit pas créer
    une invitation "fantôme" silencieusement acceptée."""
    host = make_user()
    _, body = create_event(host, visibility="private")
    event_id = int(body["event"]["id"])
    nonexistent_user_id = 999_999_999  # aucun utilisateur ne porte cet id.

    status, _ = api.post(
        f"/v1/events/{event_id}/members",
        json={"inviter_user_id": host, "invitee_user_id": nonexistent_user_id},
    )
    assert status == 404
