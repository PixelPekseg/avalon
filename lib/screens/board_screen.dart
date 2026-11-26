import 'package:flutter/material.dart';

import '../l10n/app_strings.dart';
import '../models/game.dart';
import '../theme/app_theme.dart';
import '../widgets/app_scope.dart';
import '../widgets/design.dart';
import '../widgets/game_scaffold.dart';
import '../widgets/history_view.dart';
import '../widgets/mission_track.dart';
import '../widgets/rejection_counter.dart';

/// The public board everyone may look at between steps.
class BoardScreen extends StatelessWidget {
  const BoardScreen({super.key, required this.game});

  final Game game;

  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(context);
    final state = game.state;
    final leader = state.currentLeader;
    final next = state.nextLeader;

    return GameScaffold(
      title: s.boardTitle,
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
        children: [
          MissionTrack(state: state),
          const SizedBox(height: 18),
          RejectionCounter(count: state.rejectionCount),
          const SuitDivider(),
          Text(caps(s.leaderTitle), style: AppText.kicker()),
          Text.rich(
            TextSpan(children: [
              const TextSpan(
                text: '${Suits.crown}  ',
                style: TextStyle(fontSize: 24, color: AppColors.crimson),
              ),
              TextSpan(
                text: caps(state.playerNames[leader]),
                style: AppText.display(34, weight: 600, spacing: 2),
              ),
            ]),
          ),
          const SizedBox(height: 14),
          Text(caps(s.leaderOrder), style: AppText.kicker()),
          const SizedBox(height: 6),
          Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            runSpacing: 4,
            children: [
              for (var i = 0; i < state.leaderOrder.length; i++) ...[
                if (i > 0)
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 6),
                    child: Text(Suits.diamond,
                        style: TextStyle(
                            fontSize: 9, color: AppColors.lineStrong)),
                  ),
                _LeaderName(
                  name: state.playerNames[state.leaderOrder[i]],
                  isCurrent: state.leaderOrder[i] == leader,
                  isNext: state.leaderOrder[i] == next,
                  nextTag: s.nextLeaderTag,
                ),
              ],
            ],
          ),
          const SizedBox(height: 12),
          ExpansionTile(
            tilePadding: EdgeInsets.zero,
            title: Text(caps(s.history),
                style: AppText.kicker(color: AppColors.steel)),
            children: [HistoryView(state: state)],
          ),
        ],
      ),
      bottom: SlantButton(
        label: s.proposeTeam,
        icon: Icons.group_add,
        onPressed: () =>
            AppScope.read(context).act((g) => g.startTeamSelection()),
      ),
    );
  }
}

class _LeaderName extends StatelessWidget {
  const _LeaderName({
    required this.name,
    required this.isCurrent,
    required this.isNext,
    required this.nextTag,
  });

  final String name;
  final bool isCurrent;
  final bool isNext;
  final String nextTag;

  @override
  Widget build(BuildContext context) {
    final style = AppText.display(
      15,
      spacing: 1,
      color: isCurrent
          ? Colors.white
          : isNext
              ? AppColors.steelLight
              : AppColors.muted,
    );
    return Container(
      padding: const EdgeInsets.only(bottom: 2),
      decoration: isCurrent
          ? const BoxDecoration(
              border: Border(
                  bottom: BorderSide(color: AppColors.crimson, width: 2)))
          : null,
      child: Text(isNext ? '$name ($nextTag)' : name, style: style),
    );
  }
}
