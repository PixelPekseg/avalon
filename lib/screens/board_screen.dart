import 'package:flutter/material.dart';

import '../l10n/app_strings.dart';
import '../models/game.dart';
import '../models/rules.dart';
import '../widgets/app_scope.dart';
import '../widgets/game_scaffold.dart';
import '../widgets/history_view.dart';
import '../widgets/mission_track.dart';

/// The public board everyone may look at between steps.
class BoardScreen extends StatelessWidget {
  const BoardScreen({super.key, required this.game});

  final Game game;

  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(context);
    final theme = Theme.of(context);
    final state = game.state;
    final leader = state.currentLeader;
    final next = state.nextLeader;

    return GameScaffold(
      title: s.boardTitle,
      body: ListView(
        padding: const EdgeInsets.symmetric(vertical: 16),
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: MissionTrack(state: state),
          ),
          const SizedBox(height: 16),
          Center(
            child: Chip(
              avatar: Icon(Icons.thumb_down,
                  size: 18,
                  color: state.rejectionCount >= maxRejections - 1
                      ? theme.colorScheme.error
                      : null),
              label: Text(s.rejections(state.rejectionCount, maxRejections)),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            s.currentLeader(state.playerNames[leader]),
            style: theme.textTheme.headlineSmall,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Text(s.leaderOrder, style: theme.textTheme.titleMedium),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Wrap(
              spacing: 8,
              runSpacing: 4,
              children: [
                for (final p in state.leaderOrder)
                  Chip(
                    avatar:
                        p == leader ? const Icon(Icons.star, size: 18) : null,
                    label: Text(p == next
                        ? '${state.playerNames[p]} (${s.nextLeaderTag})'
                        : state.playerNames[p]),
                    backgroundColor:
                        p == leader ? theme.colorScheme.primaryContainer : null,
                  ),
              ],
            ),
          ),
          ExpansionTile(
            title: Text(s.history),
            children: [HistoryView(state: state)],
          ),
        ],
      ),
      bottom: FilledButton.icon(
        onPressed: () =>
            AppScope.read(context).act((g) => g.startTeamSelection()),
        icon: const Icon(Icons.group_add),
        label: Text(s.proposeTeam),
      ),
    );
  }
}
