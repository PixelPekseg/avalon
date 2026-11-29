import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../models/role.dart';
import '../theme/app_theme.dart';

/// Card suit glyphs. The variation selector forces text (not emoji) rendering.
abstract final class Suits {
  static const spade = '♠︎';
  static const heart = '♥︎';
  static const club = '♣︎';
  static const diamond = '♦︎';
  static const crown = '♛';

  /// Good roles use black suits, evil roles red suits.
  static String forRole(Role role) => switch (role) {
        Role.merlin => spade,
        Role.percival => club,
        Role.loyalServant => spade,
        Role.assassin => diamond,
        Role.morgana => heart,
        Role.mordred => heart,
        Role.oberon => diamond,
        Role.minion => diamond,
      };

  static String forTeam(Team team) => team == Team.good ? spade : heart;
}

Color teamColor(Team team) =>
    team == Team.good ? AppColors.steelLight : AppColors.crimson;

/// Dark background with a red glow at the top and faint diagonal brushing.
class AppBackground extends StatelessWidget {
  const AppBackground({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: AppColors.background,
      child: CustomPaint(
        painter: const _StripesPainter(),
        child: DecoratedBox(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              stops: [0, 0.28],
              colors: [Color(0x29C3142F), Color(0x00C3142F)],
            ),
          ),
          child: child,
        ),
      ),
    );
  }
}

class _StripesPainter extends CustomPainter {
  const _StripesPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0x05FFFFFF)
      ..strokeWidth = 2;
    const gap = 11.0;
    for (var x = -size.height; x < size.width; x += gap) {
      canvas.drawLine(
          Offset(x, size.height), Offset(x + size.height, 0), paint);
    }
  }

  @override
  bool shouldRepaint(_StripesPainter oldDelegate) => false;
}

/// Screen title with a crimson bar on the left.
class ScreenTitle extends StatelessWidget {
  const ScreenTitle(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(width: 3, height: 18, color: AppColors.crimson),
        const SizedBox(width: 10),
        // Long titles shrink to fit next to the header buttons instead of
        // being cut off.
        Flexible(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              caps(text),
              maxLines: 1,
              style: AppText.display(15, spacing: 4),
            ),
          ),
        ),
      ],
    );
  }
}

/// Small spaced-out uppercase label.
class Kicker extends StatelessWidget {
  const Kicker(this.text, {super.key, this.color = AppColors.muted});

  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) => Text(
        caps(text),
        style: AppText.kicker(color: color),
        textAlign: TextAlign.center,
      );
}

/// Full-width button shaped like a slanted steel plate.
class SlantButton extends StatelessWidget {
  const SlantButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.primary = true,
    this.color,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool primary;

  /// Overrides the background of a primary button.
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null;
    final background = !enabled
        ? AppColors.steelDark.withValues(alpha: 0.5)
        : primary
            ? (color ?? AppColors.crimson)
            : AppColors.steelDark;
    final foreground = enabled ? Colors.white : AppColors.muted;

    return Semantics(
      button: true,
      enabled: enabled,
      child: ClipPath(
        clipper: const _SlantClipper(),
        child: Material(
          color: background,
          child: InkWell(
            onTap: onPressed,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 52),
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                child: Center(
                  widthFactor: 1,
                  child: Text(
                    caps(label),
                    textAlign: TextAlign.center,
                    style: AppText.display(15, color: foreground, spacing: 4),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SlantClipper extends CustomClipper<Path> {
  const _SlantClipper();

  @override
  Path getClip(Size size) {
    const slant = 10.0;
    return Path()
      ..moveTo(slant, 0)
      ..lineTo(size.width, 0)
      ..lineTo(size.width - slant, size.height)
      ..lineTo(0, size.height)
      ..close();
  }

  @override
  bool shouldReclip(_SlantClipper oldClipper) => false;
}

/// Thin rule with the four suits in the middle: —— ♠ ♥ ♣ ♦ ——
class SuitDivider extends StatelessWidget {
  const SuitDivider(
      {super.key, this.padding = const EdgeInsets.symmetric(vertical: 14)});

  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    Widget line(bool leftToRight) => Expanded(
          child: Container(
            height: 1,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: leftToRight
                    ? const [Colors.transparent, AppColors.lineStrong]
                    : const [AppColors.lineStrong, Colors.transparent],
              ),
            ),
          ),
        );
    const style = TextStyle(fontSize: 12, color: AppColors.steel);
    const red = TextStyle(fontSize: 12, color: AppColors.crimson);
    return Padding(
      padding: padding,
      child: Row(
        children: [
          line(true),
          const SizedBox(width: 10),
          const Text.rich(TextSpan(children: [
            TextSpan(text: '${Suits.spade}  ', style: style),
            TextSpan(text: '${Suits.heart}  ', style: red),
            TextSpan(text: '${Suits.club}  ', style: style),
            TextSpan(text: Suits.diamond, style: red),
          ])),
          const SizedBox(width: 10),
          line(false),
        ],
      ),
    );
  }
}

/// Panel with an engraved double frame and suit glyphs in the corners.
class FramedPanel extends StatelessWidget {
  const FramedPanel({
    super.key,
    required this.child,
    this.suit,
    this.evil = false,
    this.allCorners = true,
    this.highlighted = false,
    this.padding = const EdgeInsets.fromLTRB(20, 28, 20, 28),
  });

  final Widget child;
  final String? suit;
  final bool evil;
  final bool allCorners;
  final bool highlighted;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    final accent = evil ? AppColors.crimson : AppColors.steel;
    final outer =
        evil ? AppColors.crimson.withValues(alpha: 0.55) : AppColors.line;
    final inner = evil
        ? AppColors.crimson.withValues(alpha: 0.25)
        : const Color(0xFF23262B);
    final cornerStyle = TextStyle(fontSize: 13, color: accent, height: 1);

    Widget corner(Alignment alignment, {bool flipped = false}) =>
        Positioned.fill(
          child: Padding(
            padding: const EdgeInsets.all(11),
            child: Align(
              alignment: alignment,
              child: Transform.rotate(
                angle: flipped ? math.pi : 0,
                child: Text(suit!, style: cornerStyle),
              ),
            ),
          ),
        );

    return Container(
      decoration: BoxDecoration(
        color: AppColors.panel,
        border: Border.all(
          color: highlighted ? AppColors.crimson : outer,
          width: highlighted ? 2 : 1,
        ),
        boxShadow: highlighted
            ? [
                BoxShadow(
                  color: AppColors.crimson.withValues(alpha: 0.35),
                  blurRadius: 30,
                  offset: const Offset(0, 10),
                ),
              ]
            : null,
      ),
      child: Stack(
        children: [
          Positioned.fill(
            child: Padding(
              padding: const EdgeInsets.all(6),
              child: DecoratedBox(
                decoration: BoxDecoration(border: Border.all(color: inner)),
              ),
            ),
          ),
          if (suit != null) ...[
            corner(Alignment.topLeft),
            if (allCorners) corner(Alignment.topRight),
            if (allCorners) corner(Alignment.bottomLeft, flipped: true),
            corner(Alignment.bottomRight, flipped: true),
          ],
          // Own Material so list tiles inside keep their ink effects.
          Material(
            type: MaterialType.transparency,
            child: Padding(padding: padding, child: child),
          ),
        ],
      ),
    );
  }
}

/// Box covered with the crimson lattice known from card backs.
class LatticeBox extends StatelessWidget {
  const LatticeBox({super.key, required this.child, this.height});

  final Widget child;
  final double? height;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      decoration: BoxDecoration(
        color: const Color(0xFF0E0E10),
        border: Border.all(color: AppColors.line),
      ),
      child: CustomPaint(
        painter: const _LatticePainter(),
        child: Padding(
          padding: const EdgeInsets.all(6),
          child: DecoratedBox(
            decoration: BoxDecoration(
              border:
                  Border.all(color: AppColors.crimson.withValues(alpha: 0.3)),
            ),
            child: Center(child: child),
          ),
        ),
      ),
    );
  }
}

