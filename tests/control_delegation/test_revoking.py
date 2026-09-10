"""RevokeDeviceControl : seul le propriétaire de l'appareil peut retirer une
délégation qu'il a accordée.

Ce test vérifie la liste des délégations (avant/après) ; pour vérifier que
révoquer coupe vraiment l'ACCÈS (et pas juste la ligne dans la liste), voir
control_delegation/test_standing_grant.py::test_revoking_a_standing_grant_removes_playback_control.
"""


def test_grant_then_revoke_round_trip(api, make_user, make_friendship, register_device):
    """Cycle de vie complet d'une délégation : on l'accorde (elle apparaît
    dans ListDeviceControlLicenses), on vérifie que seul le propriétaire de
    l'appareil peut la révoquer (l'ami lui-même ne le peut pas, même si
    c'est SA délégation qui est en jeu), puis on la révoque et on confirme
    qu'elle a bien disparu de la liste."""
    owner = make_user()
    friend = make_user()
    make_friendship(owner, friend)
    _, body = register_device(owner)
    device_id = int(body["device"]["id"])

    status, body = api.post(
        f"/v1/devices/{device_id}/control-licenses",
        json={"granter_user_id": owner, "grantee_user_id": friend},
    )
    assert status == 200
    license_id = int(body["license"]["id"])
    assert int(body["license"]["granteeUserId"]) == friend

    status, body = api.get(f"/v1/devices/{device_id}/control-licenses", viewer_user_id=owner)
    assert status == 200
    assert [int(item["id"]) for item in body["licenses"]] == [license_id]

    # Only the owner may revoke. The ownership check lives in the SQL WHERE
    # clause (same pattern as CastQueueVote), so a mismatched owner reads as
    # "no such live delegation" (404), not a distinct 403.
    status, _ = api.delete(
        f"/v1/devices/{device_id}/control-licenses/{license_id}?revoker_user_id={friend}"
    )
    assert status == 404

    # Le vrai propriétaire, en revanche, révoque sans problème.
    status, _ = api.delete(
        f"/v1/devices/{device_id}/control-licenses/{license_id}?revoker_user_id={owner}"
    )
    assert status == 200

    status, body = api.get(f"/v1/devices/{device_id}/control-licenses", viewer_user_id=owner)
    assert status == 200
    assert body["licenses"] == []
