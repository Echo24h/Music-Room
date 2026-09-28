"""GetFriends / GetFriend : la liste d'amis d'un utilisateur, et le détail
d'un ami scopé à la propre liste d'amis du viewer.

Les deux routes authentifient l'appelant, mais différemment : GetFriends
identifie sa cible par public_id dans le chemin (self-only, on ne peut lister
que ses propres amis) alors que GetFriend garde un `id` entier brut dans le
chemin (l'AUTRE utilisateur, jamais vérifié par OpenFGA -- "la ligne
friendship doit appartenir à l'appelant" reste une condition SQL, voir
policy.go) et n'a qu'un `viewer_public_id` en query pour l'appelant."""


def test_get_friends_lists_all_friends(api, make_user, make_friendship, public_id_of, auth_headers):
    alice = make_user()
    bob = make_user()
    carol = make_user()
    make_friendship(alice, bob)
    make_friendship(alice, carol)

    status, body = api.get(f"/v1/users/{public_id_of(alice)}/friends", headers=auth_headers(alice))
    assert status == 200
    assert {int(f["id"]) for f in body["friends"]} == {bob, carol}


def test_get_friends_is_empty_for_a_user_with_no_friends(api, make_user, public_id_of, auth_headers):
    user = make_user()
    status, body = api.get(f"/v1/users/{public_id_of(user)}/friends", headers=auth_headers(user))
    assert status == 200
    assert body["friends"] == []


def test_get_friend_returns_details_for_an_actual_friend(
    api, make_user, make_friendship, public_id_of, auth_headers
):
    alice = make_user()
    bob = make_user()
    make_friendship(alice, bob)

    status, body = api.get(
        f"/v1/friends/{bob}", headers=auth_headers(alice), viewer_public_id=public_id_of(alice)
    )
    assert status == 200
    assert int(body["friend"]["id"]) == bob


def test_get_friend_is_not_found_for_a_stranger(api, make_user, public_id_of, auth_headers):
    """GetFriend confond volontairement "n'existe pas" et "n'est pas mon
    ami" en un seul 404 (comme GetPlaylistForUser pour la visibilité d'une
    playlist) -- pas de 403 qui confirmerait que la cible existe."""
    alice = make_user()
    stranger = make_user()

    status, _ = api.get(
        f"/v1/friends/{stranger}", headers=auth_headers(alice), viewer_public_id=public_id_of(alice)
    )
    assert status == 404


def test_get_friend_with_unknown_id_is_not_found(api, make_user, public_id_of, auth_headers):
    alice = make_user()
    status, _ = api.get(
        "/v1/friends/999999999", headers=auth_headers(alice), viewer_public_id=public_id_of(alice)
    )
    assert status == 404
