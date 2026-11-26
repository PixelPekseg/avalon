import 'package:flutter/material.dart';

import '../l10n/app_strings.dart';
import '../models/game.dart';
import '../theme/app_theme.dart';
import '../widgets/app_scope.dart';
import '../widgets/dark_scaffold.dart';
import '../widgets/design.dart';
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

  void _toggle(int player, int required) => setState(() {
        if (_selected.contains(player)) {
          _selected.remove(player);
        } else if (_selected.length < required) {
          _selected.add(player);
        }
      });

  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(context);
    final state = widget.game.state;
    final required = widget.game.requiredTeamSize;
    final leaderName = state.playerNames[state.currentLeader];
    final ready = _selected.length == required;

    return GameScaffold(
      title: s.missionTitle(state.currentMissionIndex + 1),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
        children: [
          Text(
            s.chooseTeam(leaderName, required),
            textAlign: TextAlign.center,
            style: AppText.display(20, spacing: 1),
          ),
          if (widget.game.requiredFails > 1)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text(
                caps(s.twoFailsNeeded),
                textAlign: TextAlign.center,
                style:
                    AppText.display(12, color: AppColors.crimson, spacing: 3),
              ),
            ),
          const SizedBox(height: 16),
          for (var i = 0; i < state.playerCount; i++)
            _PlayerRow(
              name: state.playerNames[i],
              isLeader: i == state.currentLeader,
              selected: _selected.contains(i),
              onTap: () => _toggle(i, required),
            ),
        ],
      ),
      bottom: ButtonStack(
        header: Text(
          caps(s.selectedCount(_selected.length, required)),
          textAlign: TextAlign.center,
          style: AppText.display(13,
              color: ready ? AppColors.text : AppColors.steel, spacing: 3),
        ),
        children: [
          SlantButton(
            label: s.toVote,
            icon: Icons.how_to_vote,
            onPressed: ready
                ? () => AppScope.read(context)
                    .act((g) => g.proposeTeam(_selected.toList()))
                : null,
          ),
        ],
      ),
    );
  }
}

class _PlayerRow extends StatelessWidget {
  const _PlayerRow({
    required this.name,
    required this.isLeader,
    required this.selected,
    required this.onTap,
  });

  final String name;
  final bool isLeader;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Material(
        color: selected ? const Color(0xFF2A0D13) : AppColors.panel,
        shape: Border.all(
            color: selected ? AppColors.crimson : AppColors.line,
            width: selected ? 1.5 : 1),
        child: InkWell(
          onTap: onTap,
          child: Semantics(
            checked: selected,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              child: Row(
                children: [
                  SizedBox(
                    width: 26,
                    child: Text(
                      selected ? Suits.spade : '',
                      style: const TextStyle(
                          fontSize: 18, color: AppColors.crimson),
                    ),
                  ),
                  Expanded(
                    child: Text(name,
                        style: AppText.display(18,
                            color:
                                selected ? Colors.white : AppColors.steelLight,
                            spacing: 1)),
                  ),
                  if (isLeader)
                    const Text(Suits.crown,
                        style:
                            TextStyle(fontSize: 18, color: AppColors.crimson)),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
