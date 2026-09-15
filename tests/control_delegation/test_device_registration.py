"""RegisterDevice : un même device_identifier réutilise toujours la même
ligne (upsert), pas d'accumulation de doublons."""


def test_upserts_by_identifier(api, make_user, register_device):
    """Le client mobile envoie le même device_identifier (généré une fois à
    l'installation) à chaque enregistrement -- typiquement à chaque
    connexion. Ré-enregistrer un appareil déjà connu doit mettre à jour la
    même ligne (même id renvoyé), pas en créer une deuxième : sinon
    ListMyDevices se remplirait de doublons du même téléphone au fil des
    connexions."""
    user = make_user()
    status, body = register_device(user, identifier="stable-id")
    assert status == 200
    device_id = int(body["device"]["id"])
    assert body["device"]["isActive"] is True

    # Same identifier again: same row, updated in place, not a duplicate.
    status, body = register_device(user, identifier="stable-id")
    assert status == 200
    assert int(body["device"]["id"]) == device_id

    status, body = api.get(f"/v1/users/{user}/devices")
    assert status == 200
    assert len(body["devices"]) == 1


def test_list_my_devices_when_none_registered_is_empty(api, make_user):
    """Un utilisateur qui n'a jamais enregistré d'appareil doit voir une
    liste vide, pas une erreur -- cas limite trivial mais qui vaut le coup
    d'être explicite (première utilisation de l'app, avant tout
    RegisterDevice)."""
    user = make_user()
    status, body = api.get(f"/v1/users/{user}/devices")
    assert status == 200
    assert body["devices"] == []
