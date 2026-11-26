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

class _AssassinationScreenState extends State<AssassinationScreen> {
  int? _target;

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
    if (confirmed == true && mounted) {
      await AppScope.read(context).act((g) => g.assassinate(target));
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(context);
    final state = widget.game.state;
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
        icon: Icons.gps_fixed,
        onPressed: _target == null ? null : _confirm,
      ),
    );
  }
}
