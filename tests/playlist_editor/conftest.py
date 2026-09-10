"""Helpers propres à Music Playlist Editor (V.2.3), exposés en fixtures pour
que chaque fichier de ce dossier les utilise sans rien importer (voir
tests/conftest.py pour les fixtures partagées entre les trois services :
api, make_user, make_song, make_friendship)."""

import pytest


@pytest.fixture
def create_playlist(api):
    """POST /v1/playlists. `owner_id` est positionnel (toujours requis), le
    reste (`name`, `visibility`, `edit_license`...) passe en kwargs et
    atterrit tel quel dans le corps JSON."""

    def _create(owner_id, **overrides):
        payload = {"owner_id": owner_id, "name": overrides.pop("name", "My Mix")}
        payload.update(overrides)
        return api.post("/v1/playlists", json=payload)

    return _create
