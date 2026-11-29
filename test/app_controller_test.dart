import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kerekasztal/models/game_options.dart';
import 'package:kerekasztal/models/game_state.dart';
import 'package:kerekasztal/services/app_controller.dart';
import 'package:kerekasztal/services/app_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  const players = ['Anna', 'Béla', 'Csaba', 'Dóri', 'Emese'];

  test('starting a game remembers names and options', () async {
    final storage = MemoryStorage();
    final controller = AppController(storage);
    await controller.startGame([...players, ' Feri '],
        const GameOptions(percival: true, morgana: true));

    expect(controller.knownNames,
        ['Anna', 'Béla', 'Csaba', 'Dóri', 'Emese', 'Feri']);
    expect(controller.lastPlayers.last, 'Feri');
    expect(controller.hasUnfinishedGame, isTrue);

    final restored = AppController(storage);
    expect(restored.knownNames, controller.knownNames);
    expect(
        restored.lastOptions, const GameOptions(percival: true, morgana: true));
    expect(restored.game!.state.roles, controller.game!.state.roles);
  });

  test('game progress is saved after every action', () async {
    final storage = MemoryStorage();
    final controller = AppController(storage);
    await controller.startGame(players, const GameOptions());
    await controller.act((g) => g.finishReveal());

    final restored = AppController(storage);
    expect(restored.game!.state.revealIndex, 1);
    expect(restored.game!.state.phase, GamePhase.roleReveal);
  });

  test('forgetting a name and changing the language persist', () async {
    final storage = MemoryStorage();
    final controller = AppController(storage);
    await controller.startGame(players, const GameOptions());
    await controller.forgetName('Béla');
    await controller.setLocale(const Locale('en'));

    final restored = AppController(storage);
    expect(restored.knownNames, isNot(contains('Béla')));
    expect(restored.locale, const Locale('en'));
  });

  test('a corrupt save is dropped instead of crashing', () {
    final storage = MemoryStorage()..values['game'] = '{not json';
    final controller = AppController(storage);
    expect(controller.game, isNull);
    expect(storage.values.containsKey('game'), isFalse);
  });

  test('discarding the game clears the save', () async {
    final storage = MemoryStorage();
    final controller = AppController(storage);
    await controller.startGame(players, const GameOptions());
    await controller.discardGame();
    expect(AppController(storage).game, isNull);
  });

  test('the role choice is remembered; a broken one falls back', () async {
    final storage = MemoryStorage();
    final controller = AppController(storage);
    await controller.setLastOptions(const GameOptions(mordred: true));
    expect(
        AppController(storage).lastOptions, const GameOptions(mordred: true));

    storage.values['lastOptions'] = 'not json';
    expect(AppController(storage).lastOptions, const GameOptions());
  });

  test('clearing the language forgets it', () async {
    final storage = MemoryStorage();
    final controller = AppController(storage);
    await controller.setLocale(const Locale('en'));
    await controller.setLocale(null);
    expect(controller.locale, isNull);
    expect(AppController(storage).locale, isNull);
  });

  test('undo goes back one step and is saved', () async {
    final storage = MemoryStorage();
    final controller = AppController(storage);
    await controller.startGame(players, const GameOptions());
    for (var i = 0; i < players.length; i++) {
      await controller.act((g) => g.finishReveal());
    }
    await controller.act((g) => g.startTeamSelection());
    await controller.undo();
    expect(controller.game!.state.phase, GamePhase.board);
    expect(AppController(storage).game!.state.phase, GamePhase.board);
  });

  test('actions without a game do nothing', () async {
    final controller = AppController(MemoryStorage());
    var notified = false;
    controller.addListener(() => notified = true);
    await controller.act((g) => g.finishReveal());
    expect(notified, isFalse);
    expect(controller.hasUnfinishedGame, isFalse);
  });

  test('shared preferences storage reads back what it wrote', () async {
    SharedPreferences.setMockInitialValues({});
    final storage = await SharedPreferencesStorage.create();
    await storage.setString('a', 'x');
    await storage.setStringList('b', ['1', '2']);
    expect(storage.getString('a'), 'x');
    expect(storage.getStringList('b'), ['1', '2']);
    await storage.remove('a');
    expect(storage.getString('a'), isNull);

    // A controller works on top of it the same way.
    final controller = AppController(storage);
    await controller.startGame(players, const GameOptions());
    expect(AppController(storage).game, isNotNull);
  });
}
