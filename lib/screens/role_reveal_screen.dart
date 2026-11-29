import 'package:flutter/material.dart';

import '../l10n/app_strings.dart';
import '../models/game.dart';
import '../models/role.dart';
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

    final role = state.roles[player];

    return GameScaffold(
      title: s.roleSelectionTitle,
      body: PassPhoneGate(
        key: ValueKey('reveal-$player'),
        playerName: state.playerNames[player],
        progress: s.revealProgress(player + 1, state.playerCount),
        revealedKicker: s.yourRole,
        cardFace: (context) => _RoleCard(role: role),
        // Only when there is something to know, so the card can leave room
        // for it on screen.
        below: game.knowledgeFor(player).kind == KnowledgeKind.none
            ? null
            : (context) => _Knowledge(game: game, player: player),
        buttons: (context, hide) => Row(
          children: [
            Expanded(
              flex: 2,
              child: SlantButton(
                label: s.hide,
                primary: false,
                onPressed: hide,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              flex: 3,
              child: SlantButton(
                label: s.passOn,
                onPressed: () =>
                    AppScope.read(context).act((g) => g.finishReveal()),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The face of the role card.
class _RoleCard extends StatelessWidget {
  const _RoleCard({required this.role});

  final Role role;

  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(context);
    final evil = role.isEvil;
    final color = teamColor(role.team);
    final suit = Suits.forRole(role);

    return FramedPanel(
      suit: suit,
      evil: evil,
      child: LayoutBuilder(
        // Shrinks the content on small screens so it always fits the card.
        builder: (context, constraints) => Center(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: SizedBox(
              width: constraints.maxWidth,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(suit,
                      style: TextStyle(
                        fontSize: 54,
                        height: 1,
                        color: color,
                        shadows: evil
                            ? [
                                Shadow(
                                  color:
                                      AppColors.crimson.withValues(alpha: 0.5),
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
          ),
        ),
      ),
    );
  }
}

/// What the player learns about the others, shown under the card.
class _Knowledge extends StatelessWidget {
  const _Knowledge({required this.game, required this.player});

  final Game game;
  final int player;

  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(context);
    final state = game.state;
    final knowledge = game.knowledgeFor(player);

    final String? title = switch (knowledge.kind) {
      KnowledgeKind.none => null,
      KnowledgeKind.evilPlayers => s.knowledgeEvilPlayers,
      KnowledgeKind.merlin => s.knowledgeMerlin,
      KnowledgeKind.merlinCandidates => s.knowledgeMerlinCandidates,
      KnowledgeKind.evilTeammates => knowledge.players.isEmpty
          ? s.knowledgeNoTeammates
          : s.knowledgeEvilTeammates,
    };
    if (title == null) return const SizedBox.shrink();
    // Merlin and evil players see evil names; Percival sees Merlin candidates.
    final namesAreEvil = knowledge.kind == KnowledgeKind.evilPlayers ||
        knowledge.kind == KnowledgeKind.evilTeammates;

    final accent = namesAreEvil ? AppColors.crimson : AppColors.steelLight;

    // A highlighted box, so the player does not forget to read it.
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
      decoration: BoxDecoration(
        color: accent.withValues(alpha: 0.08),
        border: Border.all(color: accent.withValues(alpha: 0.8), width: 1.5),
        boxShadow: [
          BoxShadow(color: accent.withValues(alpha: 0.25), blurRadius: 18),
        ],
      ),
      child: Column(
        children: [
          Text(
            caps(title),
            textAlign: TextAlign.center,
            style: AppText.display(16, weight: 600, color: accent, spacing: 3),
          ),
          if (knowledge.players.isNotEmpty) ...[
            const SizedBox(height: 12),
            Wrap(
              alignment: WrapAlignment.center,
              spacing: 10,
              runSpacing: 10,
              children: [
                for (final p in knowledge.players)
                  NameTag(state.playerNames[p],
                      evil: namesAreEvil, large: true),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
