import 'package:flutter/material.dart';

import '../l10n/app_strings.dart';
import '../theme/app_theme.dart';
import 'design.dart';

/// Builds the secret content. Calling [hide] turns the "card" back over to
/// the "Pass the phone to: X" screen without moving on.
typedef SecretBuilder = Widget Function(
    BuildContext context, VoidCallback hide);

/// Guards secret content: first shows "Pass the phone to: X" behind a lattice
/// veil; the secret is only built after X confirms with a tap.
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

  /// Builds the secret content once the player confirmed. It is responsible
  /// for its own buttons (for example "Hide" and "Pass on").
  final SecretBuilder secretBuilder;

  /// Optional progress text, for example "2 / 5".
  final String? progress;

  @override
  State<PassPhoneGate> createState() => _PassPhoneGateState();
}

class _PassPhoneGateState extends State<PassPhoneGate> {
  bool _revealed = false;

  @override
  Widget build(BuildContext context) {
    if (_revealed) {
      return widget.secretBuilder(
          context, () => setState(() => _revealed = false));
    }

    final s = AppStrings.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: LayoutBuilder(
            builder: (context, constraints) => SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              child: ConstrainedBox(
                constraints:
                    BoxConstraints(minHeight: constraints.maxHeight - 24),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (widget.progress != null)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: Text(
                          widget.progress!,
                          textAlign: TextAlign.center,
                          style: AppText.display(13, color: AppColors.steel),
                        ),
                      ),
                    Kicker(s.passPhoneTo),
                    const SizedBox(height: 4),
                    Text(
                      caps(widget.playerName),
                      textAlign: TextAlign.center,
                      style: AppText.display(40, weight: 600, spacing: 3),
                    ),
                    const SizedBox(height: 20),
                    const LatticeBox(
                      height: 220,
                      child: SuitGem(
                        label: Suits.spade,
                        style: GemStyle.outlinedFail,
                        size: 92,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      s.onlyPlayerMayLook(widget.playerName),
                      textAlign: TextAlign.center,
                      style: AppText.body(15,
                          color: AppColors.muted, italic: true),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
          child: SlantButton(
            label: s.iAmPlayer(widget.playerName),
            onPressed: () => setState(() => _revealed = true),
          ),
        ),
      ],
    );
  }
}
