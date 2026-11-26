import 'package:flutter_test/flutter_test.dart';
import 'package:kerekasztal/models/game_options.dart';
import 'package:kerekasztal/models/rules.dart';

void main() {
  test('team sizes match the rule book', () {
    expect([for (var n = 5; n <= 10; n++) evilCountFor(n)], [2, 2, 3, 3, 3, 4]);
    expect([for (var n = 5; n <= 10; n++) goodCountFor(n)], [3, 4, 4, 5, 6, 6]);
  });

  test('mission sizes match the rule book', () {
    expect(missionSizesFor(5), [2, 3, 2, 3, 3]);
    expect(missionSizesFor(6), [2, 3, 4, 3, 4]);
    expect(missionSizesFor(7), [2, 3, 3, 4, 4]);
    for (final n in [8, 9, 10]) {
      expect(missionSizesFor(n), [3, 4, 4, 5, 5]);
    }
  });

  test('4th mission needs two fails only with 7+ players', () {
    for (var n = 5; n <= 10; n++) {
      for (var m = 0; m < 5; m++) {
        final expected = (n >= 7 && m == 3) ? 2 : 1;
        expect(failsRequired(n, m), expected, reason: 'players $n, mission $m');
      }
    }
  });

  test('invalid player counts are rejected', () {
    expect(() => evilCountFor(4), throwsArgumentError);
    expect(() => missionSizesFor(11), throwsArgumentError);
  });

  group('GameOptions', () {
    test('5 players allow only one optional evil role', () {
      expect(const GameOptions(mordred: true).validate(5), isNull);
      expect(
        const GameOptions(mordred: true, oberon: true).validate(5),
        SetupError.tooManySpecialEvilRoles,
      );
    });

    test('10 players allow all optional evil roles', () {
      const all = GameOptions(
          percival: true, morgana: true, mordred: true, oberon: true);
      expect(all.validate(10), isNull);
      expect(all.validate(9), SetupError.tooManySpecialEvilRoles);
    });

    test('JSON round trip', () {
      const options = GameOptions(percival: true, morgana: true, oberon: true);
      expect(GameOptions.fromJson(options.toJson()), options);
    });
  });
}
