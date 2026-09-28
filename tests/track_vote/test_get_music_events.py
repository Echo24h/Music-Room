"""GetMusicEvents (GET /v1/users/{user_public_id}/events) : liste les events
dont l'appelant est l'hôte, jamais ceux d'un autre -- écrit après un doute
sur une éventuelle fuite vers des events invisibles (rien trouvé en relisant
le code : ListEventsByHost filtre déjà par host_id, et user_public_id est un
CallerPublicIDField -- policy.go -- donc toujours l'appelant lui-même). Ce
fichier vérifie les deux empiriquement plutôt que de laisser la lecture de
code comme seule preuve."""


def test_only_lists_the_caller_own_events(make_user, create_event, get_music_events):
    host = make_user()
    other = make_user()
    _, body = create_event(host, visibility="public")
    hosted_id = int(body["event"]["id"])
    # Deux events d'un autre hôte, un public et un privé -- ni l'un ni
    # l'autre ne doit apparaître, peu importe leur visibilité : cette RPC ne
    # liste jamais que les events dont l'appelant est l'hôte.
    create_event(other, visibility="public")
    create_event(other, visibility="private")

    status, body = get_music_events(host, host)
    assert status == 200
    ids = {int(e["id"]) for e in body["events"]}
    assert ids == {hosted_id}


def test_cannot_list_another_users_events(make_user, create_event, get_music_events):
    """user_public_id est un CallerPublicIDField (policy.go) : demander la
    liste de quelqu'un d'autre est rejeté avant même d'atteindre le handler,
    pas juste filtré côté réponse."""
    host = make_user()
    stranger = make_user()
    create_event(host, visibility="public")

    status, _ = get_music_events(host, stranger)
    assert status == 403
