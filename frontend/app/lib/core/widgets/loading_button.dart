import 'package:flutter/material.dart';

/// The primary action of a form. Shows a spinner and ignores taps while
/// [busy], so a slow request can't be submitted twice.
class LoadingButton extends StatelessWidget {
  final String label;
  final bool busy;
  final VoidCallback? onPressed;

  const LoadingButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.busy = false,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return SizedBox(
      height: 52,
      child: FilledButton(
        onPressed: busy ? null : onPressed,
        child: busy
            ? SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(strokeWidth: 2.5, color: colorScheme.primary),
              )
            : Text(label, style: const TextStyle(fontWeight: FontWeight.bold)),
      ),
    );
  }
}
