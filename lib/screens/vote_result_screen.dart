import 'package:flutter/material.dart';

import '../l10n/app_strings.dart';
import '../models/game.dart';
import '../models/role.dart';
import '../models/rules.dart';
import '../widgets/app_scope.dart';
import '../widgets/game_scaffold.dart';
import '../widgets/role_info_button.dart';

class VoteResultScreen extends StatelessWidget {
  const VoteResultScreen({super.key, required this.game});

  final Game game;

  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(context);
    final theme = Theme.of(context);
    final state = game.state;
    final approved = game.lastProposal!.approved;
    final gameLost = !approved && state.rejectionCount >= maxRejections;
    final color = approved
        ? teamColor(context, Team.good)
        : theme.colorScheme.onSurfaceVariant;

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
              Icon(approved ? Icons.thumb_up : Icons.thumb_down,
                  size: 80, color: color),
              const SizedBox(height: 16),
              Text(
                approved ? s.teamApproved : s.teamRejected,
                style: theme.textTheme.headlineMedium?.copyWith(color: color),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              Text(detail,
                  style: theme.textTheme.titleMedium,
                  textAlign: TextAlign.center),
              const SizedBox(height: 8),
              Text(s.rejections(state.rejectionCount, maxRejections),
                  textAlign: TextAlign.center),
            ],
          ),
        ),
      ),
      bottom: FilledButton.icon(
        onPressed: () =>
            AppScope.read(context).act((g) => g.continueAfterVote()),
        icon: const Icon(Icons.arrow_forward),
        label: Text(s.next),
      ),
    );
  }
}
