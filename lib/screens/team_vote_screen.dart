import 'package:flutter/material.dart';

import '../l10n/app_strings.dart';
import '../models/game.dart';
import '../models/rules.dart';
import '../widgets/app_scope.dart';
import '../widgets/game_scaffold.dart';

/// The table votes live; the phone only records whether the team passed.
class TeamVoteScreen extends StatelessWidget {
  const TeamVoteScreen({super.key, required this.game});

  final Game game;

  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(context);
    final theme = Theme.of(context);
    final state = game.state;
    final lastChance = state.rejectionCount == maxRejections - 1;

    return GameScaffold(
      title: s.voteTitle,
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(s.voteInstructions,
              style: theme.textTheme.titleMedium, textAlign: TextAlign.center),
          const SizedBox(height: 24),
          Text(s.proposedTeam,
              style: theme.textTheme.labelLarge, textAlign: TextAlign.center),
          const SizedBox(height: 8),
          for (final p in state.currentTeam)
            Text(state.playerNames[p],
                style: theme.textTheme.headlineSmall,
                textAlign: TextAlign.center),
          const SizedBox(height: 8),
          Text(s.leaderLabel(state.playerNames[state.currentLeader]),
              textAlign: TextAlign.center),
          if (lastChance) ...[
            const SizedBox(height: 24),
            Text(
              s.lastChanceWarning,
              style: theme.textTheme.titleMedium
                  ?.copyWith(color: theme.colorScheme.error),
              textAlign: TextAlign.center,
            ),
          ],
        ],
      ),
      bottom: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          FilledButton.icon(
            onPressed: () =>
                AppScope.read(context).act((g) => g.recordVote(approved: true)),
            icon: const Icon(Icons.thumb_up),
            label: Text(s.teamApproved),
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: () => AppScope.read(context)
                .act((g) => g.recordVote(approved: false)),
            icon: const Icon(Icons.thumb_down),
            label: Text(s.teamRejected),
          ),
        ],
      ),
    );
  }
}
