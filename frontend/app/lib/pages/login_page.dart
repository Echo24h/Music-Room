import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import 'package:app/core/widgets/app_text_field.dart';
import 'package:app/core/widgets/app_wordmark.dart';
import 'package:app/core/widgets/busy_state.dart';
import 'package:app/core/widgets/form_page.dart';
import 'package:app/core/widgets/loading_button.dart';
import 'package:app/core/widgets/or_divider.dart';
import 'package:app/features/auth/presentation/auth_error_messages.dart';
import 'package:app/features/auth/presentation/stores/session_store.dart';
import 'package:app/features/auth/presentation/widgets/oauth_buttons.dart';
import 'package:app/globals/app_router.dart';

/// Email + password sign-in, with links to sign-up and password reset.
///
/// No navigation on success: the router redirects on the new session state
/// (to /verify-email or the home page).
class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> with BusyState<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }
    final store = context.read<SessionStore>();
    await run(
      () => store.login(email: _email.text, password: _password.text),
      message: (error) => authErrorMessage(error, AuthAction.login),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final expired = context.read<SessionStore>().state.value == const SignedOut(expired: true);

    return FormPage(
      formKey: _formKey,
      children: [
        const AppWordmark(),
        if (expired) ...[
          FormGap.field,
          Text(
            'Your session has ended. Please sign in again.',
            style: TextStyle(color: colorScheme.error),
            textAlign: TextAlign.center,
          ),
        ],
        FormGap.large,
        EmailField(controller: _email),
        FormGap.field,
        PasswordField(controller: _password, onSubmitted: (_) => _submit()),
        Align(
          alignment: Alignment.centerRight,
          child: TextButton(
            onPressed: () => context.go(forgotPasswordRoute),
            child: const Text('Forgot your password?'),
          ),
        ),
        FormGap.small,
        LoadingButton(label: 'Sign in', busy: busy, onPressed: _submit),
        FormGap.small,
        OutlinedButton(
          onPressed: busy ? null : () => context.go(registerRoute),
          style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(48)),
          child: const Text('Sign up'),
        ),
        FormGap.section,
        const OrDivider(),
        FormGap.section,
        const OAuthButtons(onPressed: null),
      ],
    );
  }
}
