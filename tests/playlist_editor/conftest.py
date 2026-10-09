"""Helpers propres à Music Playlist Editor (V.2.3), exposés en fixtures pour
que chaque fichier de ce dossier les utilise sans rien importer (voir
tests/conftest.py pour les fixtures partagées entre les trois services :
api, make_user, make_song, make_friendship, tiny_png_base64, fetch_media)."""

import pytest


@pytest.fixture
def create_playlist(api):
    """POST /v1/playlists. `owner_id` est positionnel (toujours requis), le
    reste (`name`, `visibility`, `edit_license`...) passe en kwargs et
    atterrit tel quel dans le corps JSON."""

    def _create(owner_id, **overrides):
        client = api.as_user(owner_id)
        payload = {"owner_id": owner_id, "name": overrides.pop("name", "My Mix")}
        payload.update(overrides)
        return client.post("/v1/playlists", json=payload)

    return _create


@pytest.fixture
def set_playlist_cover(api, tiny_png_base64):
    def _set(playlist_id, user_id, image_base64=None, content_type="image/png"):
        client = api.as_user(user_id)
        return client.post(
            f"/v1/playlists/{playlist_id}/cover",
            json={"user_id": user_id, "image_data": image_base64 or tiny_png_base64, "content_type": content_type},
        )

    return _set


@pytest.fixture
def delete_playlist_cover(api):
    def _delete(playlist_id, user_id):
        client = api.as_user(user_id)
        return client.delete(f"/v1/playlists/{playlist_id}/cover?user_id={user_id}")

    return _delete
