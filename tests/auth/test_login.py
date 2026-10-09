"""V.1 : connexion par email/mot de passe. Login ne distingue jamais "email
inconnu" de "mauvais mot de passe" -- une seule erreur, pour ne pas révéler
quels emails ont un compte (login.ErrInvalidCredentials)."""


def test_login_with_correct_credentials_returns_a_session(register, login, unique_account):
    account = unique_account()
    register(account["email"], account["password"], account["display_name"])

    status, body = login(account["email"], account["password"])
    assert status == "OK"
    assert body["sessionToken"]
    assert body["displayName"] == account["display_name"]
    assert body["email"] == account["email"]
    assert int(body.get("expiresAt") or body.get("expiresAtUnix")) > 0


def test_login_with_wrong_password_is_unauthenticated(register, login, unique_account):
    account = unique_account()
    register(account["email"], account["password"], account["display_name"])

    status, _ = login(account["email"], "not-the-password")
    assert status == "Unauthenticated"


def test_login_with_unknown_email_is_unauthenticated(login, unique_account):
    account = unique_account()
    status, _ = login(account["email"], account["password"])
    assert status == "Unauthenticated"


def test_two_logins_issue_different_session_tokens(register, login, unique_account):
    """Chaque connexion émet un nouveau token opaque -- pas de token
    réutilisé ou dérivé d'un secret partagé."""
    account = unique_account()
    register(account["email"], account["password"], account["display_name"])

    _, first = login(account["email"], account["password"])
    _, second = login(account["email"], account["password"])
    assert first["sessionToken"] != second["sessionToken"]
