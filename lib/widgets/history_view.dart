import 'package:flutter/material.dart';

import '../l10n/app_strings.dart';
import '../models/game_state.dart';
import '../models/role.dart';
import 'role_info_button.dart';

/// Every proposed team and every mission result, grouped by mission.
class HistoryView extends StatelessWidget {
  const HistoryView({super.key, required this.state});

  final GameState state;

  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(context);
    final theme = Theme.of(context);
    if (state.proposals.isEmpty) {
      return Padding(
        padding: const EdgeInsets.all(16),
        child: Text(s.noHistory),
      );
    }

    String namesOf(List<int> players) =>
        players.map((p) => state.playerNames[p]).join(', ');

    final missionIndices = state.proposals.map((p) => p.missionIndex).toSet();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final m in missionIndices) ...[
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
            child:
                Text(s.missionTitle(m + 1), style: theme.textTheme.titleSmall),
          ),
          for (final p in state.proposals.where((p) => p.missionIndex == m))
            ListTile(
              dense: true,
              leading: Icon(
                p.approved ? Icons.thumb_up : Icons.thumb_down,
                color: p.approved
                    ? theme.colorScheme.primary
                    : theme.colorScheme.outline,
              ),
              title: Text(namesOf(p.team)),
              subtitle: Text(
                '${s.leaderLabel(state.playerNames[p.leader])} · '
                '${p.approved ? s.approvedTag : s.rejectedTag}',
              ),
            ),
          if (m < state.missions.length)
            _MissionResultTile(result: state.missions[m]),
        ],
      ],
    );
  }
}

class _MissionResultTile extends StatelessWidget {
  const _MissionResultTile({required this.result});

  final MissionResult result;

  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(context);
    final team = result.succeeded ? Team.good : Team.evil;
    return ListTile(
      dense: true,
      leading: Icon(
        result.succeeded ? Icons.check_circle : Icons.cancel,
        color: teamColor(context, team),
      ),
      title: Text(result.succeeded ? s.missionSucceeded : s.missionFailed),
      subtitle: Text(s.resultSummary(result.successCount, result.failCount)),
    );
  }
}
