import 'package:flutter/material.dart';

import '../l10n/app_strings.dart';
import '../models/game_state.dart';
import '../models/rules.dart';
import '../theme/app_theme.dart';
import 'design.dart';

const _roman = ['I', 'II', 'III', 'IV', 'V'];

/// The five missions as diamonds: team size, result and the 2-fail marker.
class MissionTrack extends StatelessWidget {
  const MissionTrack({super.key, required this.state});

  final GameState state;

  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(context);
    final sizes = missionSizesFor(state.playerCount);

    return Semantics(
      label: s.boardTitle,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (var i = 0; i < missionCount; i++)
            Expanded(child: _mission(i, sizes[i])),
        ],
      ),
    );
  }

  Widget _mission(int i, int size) {
    final MissionResult? result =
        i < state.missions.length ? state.missions[i] : null;
    final isCurrent =
        i == state.currentMissionIndex && state.phase != GamePhase.gameOver;
    final twoFails = failsRequired(state.playerCount, i) > 1;

    final GemStyle style;
    final String label;
    if (result != null) {
      style = result.succeeded ? GemStyle.success : GemStyle.fail;
      label = result.succeeded ? Suits.spade : Suits.heart;
    } else {
      style = isCurrent ? GemStyle.current : GemStyle.neutral;
      label = '$size';
    }

    return Column(
      children: [
        SuitGem(label: label, style: style, size: 54),
        const SizedBox(height: 6),
        Text(
          twoFails ? '${_roman[i]} · 2${Suits.heart}' : _roman[i],
          style: AppText.display(
            10,
            color: twoFails ? AppColors.crimson : AppColors.muted,
            spacing: 2,
          ),
        ),
      ],
    );
  }
}
