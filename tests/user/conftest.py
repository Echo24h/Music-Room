"""Helpers propres à UserService (V.1 profil, préférences musicales, réseau
social), exposés en fixtures pour que chaque fichier de ce dossier les
utilise sans rien importer (voir tests/conftest.py pour les fixtures
partagées entre les quatre services : api, make_user, make_song,
make_friendship, tiny_png_base64, fetch_media)."""

import pytest


@pytest.fixture
def upload_avatar(api, tiny_png_base64, make_user):
    _caller = None

    def _upload(user_id, image_base64=None, content_type="image/png"):
        nonlocal _caller
        u = api._resolve_user(user_id)
        if u and hasattr(u, "token") and u.token:
            client = api.as_user(u)
        else:
            if _caller is None:
                _caller = make_user()
            client = api.as_user(_caller)
        return client.post(
            f"/v1/users/{user_id}/avatar",
            json={"image_data": image_base64 or tiny_png_base64, "content_type": content_type},
        )

    return _upload


@pytest.fixture
def delete_avatar(api, make_user):
    _caller = None

    def _delete(user_id):
        nonlocal _caller
        u = api._resolve_user(user_id)
        if u and hasattr(u, "token") and u.token:
            client = api.as_user(u)
        else:
            if _caller is None:
                _caller = make_user()
            client = api.as_user(_caller)
        return client.delete(f"/v1/users/{user_id}/avatar")

    return _delete


@pytest.fixture
def get_user(api, make_user):
    """GET /v1/users/{id}?viewer_id=. viewer_id=None omet le paramètre
    (viewer anonyme, équivalent à viewer_id=0 côté serveur)."""
    _anon_user = None

    def _get(user_id, viewer_id=None):
        nonlocal _anon_user
        if viewer_id is None:
            if _anon_user is None:
                _anon_user = make_user()
            client = api.as_user(_anon_user)
            return client.get(f"/v1/users/{user_id}")
        else:
            client = api.as_user(viewer_id)
            return client.get(f"/v1/users/{user_id}", viewer_id=int(viewer_id))

    return _get


@pytest.fixture
def update_profile(api, make_user):
    """PATCH /v1/users/{user_id}/profile. Seuls les champs passés en kwargs
    atterrissent dans le corps JSON -- ne rien passer d'autre qu'un champ
    revient donc à laisser les autres "inchangés" (voir test_visibility.py
    sur ce que ça implique pour une chaîne vide)."""
    _caller = None

    def _update(user_id, **fields):
        nonlocal _caller
        u = api._resolve_user(user_id)
        if u and hasattr(u, "token") and u.token:
            client = api.as_user(u)
        else:
            if _caller is None:
                _caller = make_user()
            client = api.as_user(_caller)
        return client.patch(f"/v1/users/{user_id}/profile", json=fields)

    return _update


@pytest.fixture
def set_music_preferences(api, make_user):
    """PUT /v1/users/{user_id}/music-preferences. `preferences` est une
    liste de (deezer_genre_id, genre_name, weight) ; remplace tout
    l'ensemble existant, ce n'est pas un ajout."""
    _caller = None

    def _set(user_id, preferences):
        nonlocal _caller
        u = api._resolve_user(user_id)
        if u and hasattr(u, "token") and u.token:
            client = api.as_user(u)
        else:
            if _caller is None:
                _caller = make_user()
            client = api.as_user(_caller)
        return client.put(
            f"/v1/users/{user_id}/music-preferences",
            json={"preferences": preferences},
        )

    return _set


@pytest.fixture
def send_friend_request(api):
    def _send(requester_id, addressee_id, message=""):
        client = api.as_user(requester_id)
        return client.post(
            f"/v1/users/{requester_id}/friend-requests",
            json={"addressee_id": int(addressee_id), "message": message},
        )

    return _send


@pytest.fixture
def list_friend_requests(api):
    def _list(user_id, direction=None):
        client = api.as_user(user_id)
        params = {} if direction is None else {"direction": direction}
        return client.get(f"/v1/users/{user_id}/friend-requests", **params)

    return _list


@pytest.fixture
def accept_friend_request(api):
    def _accept(request_id, addressee_id):
        client = api.as_user(addressee_id)
        return client.post(
            f"/v1/friend-requests/{request_id}/accept",
            json={"addressee_id": int(addressee_id)},
        )

    return _accept


@pytest.fixture
def decline_friend_request(api):
    def _decline(request_id, addressee_id):
        client = api.as_user(addressee_id)
        return client.post(
            f"/v1/friend-requests/{request_id}/decline",
            json={"addressee_id": int(addressee_id)},
        )

    return _decline


@pytest.fixture
def befriend(send_friend_request, accept_friend_request):
    """Fait passer deux utilisateurs par le vrai flux demande/acceptation
    (par opposition à make_friendship, qui insère la ligne directement en
    base) -- à utiliser quand le test veut juste "deux amis" comme donnée de
    départ, sans exercer le flux lui-même."""

    def _befriend(user_a, user_b):
        status, body = send_friend_request(user_a, user_b)
        assert status == 200, body
        request_id = int(body["request"]["id"])
        status, body = accept_friend_request(request_id, user_b)
        assert status == 200, body

    return _befriend


@pytest.fixture
def block_user(api):
    def _block(blocker_id, blocked_id):
        client = api.as_user(blocker_id)
        return client.post(f"/v1/users/{blocker_id}/blocks", json={"blocked_id": int(blocked_id)})

    return _block


@pytest.fixture
def unblock_user(api):
    def _unblock(blocker_id, blocked_id):
        client = api.as_user(blocker_id)
        return client.delete(f"/v1/users/{blocker_id}/blocks/{blocked_id}")

    return _unblock


@pytest.fixture
def list_blocked_users(api):
    def _list(blocker_id):
        client = api.as_user(blocker_id)
        return client.get(f"/v1/users/{blocker_id}/blocks")

    return _list
