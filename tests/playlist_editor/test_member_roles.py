"""SetPlaylistMemberRole (docs/todo.md §2) : le propriétaire ou un admin peut
changer le rôle d'un membre existant -- jamais vers/depuis "owner", réservé
au transfert de propriété (pas encore de RPC)."""


def test_owner_promotes_a_member_to_admin(
    make_user, create_playlist, invite_to_playlist, set_member_role, eventually
):
    owner = make_user()
    member = make_user()
    _, body = create_playlist(owner)
    playlist_id = int(body["playlist"]["id"])
    status, _ = invite_to_playlist(playlist_id, owner, member)
    assert status == 200

    # La tuple `editor` de l'invitation passe par l'outbox (asynchrone) ;
    # SetPlaylistMemberRole exige que le membre existe déjà en base --
    # attendre que la ligne playlist_members soit là plutôt que la tuple
    # elle-même serait suffisant, mais eventually() sur l'appel réel reste
    # le moyen le plus simple de ne pas courir contre l'outbox ici aussi.
    status, body = eventually(
        lambda: set_member_role(playlist_id, member, "admin", owner),
        lambda status, _: status == 200,
    )
    assert status == 200
    assert body["member"]["role"] == "admin"
    assert int(body["member"]["userId"]) == member


def test_non_owner_non_admin_cannot_change_roles(
    make_user, create_playlist, invite_to_playlist, set_member_role, eventually
):
    owner = make_user()
    member = make_user()
    stranger = make_user()
    _, body = create_playlist(owner)
    playlist_id = int(body["playlist"]["id"])
    invite_to_playlist(playlist_id, owner, member)

    status, _ = eventually(
        lambda: set_member_role(playlist_id, member, "admin", stranger),
        lambda status, _: status in (200, 403),
    )
    assert status == 403


def test_cannot_set_role_to_owner(make_user, create_playlist, invite_to_playlist, set_member_role, eventually):
    """Réassigner la propriété est can_transfer_ownership, une opération
    séparée réservée au propriétaire -- pas quelque chose qu'un
    can_manage_members (owner ou admin) peut distribuer via cette route."""
    owner = make_user()
    member = make_user()
    _, body = create_playlist(owner)
    playlist_id = int(body["playlist"]["id"])
    invite_to_playlist(playlist_id, owner, member)

    status, _ = eventually(
        lambda: set_member_role(playlist_id, member, "owner", owner),
        lambda status, _: status != 404,  # attend que le membre existe avant de juger l'erreur
    )
    assert status == 400


def test_cannot_change_the_owners_role(make_user, create_playlist, set_member_role):
    """La requête SQL exclut délibérément la ligne owner (voir
    db/query/playlists.sql) : même le propriétaire ne peut pas se
    "rétrograder" par cette route."""
    owner = make_user()
    _, body = create_playlist(owner)
    playlist_id = int(body["playlist"]["id"])

    status, _ = set_member_role(playlist_id, owner, "viewer", owner)
    assert status == 404
