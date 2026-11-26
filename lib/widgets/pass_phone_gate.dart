import 'package:flutter/material.dart';

import '../l10n/app_strings.dart';

/// Guards secret content: first shows "Pass the phone to: X"; the secret is
/// only built after X confirms with a tap.
///
/// Give each player's gate a distinct [Key] so the revealed state resets when
/// the phone moves on to the next player.
class PassPhoneGate extends StatefulWidget {
  const PassPhoneGate({
    super.key,
    required this.playerName,
    required this.secretBuilder,
    this.progress,
  });

  final String playerName;

  /// Builds the secret content once the player confirmed.
  final WidgetBuilder secretBuilder;

  /// Optional progress text, for example "2 / 5".
  final String? progress;

  @override
  State<PassPhoneGate> createState() => _PassPhoneGateState();
}

class _PassPhoneGateState extends State<PassPhoneGate> {
  bool _revealed = false;

  @override
  Widget build(BuildContext context) {
    if (_revealed) return widget.secretBuilder(context);

    final s = AppStrings.of(context);
    final theme = Theme.of(context);
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (widget.progress != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child:
                    Text(widget.progress!, style: theme.textTheme.labelLarge),
              ),
            Icon(Icons.phone_iphone,
                size: 64, color: theme.colorScheme.primary),
            const SizedBox(height: 16),
            Text(s.passPhoneTo,
                style: theme.textTheme.titleLarge, textAlign: TextAlign.center),
            const SizedBox(height: 8),
            Text(
              widget.playerName,
              style: theme.textTheme.displaySmall
                  ?.copyWith(fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            Text(
              s.onlyPlayerMayLook(widget.playerName),
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium,
            ),
            const SizedBox(height: 32),
            FilledButton.icon(
              onPressed: () => setState(() => _revealed = true),
              icon: const Icon(Icons.visibility),
              label: Text(s.iAmPlayer(widget.playerName)),
            ),
          ],
        ),
      ),
    );
  }
}
