import 'package:flutter/material.dart';

import '../l10n/app_strings.dart';
import '../models/game.dart';
import '../models/role.dart';
import '../widgets/app_scope.dart';
import '../widgets/game_scaffold.dart';
import '../widgets/pass_phone_gate.dart';
import '../widgets/role_info_button.dart';

/// Team members play their secret cards one after another.
class MissionScreen extends StatelessWidget {
  const MissionScreen({super.key, required this.game});

  final Game game;

  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(context);
    final state = game.state;
    final player = game.currentCardPlayer;

    return GameScaffold(
      title: s.missionTitle(state.currentMissionIndex + 1),
      body: PassPhoneGate(
        key: ValueKey('card-${state.currentMissionIndex}-${state.cardsPlayed}'),
        playerName: state.playerNames[player],
        progress: s.cardsProgress(state.cardsPlayed, state.currentTeam.length),
        secretBuilder: (context) => _CardChooser(
          playerName: state.playerNames[player],
          canFail: game.canPlayFail(player),
        ),
      ),
    );
  }
}

class _CardChooser extends StatefulWidget {
  const _CardChooser({required this.playerName, required this.canFail});

  final String playerName;
  final bool canFail;

  @override
  State<_CardChooser> createState() => _CardChooserState();
}

class _CardChooserState extends State<_CardChooser> {
  bool? _success;

  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(context);
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                Text(widget.playerName, style: theme.textTheme.titleMedium),
                const SizedBox(height: 8),
                Text(s.chooseCard, style: theme.textTheme.headlineSmall),
                const SizedBox(height: 24),
                Row(
                  children: [
                    Expanded(
                      child: _MissionCard(
                        label: s.success,
                        icon: Icons.check_circle,
                        color: teamColor(context, Team.good),
                        selected: _success == true,
                        onTap: () => setState(() => _success = true),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: _MissionCard(
                        label: s.fail,
                        icon: Icons.cancel,
                        color: teamColor(context, Team.evil),
                        selected: _success == false,
                        onTap: widget.canFail
                            ? () => setState(() => _success = false)
                            : null,
                      ),
                    ),
                  ],
                ),
                if (!widget.canFail) ...[
                  const SizedBox(height: 16),
                  Text(s.goodCannotFail, textAlign: TextAlign.center),
                ],
              ],
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
          child: FilledButton.icon(
            onPressed: _success == null
                ? null
                : () => AppScope.read(context)
                    .act((g) => g.playCard(success: _success!)),
            icon: const Icon(Icons.send),
            label: Text(s.submitCard),
          ),
        ),
      ],
    );
  }
}

class _MissionCard extends StatelessWidget {
  const _MissionCard({
    required this.label,
    required this.icon,
    required this.color,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final Color color;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final enabled = onTap != null;
    final effective = enabled ? color : theme.disabledColor;

    return AspectRatio(
      aspectRatio: 0.7,
      child: Material(
        color: selected
            ? effective.withValues(alpha: 0.18)
            : theme.colorScheme.surfaceContainerHigh,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(
            color: selected ? effective : theme.colorScheme.outlineVariant,
            width: selected ? 3 : 1,
          ),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onTap,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 56, color: effective),
              const SizedBox(height: 12),
              Text(label,
                  style:
                      theme.textTheme.titleLarge?.copyWith(color: effective)),
            ],
          ),
        ),
      ),
    );
  }
}
