import 'package:flutter/material.dart';

import '../l10n/app_strings.dart';
import '../models/game.dart';
import '../models/role.dart';
import '../widgets/app_scope.dart';
import '../widgets/game_scaffold.dart';
import '../widgets/role_info_button.dart';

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
        title: Text(s.assassinationTitle),
        content: Text(s.confirmAssassination(name)),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(s.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(s.assassinate),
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
    final theme = Theme.of(context);
    final state = widget.game.state;
    final assassin = widget.game.assassin;
    final evilColor = teamColor(context, Team.evil);
    final evilPlayers = [
      for (var i = 0; i < state.playerCount; i++)
        if (state.roles[i].isEvil) i,
    ];

    return GameScaffold(
      title: s.assassinationTitle,
      body: ListView(
        padding: const EdgeInsets.symmetric(vertical: 16),
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Text(s.assassinationIntro,
                style: theme.textTheme.bodyLarge, textAlign: TextAlign.center),
          ),
          const SizedBox(height: 16),
          Text(s.evilPlayersAre,
              style: theme.textTheme.titleMedium, textAlign: TextAlign.center),
          const SizedBox(height: 4),
          for (final p in evilPlayers)
            Text(
              '${state.playerNames[p]} – ${s.roleName(state.roles[p])}',
              style: theme.textTheme.titleLarge?.copyWith(color: evilColor),
              textAlign: TextAlign.center,
            ),
          const Divider(height: 32),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Text(
              s.assassinChooses(state.playerNames[assassin]),
              style: theme.textTheme.titleMedium,
              textAlign: TextAlign.center,
            ),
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
      bottom: FilledButton.icon(
        style: FilledButton.styleFrom(backgroundColor: evilColor),
        onPressed: _target == null ? null : _confirm,
        icon: const Icon(Icons.gps_fixed),
        label: Text(s.assassinate),
      ),
    );
  }
}
