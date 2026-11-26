import 'package:flutter/material.dart';

import '../l10n/app_strings.dart';
import '../models/game_state.dart';
import '../models/role.dart';
import '../models/rules.dart';
import 'role_info_button.dart';

/// The five missions as circles: team size, result and the 2-fail marker.
class MissionTrack extends StatelessWidget {
  const MissionTrack({super.key, required this.state});

  final GameState state;

  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(context);
    final theme = Theme.of(context);
    final sizes = missionSizesFor(state.playerCount);

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var i = 0; i < missionCount; i++)
          Expanded(
            child: _MissionCircle(
              label: s.missionNumber(i + 1),
              size: s.teamSizeShort(sizes[i]),
              result: i < state.missions.length ? state.missions[i] : null,
              isCurrent: i == state.currentMissionIndex &&
                  state.phase != GamePhase.gameOver,
              note: failsRequired(state.playerCount, i) > 1
                  ? s.twoFailsNeeded
                  : null,
              theme: theme,
            ),
          ),
      ],
    );
  }
}

class _MissionCircle extends StatelessWidget {
  const _MissionCircle({
    required this.label,
    required this.size,
    required this.result,
    required this.isCurrent,
    required this.note,
    required this.theme,
  });

  final String label;
  final String size;
  final MissionResult? result;
  final bool isCurrent;
  final String? note;
  final ThemeData theme;

  @override
  Widget build(BuildContext context) {
    final scheme = theme.colorScheme;
    final result = this.result;
    final Color fill;
    final Color foreground;
    if (result == null) {
      fill = scheme.surfaceContainerHighest;
      foreground = scheme.onSurface;
    } else {
      fill = teamColor(context, result.succeeded ? Team.good : Team.evil);
      foreground = result.succeeded ? scheme.onPrimary : scheme.onError;
    }

    return Column(
      children: [
        Text(label, style: theme.textTheme.labelMedium),
        const SizedBox(height: 4),
        AspectRatio(
          aspectRatio: 1,
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 4),
            decoration: BoxDecoration(
              color: fill,
              shape: BoxShape.circle,
              border: Border.all(
                color: isCurrent ? scheme.primary : Colors.transparent,
                width: 3,
              ),
            ),
            alignment: Alignment.center,
            child: result == null
                ? Text(size,
                    style: theme.textTheme.titleMedium
                        ?.copyWith(color: foreground))
                : Icon(result.succeeded ? Icons.check : Icons.close,
                    color: foreground),
          ),
        ),
        if (note != null)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(
              note!,
              style: theme.textTheme.labelSmall,
              textAlign: TextAlign.center,
            ),
          ),
      ],
    );
  }
}
