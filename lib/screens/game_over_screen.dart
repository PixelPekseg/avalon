import 'package:flutter/material.dart';

import '../l10n/app_strings.dart';
import '../models/game.dart';
import '../models/role.dart';
import '../theme/app_theme.dart';
import '../widgets/dark_scaffold.dart';
import '../widgets/design.dart';
import '../widgets/game_scaffold.dart';
import '../widgets/history_view.dart';
import '../widgets/mission_track.dart';
import 'role_selection_screen.dart';

/// Winner, every player's role and the full history.
class GameOverScreen extends StatelessWidget {
  const GameOverScreen({super.key, required this.game});

  final Game game;

  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(context);
    final state = game.state;
    final winner = state.winner!;
    final target = state.assassinTarget;

    return GameScaffold(
      title: s.winnerTitle(winner),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
        children: [
          // The verdict lands after the assassination's suspense.
          TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: 1),
            duration: const Duration(milliseconds: 900),
            curve: Curves.easeOutBack,
            builder: (context, t, child) => Opacity(
              opacity: t.clamp(0, 1),
              child: Transform.scale(scale: 0.4 + 0.6 * t, child: child),
            ),
            child: Center(
              child: SuitGem(
                label: Suits.forTeam(winner),
                style: winner == Team.good ? GemStyle.success : GemStyle.fail,
                size: 96,
              ),
            ),
          ),
          const SizedBox(height: 18),
          Text(
            caps(s.winnerTitle(winner)),
            textAlign: TextAlign.center,
            style: AppText.display(32,
                weight: 600, spacing: 3, color: teamColor(winner)),
          ),
          const SizedBox(height: 6),
          Text(
            s.endReasonText(
              state.endReason!,
              target == null ? null : state.playerNames[target],
            ),
            textAlign: TextAlign.center,
            style: AppText.body(16, color: AppColors.steelLight),
          ),
          const SizedBox(height: 20),
          MissionTrack(state: state),
          const SuitDivider(),
          Text(caps(s.allRoles), style: AppText.kicker(color: AppColors.steel)),
          const SizedBox(height: 6),
          for (var i = 0; i < state.playerCount; i++)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 5),
              child: Row(
                children: [
                  SizedBox(
                    width: 26,
                    child: Text(Suits.forRole(state.roles[i]),
                        style: TextStyle(
                            fontSize: 16,
                            color: teamColor(state.roles[i].team))),
                  ),
                  Expanded(
                    child: Text(state.playerNames[i],
                        style: AppText.display(17, spacing: 1)),
                  ),
                  Text(
                    s.roleName(state.roles[i]),
                    style: AppText.display(15,
                        color: teamColor(state.roles[i].team), spacing: 1),
                  ),
                ],
              ),
            ),
          const SizedBox(height: 18),
          Text(caps(s.history), style: AppText.kicker(color: AppColors.steel)),
          HistoryView(state: state),
        ],
      ),
      bottom: ButtonStack(
        children: [
          SlantButton(
            label: s.playAgain,
            onPressed: () => Navigator.of(context).pushAndRemoveUntil(
              MaterialPageRoute<void>(
                  builder: (_) => const RoleSelectionScreen()),
              (route) => route.isFirst,
            ),
          ),
          SlantButton(
            label: s.mainMenu,
            primary: false,
            onPressed: () =>
                Navigator.of(context).popUntil((route) => route.isFirst),
          ),
        ],
      ),
    );
  }
}
