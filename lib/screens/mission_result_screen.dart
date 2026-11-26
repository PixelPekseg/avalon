import 'package:flutter/material.dart';

import '../l10n/app_strings.dart';
import '../models/game.dart';
import '../theme/app_theme.dart';
import '../widgets/app_scope.dart';
import '../widgets/design.dart';
import '../widgets/game_scaffold.dart';
import '../widgets/mission_track.dart';

/// Shows only how many success and fail cards were played, never by whom.
class MissionResultScreen extends StatelessWidget {
  const MissionResultScreen({super.key, required this.game});

  final Game game;

  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(context);
    final result = game.lastMission!;

    return GameScaffold(
      title: s.missionResultTitle,
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
        children: [
          Kicker(s.missionTitle(result.missionIndex + 1)),
          const SizedBox(height: 22),
          // Successes first, then fails: the order reveals nothing.
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 8,
            runSpacing: 8,
            children: [
              for (var i = 0; i < result.successCount; i++)
                const SuitGem(
                    label: Suits.spade, style: GemStyle.success, size: 70),
              for (var i = 0; i < result.failCount; i++)
                const SuitGem(
                    label: Suits.heart, style: GemStyle.outlinedFail, size: 70),
            ],
          ),
          const SizedBox(height: 24),
          Text(
            caps(result.succeeded ? s.missionSucceeded : s.missionFailed),
            textAlign: TextAlign.center,
            style: AppText.display(
              28,
              weight: 600,
              spacing: 2,
              color: result.succeeded ? AppColors.text : AppColors.crimson,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            s.resultSummary(result.successCount, result.failCount),
            textAlign: TextAlign.center,
            style: AppText.display(16, color: AppColors.steel, spacing: 2),
          ),
          const SuitDivider(padding: EdgeInsets.symmetric(vertical: 22)),
          MissionTrack(state: game.state),
        ],
      ),
      bottom: SlantButton(
        label: s.next,
        icon: Icons.arrow_forward,
        onPressed: () =>
            AppScope.read(context).act((g) => g.continueAfterMission()),
      ),
    );
  }
}
