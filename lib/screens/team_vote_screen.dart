import 'package:flutter/material.dart';

import '../l10n/app_strings.dart';
import '../models/game.dart';
import '../models/rules.dart';
import '../theme/app_theme.dart';
import '../widgets/app_scope.dart';
import '../widgets/dark_scaffold.dart';
import '../widgets/design.dart';
import '../widgets/game_scaffold.dart';

/// The table votes live; the phone only records whether the team passed.
class TeamVoteScreen extends StatelessWidget {
  const TeamVoteScreen({super.key, required this.game});

  final Game game;

  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(context);
    final state = game.state;
    final lastChance = state.rejectionCount == maxRejections - 1;

    return GameScaffold(
      title: s.voteTitle,
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
        children: [
          Text(
            s.voteInstructions,
            textAlign: TextAlign.center,
            style: AppText.body(16, color: AppColors.steelLight),
          ),
          const SizedBox(height: 20),
          FramedPanel(
            suit: Suits.spade,
            allCorners: false,
            child: Column(
              children: [
                Kicker(s.proposedTeam),
                const SizedBox(height: 10),
                for (final p in state.currentTeam)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 2),
                    child: Text(
                      caps(state.playerNames[p]),
                      textAlign: TextAlign.center,
                      style: AppText.display(24, weight: 600, spacing: 2),
                    ),
                  ),
                const SizedBox(height: 10),
                Text(
                  '${Suits.crown}  ${s.leaderLabel(state.playerNames[state.currentLeader])}',
                  style:
                      AppText.display(13, color: AppColors.steel, spacing: 1),
                ),
              ],
            ),
          ),
          if (lastChance) ...[
            const SizedBox(height: 18),
            Text(
              s.lastChanceWarning,
              textAlign: TextAlign.center,
              style: AppText.display(16, color: AppColors.crimson, spacing: 1),
            ),
          ],
        ],
      ),
      bottom: ButtonStack(
        children: [
          SlantButton(
            label: s.teamApproved,
            icon: Icons.thumb_up,
            onPressed: () =>
                AppScope.read(context).act((g) => g.recordVote(approved: true)),
          ),
          SlantButton(
            label: s.teamRejected,
            icon: Icons.thumb_down,
            primary: false,
            onPressed: () => AppScope.read(context)
                .act((g) => g.recordVote(approved: false)),
          ),
        ],
      ),
    );
  }
}
