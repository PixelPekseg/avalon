import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kerekasztal/models/game_options.dart';
import 'package:kerekasztal/models/game_state.dart';
import 'package:kerekasztal/services/app_controller.dart';
import 'package:kerekasztal/services/app_storage.dart';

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
}
