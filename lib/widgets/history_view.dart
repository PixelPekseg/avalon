import 'package:flutter/material.dart';

import '../l10n/app_strings.dart';
import '../models/game_state.dart';
import '../theme/app_theme.dart';
import 'design.dart';

/// Every proposed team and every mission result, grouped by mission.
class HistoryView extends StatelessWidget {
  const HistoryView({super.key, required this.state});

  final GameState state;

  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(context);
    if (state.proposals.isEmpty) {
      return Padding(
        padding: const EdgeInsets.all(16),
        child: Text(s.noHistory,
            style: AppText.body(15, color: AppColors.muted, italic: true)),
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
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 4),
            child: Text(
              caps(s.missionTitle(m + 1)),
              style: AppText.kicker(color: AppColors.steel),
            ),
          ),
          for (final p in state.proposals.where((p) => p.missionIndex == m))
            ListTile(
              dense: true,
              leading: Text(
                Suits.diamond,
                style: TextStyle(
                  fontSize: 16,
                  color: p.approved ? AppColors.steelLight : AppColors.muted,
                ),
              ),
              title: Text(namesOf(p.team)),
              subtitle: Text(
                '${s.leaderLabel(state.playerNames[p.leader])} · '
                '${p.approved ? s.approvedTag : s.rejectedTag}',
              ),
            ),
          if (m < state.missions.length) _resultTile(s, state.missions[m]),
        ],
      ],
    );
  }

  Widget _resultTile(AppStrings s, MissionResult result) {
    final color = result.succeeded ? AppColors.steelLight : AppColors.crimson;
    return ListTile(
      dense: true,
      leading: Text(
        result.succeeded ? Suits.spade : Suits.heart,
        style: TextStyle(fontSize: 18, color: color),
      ),
      title: Text(
        result.succeeded ? s.missionSucceeded : s.missionFailed,
        style: AppText.display(16, color: color, spacing: 1),
      ),
      subtitle: Text(s.resultSummary(result.successCount, result.failCount)),
    );
  }
}
