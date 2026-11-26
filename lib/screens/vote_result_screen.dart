import 'package:flutter/material.dart';

import '../l10n/app_strings.dart';
import '../models/game.dart';
import '../models/rules.dart';
import '../theme/app_theme.dart';
import '../widgets/app_scope.dart';
import '../widgets/design.dart';
import '../widgets/game_scaffold.dart';
import '../widgets/rejection_counter.dart';

class VoteResultScreen extends StatelessWidget {
  const VoteResultScreen({super.key, required this.game});

  final Game game;

  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(context);
    final state = game.state;
    final approved = game.lastProposal!.approved;
    final gameLost = !approved && state.rejectionCount >= maxRejections;

    final String detail;
    if (approved) {
      detail = s.missionStarts;
    } else if (gameLost) {
      detail = s.fifthRejection;
    } else {
      detail = s.leadPassesTo(state.playerNames[state.currentLeader]);
    }

    return GameScaffold(
      title: s.voteTitle,
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SuitGem(
                label: approved ? Suits.spade : Suits.diamond,
                style: approved ? GemStyle.success : GemStyle.outlinedFail,
                size: 110,
              ),
              const SizedBox(height: 24),
              Text(
                caps(approved ? s.teamApproved : s.teamRejected),
                textAlign: TextAlign.center,
                style: AppText.display(
                  30,
                  weight: 600,
                  spacing: 3,
                  color: approved ? AppColors.text : AppColors.crimson,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                detail,
                textAlign: TextAlign.center,
                style: AppText.body(17, color: AppColors.steelLight),
              ),
              const SuitDivider(),
              RejectionCounter(count: state.rejectionCount),
            ],
          ),
        ),
      ),
      bottom: SlantButton(
        label: s.next,
        icon: Icons.arrow_forward,
        onPressed: () =>
            AppScope.read(context).act((g) => g.continueAfterVote()),
      ),
    );
  }
}
