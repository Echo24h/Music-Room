"""Event lifecycle state machine (docs/todo.md §3, docs/permissions.md §13) :
scheduled -> live -> paused <-> live -> ended, `ended` terminal.
can_change_status (host ou admin) est vérifié par l'intercepteur ; ce fichier
vérifie le graphe des transitions légales lui-même (la comparaison de statut
dans la requête SQL, docs/api/event-service.md)."""


def test_full_manual_lifecycle(make_user, create_event, start_event, pause_event, resume_event, end_event):
    host = make_user()
    _, body = create_event(host)
    event_id = int(body["event"]["id"])
    assert body["event"]["status"] == "scheduled"

    status, body = start_event(event_id, host)
    assert status == 200
    assert body["event"]["status"] == "live"

    status, body = pause_event(event_id, host)
    assert status == 200
    assert body["event"]["status"] == "paused"

    status, body = resume_event(event_id, host)
    assert status == 200
    assert body["event"]["status"] == "live"

    status, body = end_event(event_id, host)
    assert status == 200
    assert body["event"]["status"] == "ended"


def test_end_is_legal_directly_from_paused(make_user, create_event, start_event, pause_event, end_event):
    """Pas besoin de repasser par resume : un host qui a mis en pause peut
    terminer directement (docs/todo.md, décision explicite)."""
    host = make_user()
    _, body = create_event(host)
    event_id = int(body["event"]["id"])
    start_event(event_id, host)
    pause_event(event_id, host)

    status, body = end_event(event_id, host)
    assert status == 200
    assert body["event"]["status"] == "ended"


def test_cannot_pause_a_scheduled_event(make_user, create_event, pause_event):
    host = make_user()
    _, body = create_event(host)
    event_id = int(body["event"]["id"])

    status, _ = pause_event(event_id, host)
    assert status == 400  # FailedPrecondition


def test_cannot_start_twice(make_user, create_event, start_event):
    host = make_user()
    _, body = create_event(host)
    event_id = int(body["event"]["id"])
    start_event(event_id, host)

    status, _ = start_event(event_id, host)
    assert status == 400


def test_cannot_resume_a_live_event(make_user, create_event, start_event, resume_event):
    host = make_user()
    _, body = create_event(host)
    event_id = int(body["event"]["id"])
    start_event(event_id, host)

    status, _ = resume_event(event_id, host)
    assert status == 400


def test_cannot_end_a_scheduled_event(make_user, create_event, end_event):
    """ended = "une session live qui s'est terminée", pas "annulée avant
    même d'avoir commencé" -- ça passe par DeleteEvent, pas par une
    transition de statut (docs/todo.md, décision explicite)."""
    host = make_user()
    _, body = create_event(host)
    event_id = int(body["event"]["id"])

    status, _ = end_event(event_id, host)
    assert status == 400


def test_ended_is_terminal(make_user, create_event, start_event, end_event, resume_event):
    host = make_user()
    _, body = create_event(host)
    event_id = int(body["event"]["id"])
    start_event(event_id, host)
    end_event(event_id, host)

    status, _ = resume_event(event_id, host)
    assert status == 400
    status, _ = end_event(event_id, host)
    assert status == 400


def test_non_host_cannot_change_status(make_user, create_event, invite_to_event, start_event, eventually):
    host = make_user()
    member = make_user()
    _, body = create_event(host)
    event_id = int(body["event"]["id"])
    invite_to_event(event_id, host, member)

    # can_change_status est host ou admin -- un simple membre invité (rôle
    # par défaut : editor) n'y a pas droit.
    status, _ = eventually(
        lambda: start_event(event_id, member),
        lambda status, _: status != 404,  # laisse le temps à l'invitation.
    )
    assert status == 403
