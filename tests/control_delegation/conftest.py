"""Helpers propres à Music Control Delegation (V.2.2), exposés en fixtures
pour que chaque fichier de ce dossier les utilise sans rien importer (voir
tests/conftest.py pour les fixtures partagées entre les trois services :
api, make_user, make_song, make_friendship)."""

import pytest


@pytest.fixture
def register_device(api):
    """POST /v1/users/{user_id}/devices (RegisterDevice). Un identifiant
    unique est généré par défaut à partir de user_id si `identifier` n'est
    pas fourni -- pratique pour enregistrer rapidement "un appareil
    quelconque" ; passer le même `identifier` deux fois pour un même
    utilisateur exerce le comportement upsert (voir
    test_device_registration.py)."""

    def _register(user_id, identifier=None, platform="ios"):
        return api.post(
            f"/v1/users/{user_id}/devices",
            json={
                "device_identifier": identifier or f"device-{user_id}",
                "name": "Test Device",
                "platform": platform,
            },
        )

    return _register
