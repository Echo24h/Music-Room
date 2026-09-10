"""Helpers propres à UserService (V.1 profil, préférences musicales, réseau
social), exposés en fixtures pour que chaque fichier de ce dossier les
utilise sans rien importer (voir tests/conftest.py pour les fixtures
partagées entre les quatre services : api, make_user, make_song,
make_friendship)."""

import requests

import pytest

# 1x1 transparent PNG, valid enough for image-service (image::load_from_memory)
# to accept and resize -- pixel content doesn't matter for these tests.
TINY_PNG_BASE64 = (
    "iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mNk"
    "+A8AAQUBAScY42YAAAAASUVORK5CYII="
)


@pytest.fixture
def tiny_png_base64():
    return TINY_PNG_BASE64


@pytest.fixture
def upload_avatar(api):
    def _upload(user_id, image_base64=TINY_PNG_BASE64, content_type="image/png"):
        return api.post(
            f"/v1/users/{user_id}/avatar",
            json={"image_data": image_base64, "content_type": content_type},
        )

    return _upload


@pytest.fixture
def delete_avatar(api):
    def _delete(user_id):
        return api.delete(f"/v1/users/{user_id}/avatar")

    return _delete


@pytest.fixture
def fetch_media(api):
    """GET direct sur /media/<storage_key> -- pas de JSON ici (fichier
    binaire), donc en dehors du client Api partagé."""

    def _fetch(storage_key):
        r = requests.get(f"{api.base_url}/media/{storage_key}", timeout=10)
        return r.status_code, r.content

    return _fetch


@pytest.fixture
def get_user(api):
    """GET /v1/users/{id}?viewer_id=. viewer_id=None omet le paramètre
    (viewer anonyme, équivalent à viewer_id=0 côté serveur)."""

    def _get(user_id, viewer_id=None):
        params = {} if viewer_id is None else {"viewer_id": viewer_id}
        return api.get(f"/v1/users/{user_id}", **params)

    return _get


@pytest.fixture
def update_profile(api):
    """PATCH /v1/users/{user_id}/profile. Seuls les champs passés en kwargs
    atterrissent dans le corps JSON -- ne rien passer d'autre qu'un champ
    revient donc à laisser les autres "inchangés" (voir test_visibility.py
    sur ce que ça implique pour une chaîne vide)."""

    def _update(user_id, **fields):
        return api.patch(f"/v1/users/{user_id}/profile", json=fields)

    return _update


@pytest.fixture
def set_music_preferences(api):
    """PUT /v1/users/{user_id}/music-preferences. `preferences` est une
    liste de (deezer_genre_id, genre_name, weight) ; remplace tout
    l'ensemble existant, ce n'est pas un ajout."""

    def _set(user_id, preferences):
        return api.put(
            f"/v1/users/{user_id}/music-preferences",
            json={"preferences": preferences},
        )

    return _set


@pytest.fixture
def send_friend_request(api):
    def _send(requester_id, addressee_id, message=""):
        return api.post(
            f"/v1/users/{requester_id}/friend-requests",
            json={"addressee_id": addressee_id, "message": message},
        )

    return _send


@pytest.fixture
def list_friend_requests(api):
    def _list(user_id, direction=None):
        params = {} if direction is None else {"direction": direction}
        return api.get(f"/v1/users/{user_id}/friend-requests", **params)

    return _list


@pytest.fixture
def accept_friend_request(api):
    def _accept(request_id, addressee_id):
        return api.post(
            f"/v1/friend-requests/{request_id}/accept",
            json={"addressee_id": addressee_id},
        )

    return _accept


@pytest.fixture
def decline_friend_request(api):
    def _decline(request_id, addressee_id):
        return api.post(
            f"/v1/friend-requests/{request_id}/decline",
            json={"addressee_id": addressee_id},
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
        return api.post(f"/v1/users/{blocker_id}/blocks", json={"blocked_id": blocked_id})

    return _block


@pytest.fixture
def unblock_user(api):
    def _unblock(blocker_id, blocked_id):
        return api.delete(f"/v1/users/{blocker_id}/blocks/{blocked_id}")

    return _unblock


@pytest.fixture
def list_blocked_users(api):
    def _list(blocker_id):
        return api.get(f"/v1/users/{blocker_id}/blocks")

    return _list
