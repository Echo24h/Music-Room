"""Un id qui n'existe pas reste un 404 simple (par opposition à une donnée
existante mais cachée par la visibilité, couvert par
test_profile_visibility.py et test_friends.py)."""

NONEXISTENT_ID = 999_999_999


def test_get_user_with_unknown_id_is_not_found(get_user):
    status, _ = get_user(NONEXISTENT_ID)
    assert status == 404


def test_update_profile_of_unknown_user_is_not_found(update_profile):
    status, _ = update_profile(NONEXISTENT_ID, first_name="Alice")
    assert status == 404


def test_set_music_preferences_of_unknown_user_is_not_found(set_music_preferences):
    status, _ = set_music_preferences(
        NONEXISTENT_ID, [{"deezer_genre_id": 132, "genre_name": "Pop", "weight": 5}]
    )
    assert status == 404
