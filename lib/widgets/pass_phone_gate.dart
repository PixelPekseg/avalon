import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../l10n/app_strings.dart';
import '../theme/app_theme.dart';
import 'design.dart';

/// Builds the buttons under the revealed card. Calling [hide] turns the card
/// back over without moving on to the next player.
typedef SecretButtonsBuilder = Widget Function(
    BuildContext context, VoidCallback hide);

/// Guards secret content behind a face-down card.
///
/// First it shows "Pass the phone to: X" with the card's veiled back. After X
/// confirms, only the card turns over in place to show [cardFace]; the header
/// stays put and the text below and the buttons cross-fade. The secret is
/// only built once X confirmed.
///
/// Give each player's gate a distinct [Key] so it resets when the phone moves
/// on to the next player.
class PassPhoneGate extends StatefulWidget {
  const PassPhoneGate({
    super.key,
    required this.playerName,
    required this.revealedKicker,
    required this.cardFace,
    required this.buttons,
    this.below,
    this.progress,
  });

  final String playerName;

  /// Replaces "Pass the phone to:" above the name once the card is turned.
  final String revealedKicker;

  /// The secret side of the card. It gets the card's full size.
  final WidgetBuilder cardFace;

  /// Optional secret details shown under the card once it is turned.
  final WidgetBuilder? below;

  /// The buttons shown once the card is turned.
  final SecretButtonsBuilder buttons;

  /// Optional progress text, for example "2 / 5".
  final String? progress;

  @override
  State<PassPhoneGate> createState() => _PassPhoneGateState();
}

class _PassPhoneGateState extends State<PassPhoneGate>
    with SingleTickerProviderStateMixin {
  /// 0 = the veiled back is up, 1 = the secret side is up.
  late final AnimationController _flip = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 650),
  );
  late final Animation<double> _turn =
      CurvedAnimation(parent: _flip, curve: Curves.easeInOutCubic);

  @override
  void dispose() {
    _flip.dispose();
    super.dispose();
  }

  void _reveal() => _flip.forward();

  void _hide() => _flip.reverse();

  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(context);

    return AnimatedBuilder(
      animation: _turn,
      builder: (context, _) {
        final t = _turn.value;
        final secretUp = t >= 0.5;
        // Text and buttons fade out during the first half of the turn and the
        // other side's fade in during the second half.
        final fade = secretUp ? (t - 0.5) * 2 : (0.5 - t) * 2;

        return IgnorePointer(
          ignoring: _flip.isAnimating,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final cardHeight = (constraints.maxHeight *
                            (widget.below == null ? 0.6 : 0.46))
                        .clamp(240.0, 420.0);
                    return SingleChildScrollView(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 20, vertical: 12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          if (widget.progress != null)
                            Padding(
                              padding: const EdgeInsets.only(bottom: 10),
                              child: Text(
                                widget.progress!,
                                textAlign: TextAlign.center,
                                style:
                                    AppText.display(13, color: AppColors.steel),
                              ),
                            ),
                          Opacity(
                            opacity: fade,
                            child: Kicker(secretUp
                                ? widget.revealedKicker
                                : s.passPhoneTo),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            caps(widget.playerName),
                            textAlign: TextAlign.center,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppText.display(36, weight: 600, spacing: 3),
                          ),
                          const SizedBox(height: 16),
                          // Keeps card proportions on wide, short screens.
                          Center(
                            child: SizedBox(
                              height: cardHeight,
                              width: math.min(
                                  constraints.maxWidth - 40, cardHeight * 0.9),
                              child: _TurningCard(
                                turn: t,
                                back: const LatticeBox(
                                  child: SuitGem(
                                    label: Suits.spade,
                                    style: GemStyle.outlinedFail,
                                    size: 92,
                                  ),
                                ),
                                face: secretUp
                                    ? widget.cardFace(context)
                                    : const SizedBox.shrink(),
                              ),
                            ),
                          ),
                          const SizedBox(height: 16),
                          Opacity(
                            opacity: fade,
                            child: secretUp
                                ? (widget.below?.call(context) ??
                                    const SizedBox.shrink())
                                : Text(
                                    s.onlyPlayerMayLook(widget.playerName),
                                    textAlign: TextAlign.center,
                                    style: AppText.body(15,
                                        color: AppColors.muted, italic: true),
                                  ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
                child: Opacity(
                  opacity: fade,
                  child: secretUp
                      ? widget.buttons(context, _hide)
                      : SlantButton(
                          label: s.iAmPlayer(widget.playerName),
                          onPressed: _reveal,
                        ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

/// A card turning around its vertical axis: [back] up at 0, [face] at 1.
class _TurningCard extends StatelessWidget {
  const _TurningCard({
    required this.turn,
    required this.back,
    required this.face,
  });

  final double turn;
  final Widget back;
  final Widget face;

  @override
  Widget build(BuildContext context) {
    final faceUp = turn >= 0.5;
    // Past half way the other side is shown, turned back so it reads right.
    final angle = faceUp ? (turn - 1) * math.pi : turn * math.pi;
    return Transform(
      alignment: Alignment.center,
      transform: Matrix4.identity()
        ..setEntry(3, 2, 0.0012)
        ..rotateY(angle),
      child: faceUp ? face : back,
    );
  }
}
