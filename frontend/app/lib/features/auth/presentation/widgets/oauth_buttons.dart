import 'package:flutter/material.dart';

import 'package:app/core/models/auth/oauth_provider.dart';
import 'package:app/core/theme/app_dimens.dart';

/// One button per [OAuthProvider], used on sign-in (and later to link
/// accounts from settings).
///
/// [onPressed] null disables them all with a "coming soon" label: the server
/// side works, but the browser step that gets an authorization code from the
/// provider is not wired yet (docs/auth-client.md). Passing a callback is all
/// the page will need to change when it is.
class OAuthButtons extends StatelessWidget {
  final void Function(OAuthProvider provider)? onPressed;
  final String verb;

  const OAuthButtons({super.key, required this.onPressed, this.verb = 'Continue with'});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final provider in OAuthProvider.values) ...[
          if (provider != OAuthProvider.values.first) const SizedBox(height: AppDimens.spacingS),
          _OAuthButton(
            provider: provider,
            label: onPressed == null
                ? '$verb ${provider.label} (coming soon)'
                : '$verb ${provider.label}',
            onPressed: onPressed == null ? null : () => onPressed!(provider),
          ),
        ],
      ],
    );
  }
}

class _OAuthButton extends StatelessWidget {
  final OAuthProvider provider;
  final String label;
  final VoidCallback? onPressed;

  const _OAuthButton({required this.provider, required this.label, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    return SizedBox(
      height: 48,
      child: OutlinedButton(
        onPressed: onPressed,
        style: OutlinedButton.styleFrom(
          side: BorderSide(color: colorScheme.outlineVariant),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppDimens.radiusL)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // No brand assets in the app: a letter badge stands in for the logo.
            Container(
              width: 26,
              height: 26,
              decoration: BoxDecoration(
                color: colorScheme.primaryContainer,
                shape: BoxShape.circle,
              ),
              alignment: Alignment.center,
              child: Text(
                provider.badge,
                style: theme.textTheme.labelMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: colorScheme.onPrimaryContainer,
                ),
              ),
            ),
            const SizedBox(width: AppDimens.spacingS),
            Flexible(child: Text(label, overflow: TextOverflow.ellipsis)),
          ],
        ),
      ),
    );
  }
}
