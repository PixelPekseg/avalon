import 'package:flutter/material.dart';

import '../l10n/app_strings.dart';
import '../models/game.dart';
import '../theme/app_theme.dart';
import '../widgets/app_scope.dart';
import '../widgets/design.dart';
import '../widgets/game_scaffold.dart';
import '../widgets/pass_phone_gate.dart';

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
      body: _CardTurn(
        key: ValueKey('card-${state.currentMissionIndex}-${state.cardsPlayed}'),
        playerName: state.playerNames[player],
        progress: s.cardsProgress(state.cardsPlayed, state.currentTeam.length),
        canFail: game.canPlayFail(player),
      ),
    );
  }
}

/// One team member's turn: the face-down gate, then the card choice.
class _CardTurn extends StatefulWidget {
  const _CardTurn({
    super.key,
    required this.playerName,
    required this.progress,
    required this.canFail,
  });

  final String playerName;
  final String progress;
  final bool canFail;

  @override
  State<_CardTurn> createState() => _CardTurnState();
}

class _CardTurnState extends State<_CardTurn> {
  bool? _success;

  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(context);

    return PassPhoneGate(
      playerName: widget.playerName,
      progress: widget.progress,
      revealedKicker: s.chooseCard,
      cardFace: (context) => DecoratedBox(
        decoration: BoxDecoration(
          color: AppColors.panel,
          border: Border.all(color: AppColors.line),
        ),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Center(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: SizedBox(
                width: 330,
                child: Row(
                  children: [
                    Expanded(
                      child: _MissionCard(
                        label: s.success,
                        suit: Suits.spade,
                        evil: false,
                        selected: _success == true,
                        onTap: () => setState(() => _success = true),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: _MissionCard(
                        label: s.fail,
                        suit: Suits.heart,
                        evil: true,
                        selected: _success == false,
                        onTap: widget.canFail
                            ? () => setState(() => _success = false)
                            : null,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
      below: widget.canFail
          ? null
          : (context) => Text(
                s.goodCannotFail,
                textAlign: TextAlign.center,
                style: AppText.body(15, color: AppColors.muted, italic: true),
              ),
      buttons: (context, hide) => Row(
        children: [
          Expanded(
            child: SlantButton(
              label: s.hide,
              primary: false,
              onPressed: hide,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: SlantButton(
              label: s.submitCard,
              onPressed: _success == null
                  ? null
                  : () => AppScope.read(context)
                      .act((g) => g.playCard(success: _success!)),
            ),
          ),
        ],
      ),
    );
  }
}

class _MissionCard extends StatelessWidget {
  const _MissionCard({
    required this.label,
    required this.suit,
    required this.evil,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final String suit;
  final bool evil;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final enabled = onTap != null;
    final color = evil ? AppColors.crimson : AppColors.steelLight;

    return Opacity(
      opacity: enabled ? (selected ? 1 : 0.75) : 0.3,
      child: Semantics(
        button: true,
        selected: selected,
        enabled: enabled,
        label: label,
        excludeSemantics: true,
        child: GestureDetector(
          onTap: onTap,
          child: AspectRatio(
            aspectRatio: 0.66,
            child: FramedPanel(
              suit: suit,
              evil: evil,
              allCorners: false,
              highlighted: selected,
              padding: EdgeInsets.zero,
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(suit,
                        style:
                            TextStyle(fontSize: 56, height: 1, color: color)),
                    const SizedBox(height: 12),
                    Text(
                      caps(label),
                      style: AppText.display(15,
                          color: selected ? Colors.white : AppColors.steel,
                          spacing: 4),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
