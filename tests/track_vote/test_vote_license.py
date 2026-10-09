"""V.2.1 : par défaut tout le monde peut voter ; avec "invited_only" seuls
les invités le peuvent ; avec "location_time" il faut être dans le rayon du
lieu ET dans le créneau horaire quotidien. Aussi modifiable après création,
hôte uniquement (SetEventVoteLicense)."""

from datetime import datetime, timedelta
from zoneinfo import ZoneInfo

VENUE_TZ = "Europe/Paris"
PARIS = (48.8566, 2.3522)  # lat, lon du lieu de l'événement dans les tests location_time.
MADRID = (40.4168, -3.7038)  # à ~1000km de Paris : sert à simuler un vote "trop loin".


def _window_excluding_now(tz_name: str) -> tuple[str, str]:
    """Calcule un créneau d'une heure ("HH:MM", "HH:MM") garanti sans l'heure
    actuelle dedans, pour tester le refus "hors créneau" de façon
    déterministe (peu importe quand la suite tourne).

    On ne peut pas juste écrire un créneau fixe genre "02:00"-"03:00" : si les
    tests tournent pile à ce moment-là (CI de nuit, fuseau horaire du
    conteneur...), le test deviendrait vrai par accident. On décale donc de
    3h par rapport à "maintenant", dans un sens qui ne traverse jamais minuit
    (sinon la logique de comparaison d'heures se complique pour rien).
    """
    now = datetime.now(ZoneInfo(tz_name))
    if now.hour < 20:
        start = now + timedelta(hours=3)  # en avant : ne dépasse jamais 23h.
    else:
        start = now - timedelta(hours=3)  # après 20h, on recule plutôt.
    end = start + timedelta(hours=1)
    return start.strftime("%H:%M"), end.strftime("%H:%M")


def test_invited_only_restricts_voting_not_visibility(
    api, make_user, make_song, create_event, suggest, vote
):
    """"invited_only" est une restriction sur le VOTE, pas sur la visibilité
    de l'événement : contrairement à un event `visibility=private`, un event
    public avec cette licence reste trouvable par tout le monde -- seul le
    droit de voter est réservé aux membres invités. C'est une distinction
    facile à rater en lisant juste le sujet ("with the right license, the
    invited people are the only one who can vote"), d'où ce test dédié."""
    host = make_user()
    member = make_user()
    outsider = make_user()
    _, body = create_event(host, vote_license="invited_only")
    event_id = int(body["event"]["id"])
    api.post(
        f"/v1/events/{event_id}/members",
        json={"inviter_user_id": host, "invitee_user_id": member},
    )

    # Le premier morceau suggéré démarre tout seul la radio (event
    # silencieux) ; le second reste dans la file d'attente, c'est sur lui
    # qu'on va faire porter les votes.
    suggest(event_id, host, make_song())
    _, body = suggest(event_id, host, make_song())
    entry_id = int(body["queue"][0]["id"])

    # Public event (default visibility): the outsider can still see it...
    assert api.get(f"/v1/events/{event_id}", viewer_id=outsider)[0] == 200
    # ...but invited_only means only a member may vote.
    status, _ = vote(event_id, entry_id, outsider)
    assert status == 403

    status, body = vote(event_id, entry_id, member)
    assert status == 200 and body["accepted"] is True


def test_location_time_enforces_venue_radius(
    api, make_user, make_song, create_event, suggest, vote
):
    """Volet "lieu" de la licence location_time : même avec un créneau
    horaire qui couvre toute la journée (00:00-23:59, donc jamais la cause du
    refus ici), un vote envoyé depuis des coordonnées trop loin du lieu doit
    être refusé -- distance calculée côté serveur (formule de Haversine)."""
    host = make_user()
    nearby = make_user()
    far_away = make_user()
    _, body = create_event(
        host,
        vote_license="location_time",
        venue_latitude=PARIS[0],
        venue_longitude=PARIS[1],
        venue_radius_meters=200,  # 200m autour du lieu : Madrid en est très loin, Paris y est.
        vote_window_start="00:00",
        vote_window_end="23:59",
        vote_window_timezone=VENUE_TZ,
    )
    event_id = int(body["event"]["id"])
    suggest(event_id, host, make_song(), suggester_latitude=PARIS[0], suggester_longitude=PARIS[1])
    _, body = suggest(event_id, host, make_song(), suggester_latitude=PARIS[0], suggester_longitude=PARIS[1])
    entry_id = int(body["queue"][0]["id"])

    # Vote envoyé depuis Madrid : bien en dehors du rayon de 200m -> refusé.
    status, _ = vote(event_id, entry_id, far_away, *MADRID)
    assert status == 403

    # Même coordonnées que le lieu : accepté.
    status, body = vote(event_id, entry_id, nearby, *PARIS)
    assert status == 200 and body["accepted"] is True


def test_location_time_enforces_daily_window(
    api, make_user, make_song, create_event, suggest, vote
):
    """Volet "créneau horaire" de la licence location_time : cette fois le
    votant est physiquement au bon endroit (mêmes coordonnées que le lieu),
    mais le créneau autorisé du jour ne couvre pas l'heure actuelle -> refusé
    quand même. Isole ce cas de celui du rayon (test précédent) pour que
    l'échec pointe sans ambiguïté vers la bonne règle."""
    host = make_user()
    voter = make_user()
    start, end = _window_excluding_now(VENUE_TZ)
    _, body = create_event(host)
    event_id = int(body["event"]["id"])
    suggest(event_id, host, make_song())
    _, body = suggest(event_id, host, make_song())
    entry_id = int(body["queue"][0]["id"])

    # Met à jour la licence vers location_time avec créneau excluant maintenant.
    api.as_user(host).patch(
        f"/v1/events/{event_id}/vote-license",
        json={
            "user_id": host,
            "vote_license": "location_time",
            "venue_latitude": PARIS[0],
            "venue_longitude": PARIS[1],
            "venue_radius_meters": 200,
            "vote_window_start": start,
            "vote_window_end": end,
            "vote_window_timezone": VENUE_TZ,
        },
    )

    # Right at the venue, but outside today's vote window: still denied.
    status, _ = vote(event_id, entry_id, voter, *PARIS)
    assert status == 403


def test_set_after_creation_is_host_only(api, make_user, create_event):
    """La licence de vote n'est pas figée à la création : SetEventVoteLicense
    permet de la changer plus tard, mais seulement pour l'hôte -- n'importe
    qui d'autre reçoit un 403, même sur un event dont la licence de départ
    était "everyone" (donc ouverte à tous pour VOTER, mais pas pour changer
    les réglages)."""
    host = make_user()
    other = make_user()
    _, body = create_event(host)
    event_id = int(body["event"]["id"])

    # Un participant quelconque ne peut pas changer la licence.
    status, _ = api.patch(
        f"/v1/events/{event_id}/vote-license",
        json={"user_id": other, "vote_license": "invited_only"},
    )
    assert status == 403

    # L'hôte, si.
    status, body = api.patch(
        f"/v1/events/{event_id}/vote-license",
        json={"user_id": host, "vote_license": "invited_only"},
    )
    assert status == 200
    assert body["event"]["voteLicense"] == "invited_only"
