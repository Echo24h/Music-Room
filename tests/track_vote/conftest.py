"""Helpers propres à Music Track Vote (V.2.1), exposés en fixtures pour que
chaque fichier de ce dossier les utilise sans rien importer (voir
tests/conftest.py pour les fixtures partagées entre les trois services :
api, make_user, make_song, make_friendship)."""

import pytest


@pytest.fixture
def create_event(api):
    """POST /v1/events. `host_id` est positionnel (toujours requis), le
    reste (`name`, `visibility`, `vote_license`, les champs venue_*/
    vote_window_* pour location_time...) passe en kwargs et atterrit tel
    quel dans le corps JSON -- un appelant qui veut tester un cas précis
    n'a à préciser que les champs qui l'intéressent."""

    def _create(host_id, **overrides):
        payload = {"host_id": host_id, "name": overrides.pop("name", "Test Event")}
        payload.update(overrides)
        return api.as_user(host_id).post("/v1/events", json=payload)

    return _create


@pytest.fixture
def suggest(api):
    """POST /v1/events/{event_id}/queue -- ajoute `song` (un dict
    {id, deezer_song_id} produit par la fixture make_song) à la file de
    l'event. Rappel : si l'event était silencieux (rien en cours), ce
    morceau démarre la radio tout seul (autoStartIfIdle) et n'apparaîtra
    donc PAS dans body["queue"] de la réponse -- seulement dans
    body["playback"]["currentSong"]."""

    def _suggest(event_id, user_id, song, **kwargs):
        payload = {"deezer_song_id": song["deezer_song_id"], "user_id": user_id}
        payload.update(kwargs)
        return api.as_user(user_id).post(
            f"/v1/events/{event_id}/queue",
            json=payload,
        )

    return _suggest


@pytest.fixture
def vote(api):
    """POST /v1/events/{event_id}/queue/{entry_id}/vote. lat/lon ne servent
    qu'aux events en licence "location_time" (V.2.1) -- pour les licences
    "everyone"/"invited_only" ils sont ignorés côté serveur, donc les
    laisser à 0.0 par défaut ne fausse aucun autre test."""

    def _vote(event_id, entry_id, user_id, lat=0.0, lon=0.0):
        return api.as_user(user_id).post(
            f"/v1/events/{event_id}/queue/{entry_id}/vote",
            json={"user_id": user_id, "voter_latitude": lat, "voter_longitude": lon},
        )

    return _vote
