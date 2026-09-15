"""V.1 : "the application must demand a mail validation". VerifyEmail(code)
consomme un code à usage unique et marque l'email vérifié.

RequestEmailVerification (l'émission du code) n'est pas encore implémentée
(stub Unimplemented, "needs the auth interceptor" -- voir
internal/services/auth_service.go et docs/todo.md §2) : ces tests posent
donc le token directement en base via issue_email_verification_code, plutôt
que de passer par l'API pour l'émission."""


def test_verify_email_with_a_valid_code_succeeds(
    register, unique_account, user_id_by_email, issue_email_verification_code, verify_email
):
    account = unique_account()
    register(account["email"], account["password"], account["display_name"])
    user_id = user_id_by_email(account["email"])
    code = issue_email_verification_code(user_id)

    status, _ = verify_email(code)
    assert status == "OK"


def test_verify_email_with_an_unknown_code_is_invalid_argument(verify_email):
    status, _ = verify_email("000000")
    assert status == "InvalidArgument"


def test_verify_email_with_an_already_consumed_code_is_invalid_argument(
    register, unique_account, user_id_by_email, issue_email_verification_code, verify_email
):
    """Même code, deuxième appel : consommé une première fois, il doit se
    comporter comme un code inconnu -- pas d'erreur distincte qui dirait
    "déjà utilisé" (même raisonnement que emailverif.Service.Verify)."""
    account = unique_account()
    register(account["email"], account["password"], account["display_name"])
    user_id = user_id_by_email(account["email"])
    code = issue_email_verification_code(user_id)
    assert verify_email(code)[0] == "OK"

    status, _ = verify_email(code)
    assert status == "InvalidArgument"


def test_verify_email_with_an_expired_code_is_invalid_argument(
    register, unique_account, user_id_by_email, issue_email_verification_code, verify_email
):
    account = unique_account()
    register(account["email"], account["password"], account["display_name"])
    user_id = user_id_by_email(account["email"])
    code = issue_email_verification_code(user_id, expires_in_minutes=-1)

    status, _ = verify_email(code)
    assert status == "InvalidArgument"


def test_verify_email_when_already_verified_is_failed_precondition(
    register, unique_account, user_id_by_email, issue_email_verification_code, verify_email
):
    """Un deuxième code valide pour un compte déjà vérifié doit remonter une
    erreur distincte (FailedPrecondition, emailverif.ErrAlreadyVerified) --
    pas le même InvalidArgument qu'un code inconnu/expiré/consommé."""
    account = unique_account()
    register(account["email"], account["password"], account["display_name"])
    user_id = user_id_by_email(account["email"])
    assert verify_email(issue_email_verification_code(user_id))[0] == "OK"

    second_code = issue_email_verification_code(user_id)
    status, _ = verify_email(second_code)
    assert status == "FailedPrecondition"
