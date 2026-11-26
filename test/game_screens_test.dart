import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kerekasztal/app.dart';
import 'package:kerekasztal/l10n/strings_hu.dart';
import 'package:kerekasztal/models/game.dart';
import 'package:kerekasztal/models/game_options.dart';
import 'package:kerekasztal/models/game_state.dart';
import 'package:kerekasztal/screens/game_screen.dart';
import 'package:kerekasztal/services/app_controller.dart';
import 'package:kerekasztal/services/app_storage.dart';
import 'package:kerekasztal/theme/app_theme.dart';

/// Renders every in-game screen on a small phone and fails on any layout or
/// rendering exception.
void main() {
  const s = HuStrings();

  testWidgets('every game phase renders on a small screen', (tester) async {
    // iPhone SE sized viewport.
    tester.view.physicalSize = const Size(375 * 2, 667 * 2);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);

    final controller = AppController(MemoryStorage()..values['locale'] = 'hu');
    await controller.startGame(
      ['Anna', 'Béla', 'Csaba', 'Dóri', 'Emese', 'Feri', 'Gábor'],
      const GameOptions(percival: true, morgana: true, oberon: true),
    );
    await tester.pumpWidget(KerekasztalApp(controller: controller));
    await tester.pumpAndSettle();
    await tester.tap(find.text(caps(s.continueGame)));
    await tester.pumpAndSettle();
    expect(find.byType(GameScreen), findsOneWidget);

    Game game() => controller.game!;
    final seen = <GamePhase>{};

    Future<void> step(void Function(Game g) action) async {
      seen.add(game().state.phase);
      await controller.act(action);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    }

    // Role reveal: open the secret view once, then hide every role.
    await tester.tap(find.text(caps(s.iAmPlayer('Anna'))));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    for (var i = 0; i < 7; i++) {
      await step((g) => g.finishReveal());
    }

    // Win three missions to reach the assassination; reject once on the way.
    final good = [
      for (var i = 0; i < 7; i++)
        if (game().state.roles[i].isGood) i,
    ];
    for (var m = 0; m < 3; m++) {
      if (m == 1) {
        await step((g) => g.startTeamSelection());
        await step(
            (g) => g.proposeTeam(good.take(g.requiredTeamSize).toList()));
        await step((g) => g.recordVote(approved: false));
        await step((g) => g.continueAfterVote());
      }
      await step((g) => g.startTeamSelection());
      await step((g) => g.proposeTeam(good.take(g.requiredTeamSize).toList()));
      await step((g) => g.recordVote(approved: true));
      await step((g) => g.continueAfterVote());
      if (m == 0) {
        // Open the secret card chooser once.
        await tester.tap(find.text(caps(
            s.iAmPlayer(game().state.playerNames[game().currentCardPlayer]))));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      }
      while (game().state.phase == GamePhase.mission) {
        await step((g) => g.playCard(success: true));
      }
      await step((g) => g.continueAfterMission());
    }

    expect(game().state.phase, GamePhase.assassination);
    await step((g) => g.assassinate(good.first));
    seen.add(game().state.phase);
    expect(game().state.phase, GamePhase.gameOver);
    expect(tester.takeException(), isNull);

    expect(seen, containsAll(GamePhase.values));
  });
}
