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
import 'package:kerekasztal/widgets/design.dart';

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

  testWidgets('mission cards turn one by one and the assassin waits',
      (tester) async {
    tester.view.physicalSize = const Size(375 * 2, 667 * 2);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);

    final controller = AppController(MemoryStorage()..values['locale'] = 'hu');
    await controller.startGame(
      ['Anna', 'Béla', 'Csaba', 'Dóri', 'Emese'],
      const GameOptions(),
    );
    await tester.pumpWidget(KerekasztalApp(controller: controller));
    await tester.pumpAndSettle();
    await tester.tap(find.text(caps(s.continueGame)));
    await tester.pumpAndSettle();

    Game game() => controller.game!;
    final good = [
      for (var i = 0; i < 5; i++)
        if (game().state.roles[i].isGood) i,
    ];
    SlantButton button(String label) => tester
        .widget<SlantButton>(find.widgetWithText(SlantButton, caps(label)));

    for (var i = 0; i < 5; i++) {
      await controller.act((g) => g.finishReveal());
    }
    for (var m = 0; m < 3; m++) {
      await controller.act((g) => g.startTeamSelection());
      await controller
          .act((g) => g.proposeTeam(good.take(g.requiredTeamSize).toList()));
      await controller.act((g) => g.recordVote(approved: true));
      await controller.act((g) => g.continueAfterVote());
      while (game().state.phase == GamePhase.mission) {
        await controller.act((g) => g.playCard(success: true));
      }
      // A waiting view comes first; the cards turn only after the tap.
      await tester.pumpAndSettle();
      await tester.tap(find.text(caps(s.showMissionResult)));
      await tester.pump();
      if (m == 0) {
        // "Next" stays disabled while the cards are still turning.
        expect(button(s.next).onPressed, isNull);
        expect(find.text(s.tapToRevealAll), findsOneWidget);
        // Tapping turns every card at once.
        await tester.tap(find.text(s.tapToRevealAll));
        await tester.pump();
        expect(button(s.next).onPressed, isNotNull);
      }
      await tester.pumpAndSettle();
      await controller.act((g) => g.continueAfterMission());
    }
    await tester.pumpAndSettle();
    expect(game().state.phase, GamePhase.assassination);

    final assassin = game().assassin;
    final target = good.first;
    final targetName = game().state.playerNames[target];
    // The list may be taller than the small screen.
    await tester.ensureVisible(find.text(targetName));
    await tester.pumpAndSettle();
    await tester.tap(find.text(targetName));
    await tester.pump();
    await tester.tap(find.widgetWithText(SlantButton, caps(s.assassinate)));
    await tester.pumpAndSettle();
    // Confirm in the dialog.
    await tester.tap(find.text(caps(s.assassinate)).last);
    await tester.pump();

    // The result is held back for a while.
    expect(find.text(caps(targetName)), findsOneWidget);
    expect(find.text(s.isThisMerlin), findsOneWidget);
    await tester.pump(const Duration(seconds: 2));
    expect(game().state.phase, GamePhase.assassination);
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();
    expect(game().state.phase, GamePhase.gameOver);
    expect(game().state.assassinTarget, target);
    expect(assassin, isNot(target));
    expect(tester.takeException(), isNull);
  });
}
