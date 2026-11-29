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
          const SizedBox(height: 12),
          // What to do next, in plain words.
          Container(
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
            decoration: const BoxDecoration(
              color: Color(0x14C3142F),
              border: Border(
                left: BorderSide(color: AppColors.crimson, width: 3),
              ),
            ),
            child: Text(
              s.boardInstruction(
                game.requiredTeamSize,
                state.playerNames[leader],
                s.proposeTeam,
              ),
              style: AppText.body(17, color: AppColors.text),
            ),
          ),
          const SizedBox(height: 16),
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
        onPressed: () =>
            AppScope.read(context).act((g) => g.startTeamSelection()),
      ),
    );
  }
}
