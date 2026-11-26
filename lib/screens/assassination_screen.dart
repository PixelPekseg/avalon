import 'package:flutter/material.dart';

import '../l10n/app_strings.dart';
import '../models/game.dart';
import '../theme/app_theme.dart';
import '../widgets/app_scope.dart';
import '../widgets/design.dart';
import '../widgets/game_scaffold.dart';

/// Evil reveals itself and the Assassin names who they think Merlin is.
class AssassinationScreen extends StatefulWidget {
  const AssassinationScreen({super.key, required this.game});

  final Game game;

  @override
  State<AssassinationScreen> createState() => _AssassinationScreenState();
}

class _AssassinationScreenState extends State<AssassinationScreen>
    with SingleTickerProviderStateMixin {
  /// How long the result is held back after the Assassin named someone.
  static const suspense = Duration(milliseconds: 3200);

  int? _target;

  /// Set once the Assassin confirmed; the screen then only shows the target.
  int? _struck;

  late final AnimationController _pulse = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  );

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  Future<void> _confirm() async {
    final s = AppStrings.of(context);
    final target = _target!;
    final name = widget.game.state.playerNames[target];
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(caps(s.assassinationTitle)),
        content: Text(s.confirmAssassination(name)),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(caps(s.cancel)),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(caps(s.assassinate)),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    setState(() => _struck = target);
    _pulse.repeat(reverse: true);
    await Future<void>.delayed(suspense);
    // The screen is gone if the players left or undid in the meantime.
    if (!mounted) return;
    await AppScope.read(context).act((g) => g.assassinate(target));
  }

  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(context);
    final state = widget.game.state;
    if (_struck != null) {
      return GameScaffold(
        title: s.assassinationTitle,
        body: _Suspense(name: state.playerNames[_struck!], pulse: _pulse),
      );
    }
    final assassin = widget.game.assassin;
    final evilPlayers = [
      for (var i = 0; i < state.playerCount; i++)
        if (state.roles[i].isEvil) i,
    ];

    return GameScaffold(
      title: s.assassinationTitle,
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
        children: [
          Text(
            s.assassinationIntro,
            textAlign: TextAlign.center,
            style: AppText.body(16, color: AppColors.steelLight),
          ),
          const SizedBox(height: 16),
          FramedPanel(
            suit: Suits.heart,
            evil: true,
            child: Column(
              children: [
                Kicker(s.evilPlayersAre, color: AppColors.crimson),
                const SizedBox(height: 8),
                for (final p in evilPlayers)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 2),
                    child: Text(
                      '${caps(state.playerNames[p])}  ·  ${s.roleName(state.roles[p])}',
                      textAlign: TextAlign.center,
                      style: AppText.display(17,
                          color: AppColors.crimsonSoft, spacing: 1),
                    ),
                  ),
              ],
            ),
          ),
          const SuitDivider(),
          Text(
            s.assassinChooses(state.playerNames[assassin]),
            textAlign: TextAlign.center,
            style: AppText.display(18, spacing: 1),
          ),
          const SizedBox(height: 8),
          RadioGroup<int>(
            groupValue: _target,
            onChanged: (v) => setState(() => _target = v),
            child: Column(
              children: [
                for (var i = 0; i < state.playerCount; i++)
                  if (i != assassin)
                    RadioListTile<int>(
                      value: i,
                      title: Text(state.playerNames[i]),
                    ),
              ],
            ),
          ),
        ],
      ),
      bottom: SlantButton(
        label: s.assassinate,
        onPressed: _target == null ? null : _confirm,
      ),
    );
  }
}

/// Holds the result back: only the named player and a beating red diamond.
class _Suspense extends StatelessWidget {
  const _Suspense({required this.name, required this.pulse});

  final String name;
  final Animation<double> pulse;

  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(context);
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 1400),
      curve: Curves.easeOut,
      builder: (context, t, _) => Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Opacity(
                opacity: t,
                child: Kicker(s.assassinTargetKicker, color: AppColors.crimson),
              ),
              const SizedBox(height: 10),
              Transform.scale(
                scale: 1.25 - 0.25 * t,
                child: Opacity(
                  opacity: t,
                  child: Text(
                    caps(name),
                    textAlign: TextAlign.center,
                    style: AppText.display(42, weight: 600, spacing: 3),
                  ),
                ),
              ),
              const SizedBox(height: 36),
              AnimatedBuilder(
                animation: pulse,
                builder: (context, _) {
                  final p = Curves.easeInOut.transform(pulse.value);
                  return Transform.scale(
                    scale: 0.9 + 0.2 * p,
                    child: Text(
                      Suits.diamond,
                      style: TextStyle(
                        fontSize: 64,
                        height: 1,
                        color: AppColors.crimson,
                        shadows: [
                          Shadow(
                            color: AppColors.crimson
                                .withValues(alpha: 0.3 + 0.5 * p),
                            blurRadius: 12 + 24 * p,
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
              const SizedBox(height: 36),
              Opacity(
                opacity: const Interval(0.5, 1).transform(t),
                child: Text(
                  s.isThisMerlin,
                  textAlign: TextAlign.center,
                  style: AppText.body(22,
                      color: AppColors.steelLight, italic: true),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
