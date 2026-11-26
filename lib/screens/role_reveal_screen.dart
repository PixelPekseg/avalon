import 'package:flutter/material.dart';

import '../l10n/app_strings.dart';
import '../models/game.dart';
import '../widgets/app_scope.dart';
import '../widgets/game_scaffold.dart';
import '../widgets/pass_phone_gate.dart';
import '../widgets/role_info_button.dart';

/// Replaces "everyone close your eyes": each player sees their secret role.
class RoleRevealScreen extends StatelessWidget {
  const RoleRevealScreen({super.key, required this.game});

  final Game game;

  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(context);
    final state = game.state;
    final player = game.currentRevealPlayer;
    final name = state.playerNames[player];

    return GameScaffold(
      title: s.roleSelectionTitle,
      body: PassPhoneGate(
        key: ValueKey('reveal-$player'),
        playerName: name,
        progress: s.revealProgress(player + 1, state.playerCount),
        secretBuilder: (context) => _SecretRole(game: game, player: player),
      ),
    );
  }
}

class _SecretRole extends StatelessWidget {
  const _SecretRole({required this.game, required this.player});

  final Game game;
  final int player;

  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(context);
    final theme = Theme.of(context);
    final state = game.state;
    final role = state.roles[player];
    final knowledge = game.knowledgeFor(player);
    final color = teamColor(context, role.team);

    final String? knowledgeTitle = switch (knowledge.kind) {
      KnowledgeKind.none => null,
      KnowledgeKind.evilPlayers => s.knowledgeEvilPlayers,
      KnowledgeKind.merlin => s.knowledgeMerlin,
      KnowledgeKind.merlinCandidates => s.knowledgeMerlinCandidates,
      KnowledgeKind.evilTeammates => knowledge.players.isEmpty
          ? s.knowledgeNoTeammates
          : s.knowledgeEvilTeammates,
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(state.playerNames[player],
                    style: theme.textTheme.titleMedium,
                    textAlign: TextAlign.center),
                const SizedBox(height: 16),
                Text(s.yourRole,
                    style: theme.textTheme.labelLarge,
                    textAlign: TextAlign.center),
                Text(
                  s.roleName(role),
                  style: theme.textTheme.headlineLarge
                      ?.copyWith(color: color, fontWeight: FontWeight.bold),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 4),
                Text(s.yourTeam(role.team),
                    style: theme.textTheme.titleMedium?.copyWith(color: color),
                    textAlign: TextAlign.center),
                const SizedBox(height: 16),
                Text(s.roleDescription(role),
                    style: theme.textTheme.bodyLarge,
                    textAlign: TextAlign.center),
                if (knowledgeTitle != null) ...[
                  const SizedBox(height: 24),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        children: [
                          Text(knowledgeTitle,
                              style: theme.textTheme.titleMedium,
                              textAlign: TextAlign.center),
                          const SizedBox(height: 8),
                          for (final p in knowledge.players)
                            Text(state.playerNames[p],
                                style: theme.textTheme.headlineSmall,
                                textAlign: TextAlign.center),
                        ],
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
          child: FilledButton.icon(
            onPressed: () =>
                AppScope.read(context).act((g) => g.finishReveal()),
            icon: const Icon(Icons.visibility_off),
            label: Text(s.hide),
          ),
        ),
      ],
    );
  }
}
