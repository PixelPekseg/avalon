import 'package:flutter/material.dart';

import '../models/game_state.dart';
import '../widgets/app_scope.dart';
import 'assassination_screen.dart';
import 'board_screen.dart';
import 'game_over_screen.dart';
import 'mission_result_screen.dart';
import 'mission_screen.dart';
import 'role_reveal_screen.dart';
import 'team_selection_screen.dart';
import 'team_vote_screen.dart';
import 'vote_result_screen.dart';

/// Shows the screen that belongs to the current game phase.
class GameScreen extends StatelessWidget {
  const GameScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final game = AppScope.of(context).game;
    if (game == null) {
      return const Scaffold(body: SizedBox.shrink());
    }
    return switch (game.state.phase) {
      GamePhase.roleReveal => RoleRevealScreen(game: game),
      GamePhase.board => BoardScreen(game: game),
      GamePhase.teamSelection => TeamSelectionScreen(game: game),
      GamePhase.teamVote => TeamVoteScreen(game: game),
      GamePhase.voteResult => VoteResultScreen(game: game),
      GamePhase.mission => MissionScreen(game: game),
      GamePhase.missionResult => MissionResultScreen(
          // A fresh screen, with its waiting view, for every mission.
          key: ValueKey(game.lastMission!.missionIndex),
          game: game,
        ),
      GamePhase.assassination => AssassinationScreen(game: game),
      GamePhase.gameOver => GameOverScreen(game: game),
    };
  }
}
