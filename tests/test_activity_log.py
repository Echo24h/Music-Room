"""docs/todo.md §6 : chaque appel gRPC/REST écrit une ligne dans
activity_logs (schéma et requête CreateActivityLog déjà en place depuis le
début -- db/schema/00014_activity_logs.sql, db/query/activity_logs.sql --
jamais appelée avant ce point). L'écriture est asynchrone (goroutine,
best-effort dans internal/interceptor/activitylog.go) pour ne jamais
ralentir la requête qu'elle décrit, d'où le passage par `eventually` plutôt
qu'une lecture immédiate."""

import time
import uuid


def _latest_log(db_conn, action, user_id=None):
    with db_conn.cursor() as cur:
        if user_id is None:
            cur.execute(
                "SELECT user_id, result_code, metadata, created_at FROM activity_logs "
                "WHERE action = %s AND user_id IS NULL ORDER BY created_at DESC LIMIT 1",
                (action,),
            )
        else:
            cur.execute(
                "SELECT user_id, result_code, metadata, created_at FROM activity_logs "
                "WHERE action = %s AND user_id = %s ORDER BY created_at DESC LIMIT 1",
                (action, user_id),
            )
        return cur.fetchone()


def test_successful_call_is_logged_with_headers(make_user, api, auth_headers, db_conn, eventually):
    host = make_user()
    action = "/music_room.v1.PlaylistService/CreatePlaylist"
    headers = {
        **auth_headers(host),
        "x-platform": "ios",
        "x-device-model": "iPhone15,3",
        "x-app-version": "1.2.3",
    }

    status, _ = api.post("/v1/playlists", json={"name": "Activity log test"}, headers=headers)
    assert status == 200

    row = eventually(
        lambda: (_latest_log(db_conn, action, host),),
        lambda row: row is not None,
    )[0]
    assert row is not None
    user_id, result_code, metadata, _ = row
    assert user_id == host
    assert result_code == 0  # codes.OK
    # psycopg2 désérialise déjà JSONB en dict -- pas de json.loads ici.
    assert metadata == {
        "x-platform": "ios",
        "x-device-model": "iPhone15,3",
        "x-app-version": "1.2.3",
    }


def test_permission_denial_is_logged_with_result_code_7_and_the_caller(
    make_user, api, auth_headers, db_conn, eventually
):
    """result_code = 7 est codes.PermissionDenied -- exactement ce que
    docs/todo.md §6 demande de garantir. L'appelant est bien identifié même
    si la requête est refusée : il a passé l'authentification, seule
    l'autorisation sur l'objet (une playlist inexistante ici) échoue."""
    host = make_user()
    action = "/music_room.v1.PlaylistService/DeletePlaylist"

    status, _ = api.delete(f"/v1/playlists/{uuid.uuid4()}", headers=auth_headers(host))
    assert status == 403

    row = eventually(
        lambda: (_latest_log(db_conn, action, host),),
        lambda row: row is not None,
    )[0]
    assert row is not None
    user_id, result_code, _, _ = row
    assert user_id == host
    assert result_code == 7


def test_unauthenticated_call_is_logged_without_a_user(api, db_conn, eventually):
    action = "/music_room.v1.PlaylistService/CreatePlaylist"
    # Marqueur temporel pour ne pas confondre avec une ligne anonyme plus
    # ancienne laissée par un test précédent -- il n'y a pas d'user_id ici
    # pour cibler la bonne ligne autrement.
    before = time.time()

    status, _ = api.post(
        "/v1/playlists", json={"name": "x"}, headers={"Authorization": "Bearer not-a-real-token"}
    )
    assert status == 401

    row = eventually(
        lambda: (_latest_log(db_conn, action, user_id=None),),
        lambda row: row is not None and row[3].timestamp() >= before,
    )[0]
    assert row is not None
    user_id, result_code, _, _ = row
    assert user_id is None
    assert result_code == 16  # codes.Unauthenticated