class _LatticePainter extends CustomPainter {
  const _LatticePainter();

  @override
  void paint(Canvas canvas, Size size) {
    canvas.clipRect(Offset.zero & size);
    final paint = Paint()
      ..color = AppColors.crimson.withValues(alpha: 0.22)
      ..strokeWidth = 1;
    const gap = 12.0;
    final span = size.width + size.height;
    for (var d = -span; d < span; d += gap) {
      canvas.drawLine(
          Offset(d, 0), Offset(d + size.height, size.height), paint);
      canvas.drawLine(
          Offset(d, size.height), Offset(d + size.height, 0), paint);
    }
  }

  @override
  bool shouldRepaint(_LatticePainter oldDelegate) => false;
}

enum GemStyle { neutral, current, success, fail, outlinedFail }

/// A diamond-shaped tile with a symbol or number in it.
class SuitGem extends StatelessWidget {
  const SuitGem({
    super.key,
    required this.label,
    this.style = GemStyle.neutral,
    this.size = 40,
  });

  final String label;
  final GemStyle style;
  final double size;

  @override
  Widget build(BuildContext context) {
    final (Color fill, Color border, Color text, double borderWidth) =
        switch (style) {
      GemStyle.neutral => (
          AppColors.panel,
          AppColors.lineStrong,
          AppColors.steel,
          1.0
        ),
      GemStyle.current => (AppColors.panel, Colors.white, Colors.white, 2.0),
      GemStyle.success => (
          AppColors.steelLight,
          AppColors.steelLight,
          const Color(0xFF111111),
          1.0
        ),
      GemStyle.fail => (
          AppColors.crimson,
          AppColors.crimson,
          Colors.white,
          1.0
        ),
      GemStyle.outlinedFail => (
          AppColors.crimson.withValues(alpha: 0.15),
          AppColors.crimson,
          AppColors.crimson,
          1.0
        ),
    };
    // The rotated square's diagonal equals [size], so it fits its box.
    final side = size / math.sqrt2;
    return SizedBox.square(
      dimension: size,
      child: Center(
        child: Transform.rotate(
          angle: math.pi / 4,
          child: Container(
            width: side,
            height: side,
            decoration: BoxDecoration(
              color: fill,
              border: Border.all(color: border, width: borderWidth),
            ),
            alignment: Alignment.center,
            child: Transform.rotate(
              angle: -math.pi / 4,
              child: Text(
                label,
                style: AppText.display(size * 0.38, color: text, spacing: 0),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Bordered name tag, crimson for evil players and steel otherwise.
class NameTag extends StatelessWidget {
  const NameTag(this.name, {super.key, this.evil = false, this.large = false});

  final String name;
  final bool evil;

  /// Bigger tag for names a player must not miss (e.g. their secret info).
  final bool large;

  @override
  Widget build(BuildContext context) {
    final color = evil ? AppColors.crimson : AppColors.steel;
    return Container(
      padding: large
          ? const EdgeInsets.symmetric(horizontal: 18, vertical: 10)
          : const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: large ? 0.2 : 0.12),
        border: Border.all(color: color, width: large ? 1.5 : 1),
      ),
      child: Text(
        name,
        style: AppText.display(
          large ? 22 : 16,
          weight: large ? 600 : 400,
          color: evil ? AppColors.crimsonSoft : AppColors.steelLight,
          spacing: 1,
        ),
      ),
    );
  }
}
