import 'package:flutter/material.dart';

import '../l10n/app_strings.dart';
import '../models/game.dart';
import '../widgets/game_scaffold.dart';
import '../widgets/history_view.dart';
import '../widgets/mission_track.dart';
import '../widgets/role_info_button.dart';
import 'role_selection_screen.dart';

/// Winner, every player's role and the full history.
class GameOverScreen extends StatelessWidget {
  const GameOverScreen({super.key, required this.game});

  final Game game;

  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(context);
    final theme = Theme.of(context);
    final state = game.state;
    final winner = state.winner!;
    final color = teamColor(context, winner);
    final target = state.assassinTarget;

    return GameScaffold(
      title: s.winnerTitle(winner),
      body: ListView(
        padding: const EdgeInsets.symmetric(vertical: 16),
        children: [
          Text(
            s.winnerTitle(winner),
            style: theme.textTheme.headlineLarge
                ?.copyWith(color: color, fontWeight: FontWeight.bold),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Text(
              s.endReasonText(
                state.endReason!,
                target == null ? null : state.playerNames[target],
              ),
              style: theme.textTheme.titleMedium,
              textAlign: TextAlign.center,
            ),
          ),
          const SizedBox(height: 16),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: MissionTrack(state: state),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 24, 16, 4),
            child: Text(s.allRoles, style: theme.textTheme.titleMedium),
          ),
          for (var i = 0; i < state.playerCount; i++)
            ListTile(
              dense: true,
              title: Text(state.playerNames[i]),
              trailing: Text(
                s.roleName(state.roles[i]),
                style: TextStyle(
                  color: teamColor(context, state.roles[i].team),
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
            child: Text(s.history, style: theme.textTheme.titleMedium),
          ),
          HistoryView(state: state),
        ],
      ),
      bottom: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          FilledButton.icon(
            onPressed: () => Navigator.of(context).pushAndRemoveUntil(
              MaterialPageRoute<void>(
                  builder: (_) => const RoleSelectionScreen()),
              (route) => route.isFirst,
            ),
            icon: const Icon(Icons.replay),
            label: Text(s.playAgain),
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: () =>
                Navigator.of(context).popUntil((route) => route.isFirst),
            icon: const Icon(Icons.home),
            label: Text(s.mainMenu),
          ),
        ],
      ),
    );
  }
}
