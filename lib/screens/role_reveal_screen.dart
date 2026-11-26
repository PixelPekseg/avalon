import 'package:flutter/material.dart';

import '../l10n/app_strings.dart';
import '../models/game.dart';
import '../theme/app_theme.dart';
import '../widgets/app_scope.dart';
import '../widgets/design.dart';
import '../widgets/game_scaffold.dart';
import '../widgets/pass_phone_gate.dart';

/// Replaces "everyone close your eyes": each player sees their secret role.
class RoleRevealScreen extends StatelessWidget {
  const RoleRevealScreen({super.key, required this.game});

  final Game game;

  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(context);
    final state = game.state;
    final player = game.currentRevealPlayer;

    return GameScaffold(
      title: s.roleSelectionTitle,
      body: PassPhoneGate(
        key: ValueKey('reveal-$player'),
        playerName: state.playerNames[player],
        progress: s.revealProgress(player + 1, state.playerCount),
        secretBuilder: (context, hide) =>
            _SecretRole(game: game, player: player, onHide: hide),
      ),
    );
  }
}

class _SecretRole extends StatelessWidget {
  const _SecretRole({
    required this.game,
    required this.player,
    required this.onHide,
  });

  final Game game;
  final int player;

  /// Turns the role back over; the same player keeps the phone.
  final VoidCallback onHide;

  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(context);
    final state = game.state;
    final role = state.roles[player];
    final evil = role.isEvil;
    final color = teamColor(role.team);
    final suit = Suits.forRole(role);
    final knowledge = game.knowledgeFor(player);

    final String? knowledgeTitle = switch (knowledge.kind) {
      KnowledgeKind.none => null,
      KnowledgeKind.evilPlayers => s.knowledgeEvilPlayers,
      KnowledgeKind.merlin => s.knowledgeMerlin,
      KnowledgeKind.merlinCandidates => s.knowledgeMerlinCandidates,
      KnowledgeKind.evilTeammates => knowledge.players.isEmpty
          ? s.knowledgeNoTeammates
          : s.knowledgeEvilTeammates,
    };
    // Merlin and evil players see evil names; Percival sees Merlin candidates.
    final namesAreEvil = knowledge.kind == KnowledgeKind.evilPlayers ||
        knowledge.kind == KnowledgeKind.evilTeammates;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
            children: [
              Text(
                caps(state.playerNames[player]),
                textAlign: TextAlign.center,
                style: AppText.display(14, color: AppColors.steel, spacing: 3),
              ),
              const SizedBox(height: 12),
              FramedPanel(
                suit: suit,
                evil: evil,
                child: Column(
                  children: [
                    Kicker(s.yourRole),
                    const SizedBox(height: 8),
                    Text(suit,
                        style: TextStyle(
                          fontSize: 54,
                          height: 1,
                          color: color,
                          shadows: evil
                              ? [
                                  Shadow(
                                    color: AppColors.crimson
                                        .withValues(alpha: 0.5),
                                    blurRadius: 20,
                                  ),
                                ]
                              : null,
                        )),
                    const SizedBox(height: 6),
                    Text(
                      caps(s.roleName(role)),
                      textAlign: TextAlign.center,
                      style: AppText.display(34, weight: 600, spacing: 3),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      caps(s.teamName(role.team)),
                      style: AppText.display(12, color: color, spacing: 3),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      s.roleDescription(role),
                      textAlign: TextAlign.center,
                      style: AppText.body(15, color: AppColors.steelLight),
                    ),
                  ],
                ),
              ),
              if (knowledgeTitle != null) ...[
                const SizedBox(height: 18),
                Kicker(knowledgeTitle),
                const SizedBox(height: 8),
                Wrap(
                  alignment: WrapAlignment.center,
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final p in knowledge.players)
                      NameTag(state.playerNames[p], evil: namesAreEvil),
                  ],
                ),
              ],
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
          child: Row(
            children: [
              Expanded(
                child: SlantButton(
                  label: s.hide,
                  primary: false,
                  onPressed: onHide,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: SlantButton(
                  label: s.passOn,
                  onPressed: () =>
                      AppScope.read(context).act((g) => g.finishReveal()),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
