"""GetFriends / GetFriend : la liste d'amis d'un utilisateur, et le détail
d'un ami scopé à la propre liste d'amis du viewer."""


def test_get_friends_lists_all_friends(api, make_user, make_friendship):
    alice = make_user()
    bob = make_user()
    carol = make_user()
    make_friendship(alice, bob)
    make_friendship(alice, carol)

    status, body = api.get(f"/v1/users/{alice}/friends")
    assert status == 200
    assert {int(f["id"]) for f in body["friends"]} == {bob, carol}


def test_get_friends_is_empty_for_a_user_with_no_friends(api, make_user):
    user = make_user()
    status, body = api.get(f"/v1/users/{user}/friends")
    assert status == 200
    assert body["friends"] == []


def test_get_friend_returns_details_for_an_actual_friend(api, make_user, make_friendship):
    alice = make_user()
    bob = make_user()
    make_friendship(alice, bob)

    status, body = api.get(f"/v1/friends/{bob}", viewer_id=alice)
    assert status == 200
    assert int(body["friend"]["id"]) == bob


def test_get_friend_is_not_found_for_a_stranger(api, make_user):
    """GetFriend confond volontairement "n'existe pas" et "n'est pas mon
    ami" en un seul 404 (comme GetPlaylistForUser pour la visibilité d'une
    playlist) -- pas de 403 qui confirmerait que la cible existe."""
    alice = make_user()
    stranger = make_user()

    status, _ = api.get(f"/v1/friends/{stranger}", viewer_id=alice)
    assert status == 404


def test_get_friend_with_unknown_id_is_not_found(api, make_user):
    alice = make_user()
    status, _ = api.get("/v1/friends/999999999", viewer_id=alice)
    assert status == 404
