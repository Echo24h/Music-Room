"""SearchPublicPlaylists : le filtre Public de l'onglet Playlists -- toutes les
playlists publiques dont le nom contient la recherche (sans tenir compte de
la casse), les plus récentes d'abord, page par page. Jamais une privée, rien
d'un propriétaire bloqué."""

import uuid

import pytest


@pytest.fixture
def search_public(api, auth_headers, public_id_of):
    def _search(viewer_id, query="", page_size=0, page_token=""):
        params = f"query={query}&page_size={page_size}&page_token={page_token}"
        return api.get(
            f"/v1/users/{public_id_of(viewer_id)}/playlists/public?{params}",
            headers=auth_headers(viewer_id),
        )

    return _search


def _names(body):
    return [p["name"] for p in body["playlists"]]


def test_finds_public_playlists_by_name_never_private_ones(make_user, create_playlist, search_public):
    me = make_user()
    stranger = make_user()
    tag = uuid.uuid4().hex[:8]
    create_playlist(stranger, name=f"Jazz {tag} public", visibility="public")
    create_playlist(stranger, name=f"Jazz {tag} private", visibility="private")
    create_playlist(stranger, name=f"Rock {tag}", visibility="public")

    status, body = search_public(me, query=f"JAZZ {tag}")
    assert status == 200
    assert _names(body) == [f"Jazz {tag} public"]
    assert body["playlists"][0]["relation"] == "public"


def test_pages_newest_first(make_user, create_playlist, search_public):
    me = make_user()
    owner = make_user()
    tag = uuid.uuid4().hex[:8]
    for i in range(3):
        create_playlist(owner, name=f"Paged {tag} {i}", visibility="public")

    status, first = search_public(me, query=tag, page_size=2)
    assert status == 200
    assert _names(first) == [f"Paged {tag} 2", f"Paged {tag} 1"]
    assert first["nextPageToken"]

    status, second = search_public(me, query=tag, page_size=2, page_token=first["nextPageToken"])
    assert status == 200
    assert _names(second) == [f"Paged {tag} 0"]
    assert second.get("nextPageToken", "") == ""


def test_a_blocked_owner_is_left_out(make_user, create_playlist, search_public, db_conn):
    me = make_user()
    owner = make_user()
    tag = uuid.uuid4().hex[:8]
    create_playlist(owner, name=f"Blocked {tag}", visibility="public")
    with db_conn.cursor() as cur:
        cur.execute("INSERT INTO user_blocks (blocker_id, blocked_id) VALUES (%s, %s)", (me, owner))

    status, body = search_public(me, query=tag)
    assert status == 200
    assert _names(body) == []


def test_a_bad_page_token_is_refused(make_user, search_public):
    status, _ = search_public(make_user(), page_token="nope")
    assert status == 400
