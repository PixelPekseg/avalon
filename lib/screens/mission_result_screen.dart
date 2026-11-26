import 'package:flutter/material.dart';

import '../l10n/app_strings.dart';
import '../models/game.dart';
import '../models/role.dart';
import '../widgets/app_scope.dart';
import '../widgets/game_scaffold.dart';
import '../widgets/mission_track.dart';
import '../widgets/role_info_button.dart';

/// Shows only how many success and fail cards were played, never by whom.
class MissionResultScreen extends StatelessWidget {
  const MissionResultScreen({super.key, required this.game});

  final Game game;

  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(context);
    final theme = Theme.of(context);
    final result = game.lastMission!;
    final team = result.succeeded ? Team.good : Team.evil;
    final color = teamColor(context, team);

    return GameScaffold(
      title: s.missionResultTitle,
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          Text(s.missionTitle(result.missionIndex + 1),
              style: theme.textTheme.titleMedium, textAlign: TextAlign.center),
          const SizedBox(height: 24),
          // Cards are shown sorted, so their order reveals nothing.
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 8,
            runSpacing: 8,
            children: [
              for (var i = 0; i < result.successCount; i++)
                _CardIcon(
                    icon: Icons.check_circle,
                    color: teamColor(context, Team.good)),
              for (var i = 0; i < result.failCount; i++)
                _CardIcon(
                    icon: Icons.cancel, color: teamColor(context, Team.evil)),
            ],
          ),
          const SizedBox(height: 24),
          Text(s.resultSummary(result.successCount, result.failCount),
              style: theme.textTheme.titleLarge, textAlign: TextAlign.center),
          const SizedBox(height: 8),
          Text(
            result.succeeded ? s.missionSucceeded : s.missionFailed,
            style: theme.textTheme.headlineMedium
                ?.copyWith(color: color, fontWeight: FontWeight.bold),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 32),
          MissionTrack(state: game.state),
        ],
      ),
      bottom: FilledButton.icon(
        onPressed: () =>
            AppScope.read(context).act((g) => g.continueAfterMission()),
        icon: const Icon(Icons.arrow_forward),
        label: Text(s.next),
      ),
    );
  }
}

class _CardIcon extends StatelessWidget {
  const _CardIcon({required this.icon, required this.color});

  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
        width: 56,
        height: 80,
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.15),
          border: Border.all(color: color, width: 2),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(icon, color: color, size: 32),
      );
}
