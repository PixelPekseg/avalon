import 'package:flutter/material.dart';

import '../l10n/app_strings.dart';
import '../models/game.dart';
import '../widgets/app_scope.dart';
import '../widgets/game_scaffold.dart';

/// The leader picks exactly as many players as the mission needs.
class TeamSelectionScreen extends StatefulWidget {
  const TeamSelectionScreen({super.key, required this.game});

  final Game game;

  @override
  State<TeamSelectionScreen> createState() => _TeamSelectionScreenState();
}

class _TeamSelectionScreenState extends State<TeamSelectionScreen> {
  final Set<int> _selected = {};

  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(context);
    final theme = Theme.of(context);
    final state = widget.game.state;
    final required = widget.game.requiredTeamSize;
    final leaderName = state.playerNames[state.currentLeader];
    final ready = _selected.length == required;

    return GameScaffold(
      title: s.missionTitle(state.currentMissionIndex + 1),
      body: ListView(
        padding: const EdgeInsets.symmetric(vertical: 16),
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Text(
              s.chooseTeam(leaderName, required),
              style: theme.textTheme.titleLarge,
              textAlign: TextAlign.center,
            ),
          ),
          if (widget.game.requiredFails > 1)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(s.twoFailsNeeded, textAlign: TextAlign.center),
            ),
          const SizedBox(height: 8),
          for (var i = 0; i < state.playerCount; i++)
            CheckboxListTile(
              title: Text(state.playerNames[i]),
              secondary: i == state.currentLeader
                  ? const Icon(Icons.star)
                  : const SizedBox(width: 24),
              value: _selected.contains(i),
              onChanged: (checked) => setState(() {
                if (checked == true) {
                  if (_selected.length < required) _selected.add(i);
                } else {
                  _selected.remove(i);
                }
              }),
            ),
        ],
      ),
      bottom: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(s.selectedCount(_selected.length, required),
              textAlign: TextAlign.center),
          const SizedBox(height: 8),
          FilledButton.icon(
            onPressed: ready
                ? () => AppScope.read(context)
                    .act((g) => g.proposeTeam(_selected.toList()))
                : null,
            icon: const Icon(Icons.how_to_vote),
            label: Text(s.toVote),
          ),
        ],
      ),
    );
  }
}
