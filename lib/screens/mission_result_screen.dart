import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../l10n/app_strings.dart';
import '../models/game.dart';
import '../theme/app_theme.dart';
import '../widgets/app_scope.dart';
import '../widgets/design.dart';
import '../widgets/game_scaffold.dart';
import '../widgets/mission_track.dart';

/// Shows only how many success and fail cards were played, never by whom.
///
/// First a waiting view asks to hold the phone so everyone can see it. Then
/// the cards are turned over one by one for suspense: all successes first,
/// the fails last. The order only depends on the counts, so it carries no
/// information about who played which card.
class MissionResultScreen extends StatefulWidget {
  const MissionResultScreen({super.key, required this.game});

  final Game game;

  @override
  State<MissionResultScreen> createState() => _MissionResultScreenState();
}

class _MissionResultScreenState extends State<MissionResultScreen>
    with SingleTickerProviderStateMixin {
  static const _lead = 800; // ms before the first card turns
  static const _perCard = 2000; // ms between two cards
  static const _turn = 600; // ms one card takes to turn
  static const _verdict = 700; // ms for the verdict to fade in

  /// true = success, false = fail; fails come last.
  late final List<bool> _cards;
  late final AnimationController _reveal;
  late final int _totalMs;

  @override
  void initState() {
    super.initState();
    final result = widget.game.lastMission!;
    _cards = [
      for (var i = 0; i < result.successCount; i++) true,
      for (var i = 0; i < result.failCount; i++) false,
    ];
    _totalMs = _lead + _cards.length * _perCard + _verdict;
    _reveal = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: _totalMs),
    )..addStatusListener((status) {
        if (status == AnimationStatus.completed) setState(() {});
      });
  }

  /// Whether the players asked to see the result.
  bool _started = false;

  void _start() {
    setState(() => _started = true);
    _reveal.forward();
  }

  @override
  void dispose() {
    _reveal.dispose();
    super.dispose();
  }

  void _skip() {
    if (!_reveal.isCompleted) _reveal.value = 1;
  }

  /// Progress of card [index]'s turn, from 0 (face down) to 1 (face up).
  double _cardTurn(int index) {
    final start = (_lead + index * _perCard) / _totalMs;
    final end = (_lead + index * _perCard + _turn) / _totalMs;
    return Interval(start, end, curve: Curves.easeInOutCubic)
        .transform(_reveal.value);
  }

  double get _verdictOpacity {
    final start = (_totalMs - _verdict) / _totalMs;
    return Interval(start, 1, curve: Curves.easeOut).transform(_reveal.value);
  }

  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(context);
    final result = widget.game.lastMission!;
    final done = _reveal.isCompleted;

    if (!_started) {
      return GameScaffold(
        title: s.missionResultTitle,
        body: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Kicker(s.missionTitle(result.missionIndex + 1)),
                const SizedBox(height: 28),
                const SuitGem(label: '?', size: 92),
                const SizedBox(height: 32),
                Text(
                  s.showResultHint,
                  textAlign: TextAlign.center,
                  style: AppText.body(19, color: AppColors.text),
                ),
              ],
            ),
          ),
        ),
        bottom: SlantButton(label: s.showMissionResult, onPressed: _start),
      );
    }

    return GameScaffold(
      title: s.missionResultTitle,
      body: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: _skip,
        child: AnimatedBuilder(
          animation: _reveal,
          builder: (context, _) => ListView(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
            children: [
              Kicker(s.missionTitle(result.missionIndex + 1)),
              const SizedBox(height: 22),
              Wrap(
                alignment: WrapAlignment.center,
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (var i = 0; i < _cards.length; i++)
                    _TurningGem(success: _cards[i], turn: _cardTurn(i)),
                ],
              ),
              const SizedBox(height: 24),
              Opacity(
                opacity: _verdictOpacity,
                child: Column(
                  children: [
                    Text(
                      caps(result.succeeded
                          ? s.missionSucceeded
                          : s.missionFailed),
                      textAlign: TextAlign.center,
                      style: AppText.display(
                        28,
                        weight: 600,
                        spacing: 2,
                        color: result.succeeded
                            ? AppColors.text
                            : AppColors.crimson,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      s.resultSummary(result.successCount, result.failCount),
                      textAlign: TextAlign.center,
                      style: AppText.display(16,
                          color: AppColors.steel, spacing: 2),
                    ),
                    const SuitDivider(
                        padding: EdgeInsets.symmetric(vertical: 22)),
                    MissionTrack(state: widget.game.state),
                  ],
                ),
              ),
              if (!done)
                Text(
                  s.tapToRevealAll,
                  textAlign: TextAlign.center,
                  style: AppText.body(14, color: AppColors.muted, italic: true),
                ),
            ],
          ),
        ),
      ),
      bottom: SlantButton(
        label: s.next,
        onPressed: done
            ? () => AppScope.read(context).act((g) => g.continueAfterMission())
            : null,
      ),
    );
  }
}

/// A mission card as a gem that turns from its veiled back to its face.
class _TurningGem extends StatelessWidget {
  const _TurningGem({required this.success, required this.turn});

  final bool success;
  final double turn;

  @override
  Widget build(BuildContext context) {
    const size = 70.0;
    final faceUp = turn >= 0.5;
    final angle = faceUp ? (turn - 1) * math.pi : turn * math.pi;
    final Widget side = !faceUp
        ? const SuitGem(label: '?', size: size)
        : success
            ? const SuitGem(
                label: Suits.spade, style: GemStyle.success, size: size)
            : const SuitGem(
                label: Suits.heart, style: GemStyle.outlinedFail, size: size);
    return Transform(
      alignment: Alignment.center,
      transform: Matrix4.identity()
        ..setEntry(3, 2, 0.002)
        ..rotateY(angle),
      child: side,
    );
  }
}
