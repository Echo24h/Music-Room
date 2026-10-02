import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import 'package:app/core/models/user/profile_update.dart';
import 'package:app/core/validation/validators.dart';
import 'package:app/core/widgets/app_text_field.dart';
import 'package:app/core/widgets/app_wordmark.dart';
import 'package:app/core/widgets/busy_state.dart';
import 'package:app/core/widgets/form_page.dart';
import 'package:app/core/widgets/loading_button.dart';
import 'package:app/features/auth/presentation/auth_error_messages.dart';
import 'package:app/features/auth/presentation/stores/session_store.dart';
import 'package:app/globals/app_router.dart';

/// Sign-up. Email, display name and password are what Register requires;
/// the rest is the optional profile (user_profiles), saved right after.
///
/// No navigation on success: the router moves a new, unverified account to
/// /verify-email by itself.
class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> with BusyState<RegisterPage> {
  final _formKey = GlobalKey<FormState>();

  final _email = TextEditingController();
  final _displayName = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();

  final _firstName = TextEditingController();
  final _lastName = TextEditingController();
  final _birthDate = ValueNotifier<DateTime?>(null);
  final _city = TextEditingController();
  final _country = TextEditingController();
  final _phone = TextEditingController();
  final _bio = TextEditingController();

  @override
  void dispose() {
    for (final c in [
      _email, _displayName, _password, _confirm,
      _firstName, _lastName, _city, _country, _phone, _bio,
    ]) {
      c.dispose();
    }
    _birthDate.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }
    final store = context.read<SessionStore>();
    // Captured now: by the time register returns, the router has replaced
    // this page, but the app-wide messenger is still there.
    final messenger = ScaffoldMessenger.of(context);
    final profile = ProfileUpdate.fromForm(
      firstName: _firstName.text,
      lastName: _lastName.text,
      birthDate: _birthDate.value,
      city: _city.text,
      countryCode: _country.text,
      phoneNumber: _phone.text,
      bio: _bio.text,
    );
    await run(
      () async {
        final profileSaved = await store.register(
          email: _email.text,
          password: _password.text,
          displayName: _displayName.text,
          profile: profile,
        );
        if (!profileSaved) {
          messenger.showSnackBar(const SnackBar(
            content: Text('Account created, but your profile details could not be saved. '
                'You can add them later.'),
          ));
        }
      },
      message: (error) => authErrorMessage(error, AuthAction.register),
    );
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return FormPage(
      formKey: _formKey,
      children: [
        const AppWordmark(subtitle: 'Create your account'),
        FormGap.large,
        EmailField(controller: _email),
        FormGap.field,
        AppTextField(
          controller: _displayName,
          label: 'Display name',
          hint: 'How others see you',
          icon: Icons.alternate_email_rounded,
          autofillHints: const [AutofillHints.nickname],
          validator: Validators.required('Choose a display name'),
        ),
        FormGap.field,
        PasswordField(
          controller: _password,
          isNew: true,
          textInputAction: TextInputAction.next,
          validator: Validators.compose([
            Validators.required('Choose a password'),
            Validators.minLength(8, 'At least 8 characters'),
          ]),
        ),
        FormGap.field,
        PasswordField(
          controller: _confirm,
          label: 'Confirm password',
          isNew: true,
          textInputAction: TextInputAction.next,
          validator: Validators.matches(_password, 'Passwords do not match'),
        ),
        FormGap.section,
        Text('Optional', style: textTheme.titleSmall),
        FormGap.small,
        Row(
          children: [
            Expanded(
              child: AppTextField(
                controller: _firstName,
                label: 'First name',
                textCapitalization: TextCapitalization.words,
                autofillHints: const [AutofillHints.givenName],
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: AppTextField(
                controller: _lastName,
                label: 'Last name',
                textCapitalization: TextCapitalization.words,
                autofillHints: const [AutofillHints.familyName],
              ),
            ),
          ],
        ),
        FormGap.field,
        DateField(value: _birthDate, label: 'Birth date'),
        FormGap.field,
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              flex: 2,
              child: AppTextField(
                controller: _city,
                label: 'City',
                icon: Icons.location_city_outlined,
                textCapitalization: TextCapitalization.words,
                autofillHints: const [AutofillHints.addressCity],
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: AppTextField(
                controller: _country,
                label: 'Country',
                hint: 'FR',
                maxLength: 2,
                textCapitalization: TextCapitalization.characters,
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp('[a-zA-Z]')),
                  _UpperCaseFormatter(),
                ],
                validator: Validators.optional(Validators.countryCode('2 letters')),
              ),
            ),
          ],
        ),
        FormGap.field,
        AppTextField(
          controller: _phone,
          label: 'Phone',
          icon: Icons.phone_outlined,
          keyboardType: TextInputType.phone,
          autofillHints: const [AutofillHints.telephoneNumber],
          validator: Validators.optional(Validators.phone()),
        ),
        FormGap.field,
        AppTextField(
          controller: _bio,
          label: 'Bio',
          hint: 'A few words about you and your music',
          keyboardType: TextInputType.multiline,
          textInputAction: TextInputAction.newline,
          maxLines: 3,
        ),
        FormGap.large,
        LoadingButton(label: 'Create account', busy: busy, onPressed: _submit),
        FormGap.small,
        TextButton(
          onPressed: busy ? null : () => context.go(loginRoute),
          child: const Text('Already have an account? Sign in'),
        ),
      ],
    );
  }
}

/// Country codes are stored upper case (the DB CHECK is `^[A-Z]{2}$`).
class _UpperCaseFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(TextEditingValue oldValue, TextEditingValue newValue) =>
      newValue.copyWith(text: newValue.text.toUpperCase());
}
