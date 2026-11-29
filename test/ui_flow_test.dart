import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kerekasztal/app.dart';
import 'package:kerekasztal/l10n/strings_de.dart';
import 'package:kerekasztal/l10n/strings_en.dart';
import 'package:kerekasztal/l10n/strings_hu.dart';
import 'package:kerekasztal/models/game.dart';
import 'package:kerekasztal/models/game_options.dart';
import 'package:kerekasztal/models/game_state.dart';
import 'package:kerekasztal/models/role.dart';
import 'package:kerekasztal/screens/game_screen.dart';
import 'package:kerekasztal/screens/home_screen.dart';
import 'package:kerekasztal/screens/player_names_screen.dart';
import 'package:kerekasztal/screens/role_selection_screen.dart';
import 'package:kerekasztal/screens/rulebook_screen.dart';
import 'package:kerekasztal/services/app_controller.dart';
import 'package:kerekasztal/services/app_storage.dart';
import 'package:kerekasztal/theme/app_theme.dart';
import 'package:kerekasztal/widgets/design.dart';

/// Drives the app through its screens by tapping, the way players do.
void main() {
  const s = HuStrings();

  /// A tall phone, so most lists fit without scrolling.
  void useTallPhone(WidgetTester tester) {
    tester.view.physicalSize = const Size(400, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
  }

  Future<AppController> pumpApp(WidgetTester tester,
      {MemoryStorage? storage}) async {
    useTallPhone(tester);
    final controller =
        AppController((storage ?? MemoryStorage())..values['locale'] = 'hu');
    await tester.pumpWidget(KerekasztalApp(controller: controller));
    await tester.pumpAndSettle();
    return controller;
  }

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  Future<void> tapText(WidgetTester tester, String text) =>
      tap(tester, find.text(text));

  Future<void> addName(WidgetTester tester, String name) async {
    await tester.enterText(find.byType(TextField), name);
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
  }

  testWidgets('a new game is set up from the home screen', (tester) async {
    final controller = await pumpApp(tester);

    await tapText(tester, caps(s.newGame));
    expect(find.byType(RoleSelectionScreen), findsOneWidget);

    // Switches in order: Merlin & Assassin, Percival, Morgana, Mordred, Oberon.
    Finder toggle(int i) => find.byType(Switch).at(i);
    await tap(tester, toggle(0)); // Merlin & Assassin off…
    await tap(tester, toggle(1)); // …so Percival cannot be switched on.
    expect(tester.widget<Switch>(toggle(1)).value, isFalse);
    await tap(tester, toggle(0)); // Merlin & Assassin back on.
    await tap(tester, toggle(1)); // Percival
    await tap(tester, toggle(2)); // Morgana
    await tap(tester, toggle(3)); // Mordred on…
    await tap(tester, toggle(3)); // …and off again.
    await tap(tester, toggle(4)); // Oberon

    await tapText(tester, caps(s.continueToPlayers));
    expect(find.byType(PlayerNamesScreen), findsOneWidget);
    expect(controller.lastOptions,
        const GameOptions(percival: true, morgana: true, oberon: true));
    expect(find.text(s.noPlayersYet), findsOneWidget);

    const names = ['Anna', 'Béla', 'Csaba', 'Dóri', 'Emese'];
    for (final name in names) {
      await addName(tester, name);
    }
    // Three special evil roles are too many for five players.
    expect(
      find.text(s.setupErrorMessage(SetupError.tooManySpecialEvilRoles, 5,
          GameOptions.maxSpecialEvil(5))),
      findsOneWidget,
    );

    // A name already on the list is refused, whatever its case.
    await addName(tester, 'anna');
    expect(find.text(s.nameAlreadyAdded), findsOneWidget);
    // Let the snack bar go away; it covers the start button.
    await tester.pump(const Duration(seconds: 6));
    await tester.pumpAndSettle();
    // Blank names are ignored.
    await addName(tester, '   ');

    // Remove Béla, then add him back with the button instead of the keyboard.
    await tap(tester, find.byTooltip(s.removePlayerTooltip).at(1));
    expect(find.text('Béla'), findsNothing);
    await tester.enterText(find.byType(TextField), 'Béla');
    await tap(tester, find.byTooltip(s.addName));

    await addName(tester, 'Feri');
    await addName(tester, 'Gábor');
    expect(
      find.text('${s.playerCountStatus(7, showRange: false)} · '
          '${s.teamSplit(4, 3)}'),
      findsOneWidget,
    );

    await tapText(tester, caps(s.startGame));
    expect(find.byType(GameScreen), findsOneWidget);
    final game = controller.game!;
    expect(game.state.playerCount, 7);
    expect(controller.knownNames, containsAll(names));

    // Every player sees their role and what they know about the others.
    final titles = {
      KnowledgeKind.evilPlayers: s.knowledgeEvilPlayers,
      KnowledgeKind.merlin: s.knowledgeMerlin,
      KnowledgeKind.merlinCandidates: s.knowledgeMerlinCandidates,
    };
    for (var i = 0; i < 7; i++) {
      final name = game.state.playerNames[i];
      await tapText(tester, caps(s.iAmPlayer(name)));
      expect(find.text(caps(s.roleName(game.state.roles[i]))), findsOneWidget);

      final knowledge = game.knowledgeFor(i);
      if (knowledge.kind == KnowledgeKind.evilTeammates) {
        expect(
          find.text(caps(knowledge.players.isEmpty
              ? s.knowledgeNoTeammates
              : s.knowledgeEvilTeammates)),
          findsOneWidget,
        );
      } else if (titles[knowledge.kind] case final title?) {
        expect(find.text(caps(title)), findsOneWidget);
      }
      for (final p in knowledge.players) {
        expect(find.text(game.state.playerNames[p]), findsWidgets);
      }
      await tapText(tester, caps(s.passOn));
    }
    expect(game.state.phase, GamePhase.board);
  });

  testWidgets('saved names can be picked, unpicked and forgotten',
      (tester) async {
    final storage = MemoryStorage()
      ..values['knownNames'] = ['Anna', 'Béla', 'Zoli']
      ..values['lastPlayers'] = ['Anna', 'Béla'];
    final controller = await pumpApp(tester, storage: storage);

    await tapText(tester, caps(s.newGame));
    await tapText(tester, caps(s.continueToPlayers));
    expect(find.text(caps(s.savedNames)), findsOneWidget);

    FilterChip chip(String name) =>
        tester.widget<FilterChip>(find.widgetWithText(FilterChip, name));
    expect(chip('Anna').selected, isTrue);
    expect(chip('Zoli').selected, isFalse);

    await tap(tester, find.widgetWithText(FilterChip, 'Zoli'));
    expect(chip('Zoli').selected, isTrue);
    await tap(tester, find.widgetWithText(FilterChip, 'Anna'));
    expect(chip('Anna').selected, isFalse);

    // Long press asks before forgetting a saved name.
    await tester.longPress(find.widgetWithText(FilterChip, 'Zoli'));
    await tester.pumpAndSettle();
    expect(find.text(s.deleteSavedNameMessage('Zoli')), findsOneWidget);
    await tapText(tester, s.cancel);
    expect(controller.knownNames, contains('Zoli'));

    await tester.longPress(find.widgetWithText(FilterChip, 'Zoli'));
    await tester.pumpAndSettle();
    await tapText(tester, s.delete);
    expect(controller.knownNames, isNot(contains('Zoli')));
    expect(find.widgetWithText(FilterChip, 'Zoli'), findsNothing);
  });

  testWidgets('the name field is disabled at ten players', (tester) async {
    await pumpApp(tester);
    await tapText(tester, caps(s.newGame));
    await tapText(tester, caps(s.continueToPlayers));
    for (var i = 1; i <= 10; i++) {
      await addName(tester, 'Player $i');
    }
    expect(tester.widget<TextField>(find.byType(TextField)).enabled, isFalse);
    expect(
      tester
          .widget<IconButton>(find.widgetWithIcon(IconButton, Icons.person_add))
          .onPressed,
      isNull,
    );
  });

  testWidgets('starting over asks before dropping the unfinished game',
      (tester) async {
    final controller = await pumpApp(tester);
    await controller.startGame(
        ['Anna', 'Béla', 'Csaba', 'Dóri', 'Emese'], const GameOptions());
    await tester.pumpAndSettle();

    await tapText(tester, caps(s.newGame));
    expect(find.text(caps(s.discardGameTitle)), findsOneWidget);
    await tapText(tester, caps(s.cancel));
    expect(find.byType(HomeScreen), findsOneWidget);
    expect(find.byType(RoleSelectionScreen), findsNothing);

    await tapText(tester, caps(s.newGame));
    await tap(
        tester,
        find.descendant(
            of: find.byType(AlertDialog),
            matching: find.text(caps(s.newGame))));
    expect(find.byType(RoleSelectionScreen), findsOneWidget);
  });

  testWidgets('the language can be switched on the home screen',
      (tester) async {
    final controller = await pumpApp(tester);
    await tapText(tester, 'HU');
    await tap(
        tester,
        find.widgetWithText(
            CheckedPopupMenuItem<Locale>, const EnStrings().languageName));
    expect(controller.locale, const Locale('en'));
    expect(find.text(caps(const EnStrings().newGame)), findsOneWidget);
  });

  group('in game', () {
    const players = ['Anna', 'Béla', 'Csaba', 'Dóri', 'Emese'];

    /// Starts a game and opens it on the board.
    Future<AppController> startOnBoard(WidgetTester tester,
        {List<String> names = players}) async {
      final controller = await pumpApp(tester);
      await controller.startGame(names, const GameOptions());
      for (var i = 0; i < names.length; i++) {
        await controller.act((g) => g.finishReveal());
      }
      await tester.pumpAndSettle();
      await tapText(tester, caps(s.continueGame));
      return controller;
    }

    Future<void> proposeFirstPlayers(
        WidgetTester tester, AppController controller) async {
      final game = controller.game!;
      await tapText(tester, caps(s.proposeTeam));
      for (var i = 0; i < game.requiredTeamSize; i++) {
        await tapText(tester, game.state.playerNames[i]);
      }
      await tapText(tester, caps(s.toVote));
    }

    testWidgets('a team is chosen, voted down and voted in', (tester) async {
      final controller = await startOnBoard(tester);
      final game = controller.game!;

      await tapText(tester, caps(s.proposeTeam));
      expect(game.state.phase, GamePhase.teamSelection);
      final size = game.requiredTeamSize;
      final names = game.state.playerNames;
      // Tapping a chosen player again unpicks them; no more than the team
      // size can be picked.
      await tapText(tester, names[0]);
      await tapText(tester, names[0]);
      for (var i = 0; i < names.length; i++) {
        await tapText(tester, names[i]);
      }
      expect(find.text(caps(s.selectedCount(size, size))), findsOneWidget);
      await tapText(tester, caps(s.toVote));
      expect(game.state.currentTeam, [for (var i = 0; i < size; i++) i]);

      // Four rejections; the fifth vote shows the last chance warning.
      for (var r = 0; r < 4; r++) {
        expect(find.text(s.lastChanceWarning), findsNothing);
        await tapText(tester, caps(s.teamRejected));
        await tapText(tester, caps(s.next));
        await proposeFirstPlayers(tester, controller);
      }
      expect(find.text(s.lastChanceWarning), findsOneWidget);

      await tapText(tester, caps(s.teamApproved));
      await tapText(tester, caps(s.next));
      expect(game.state.phase, GamePhase.mission);
    });

    testWidgets('two fails are needed on the 4th mission with 7 players',
        (tester) async {
      final controller =
          await startOnBoard(tester, names: [...players, 'Feri', 'Gábor']);
      final roles = controller.game!.state.roles;
      final good = [
        for (var i = 0; i < 7; i++)
          if (roles[i].isGood) i,
      ];
      final evilFirst = [
        for (var i = 0; i < 7; i++)
          if (!roles[i].isGood) i,
        ...good,
      ];
      // Two successful and one failed mission lead to the 4th.
      for (var m = 0; m < 3; m++) {
        await controller.act((g) => g.startTeamSelection());
        await controller.act((g) => g.proposeTeam(
            (m < 2 ? good : evilFirst).take(g.requiredTeamSize).toList()));
        await controller.act((g) => g.recordVote(approved: true));
        await controller.act((g) => g.continueAfterVote());
        while (controller.game!.state.phase == GamePhase.mission) {
          final g = controller.game!;
          final success = m < 2 || roles[g.currentCardPlayer].isGood;
          await controller.act((g) => g.playCard(success: success));
        }
        await controller.act((g) => g.continueAfterMission());
      }
      await tester.pumpAndSettle();
      await tapText(tester, caps(s.proposeTeam));
      expect(find.text(caps(s.twoFailsNeeded)), findsOneWidget);
    });

    testWidgets('fail cards are turned over last', (tester) async {
      final controller = await startOnBoard(tester);
      final roles = controller.game!.state.roles;
      // Evil players first, so the team has fail cards.
      final team = [
        for (var i = 0; i < roles.length; i++)
          if (!roles[i].isGood) i,
        for (var i = 0; i < roles.length; i++)
          if (roles[i].isGood) i,
      ];
      await controller.act((g) => g.startTeamSelection());
      await controller
          .act((g) => g.proposeTeam(team.take(g.requiredTeamSize).toList()));
      await controller.act((g) => g.recordVote(approved: true));
      await controller.act((g) => g.continueAfterVote());
      while (controller.game!.state.phase == GamePhase.mission) {
        final g = controller.game!;
        final success = roles[g.currentCardPlayer].isGood;
        await controller.act((g) => g.playCard(success: success));
      }
      await tester.pumpAndSettle();
      await tapText(tester, caps(s.showMissionResult));

      final result = controller.game!.lastMission!;
      expect(result.failCount, greaterThan(0));
      final labels = [
        for (final gem in tester.widgetList<SuitGem>(find.descendant(
            of: find.byType(Wrap), matching: find.byType(SuitGem))))
          gem.label,
      ];
      expect(labels, [
        for (var i = 0; i < result.successCount; i++) Suits.spade,
        for (var i = 0; i < result.failCount; i++) Suits.heart,
      ]);
    });

    testWidgets('the language can be switched during the game', (tester) async {
      final controller = await startOnBoard(tester);
      await tapText(tester, caps(s.proposeTeam));
      final phase = controller.game!.state.phase;

      await tapText(tester, 'HU');
      await tap(
          tester,
          find.widgetWithText(
              CheckedPopupMenuItem<Locale>, const DeStrings().languageName));
      expect(controller.locale, const Locale('de'));
      expect(find.text(caps(const DeStrings().toVote)), findsOneWidget);
      expect(find.text('DE'), findsOneWidget);
      // The game itself is untouched.
      expect(controller.game!.state.phase, phase);
    });

    testWidgets('undo, rulebook and quitting from the game menu',
        (tester) async {
      final controller = await startOnBoard(tester);
      await tapText(tester, caps(s.proposeTeam));
      expect(controller.game!.state.phase, GamePhase.teamSelection);

      await tap(tester, find.byTooltip(s.undo));
      expect(controller.game!.state.phase, GamePhase.board);

      await tap(tester, find.byTooltip(s.rulebook));
      expect(find.byType(RulebookScreen), findsOneWidget);
      Navigator.of(tester.element(find.byType(RulebookScreen))).pop();
      await tester.pumpAndSettle();

      await tap(tester, find.byTooltip(s.quitToMenu));
      expect(find.text(s.quitToMenuMessage), findsOneWidget);
      await tapText(tester, caps(s.cancel));
      expect(find.byType(GameScreen), findsOneWidget);

      await tap(tester, find.byTooltip(s.quitToMenu));
      await tapText(tester, caps(s.yes));
      expect(find.byType(GameScreen), findsNothing);
      expect(find.text(caps(s.continueGame)), findsOneWidget);
    });

    Future<AppController> endByRejections(WidgetTester tester) async {
      final controller = await startOnBoard(tester);
      for (var r = 0; r < 5; r++) {
        await controller.act((g) => g.startTeamSelection());
        await controller.act((g) =>
            g.proposeTeam([for (var i = 0; i < g.requiredTeamSize; i++) i]));
        await controller.act((g) => g.recordVote(approved: false));
        if (controller.game!.state.phase == GamePhase.voteResult) {
          await controller.act((g) => g.continueAfterVote());
        }
      }
      await tester.pumpAndSettle();
      expect(controller.game!.state.phase, GamePhase.gameOver);
      expect(controller.game!.state.endReason, EndReason.fiveRejections);
      return controller;
    }

    testWidgets('play again starts a new setup', (tester) async {
      await endByRejections(tester);
      expect(find.text(caps(s.winnerTitle(Team.evil))), findsWidgets);
      await tapText(tester, caps(s.playAgain));
      expect(find.byType(RoleSelectionScreen), findsOneWidget);
    });

    testWidgets('main menu leaves the finished game', (tester) async {
      await endByRejections(tester);
      await tapText(tester, caps(s.mainMenu));
      expect(find.byType(HomeScreen), findsOneWidget);
      expect(find.byType(GameScreen), findsNothing);
    });
  });
}
