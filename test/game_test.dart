import 'dart:convert';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:kerekasztal/models/game.dart';
import 'package:kerekasztal/models/game_options.dart';
import 'package:kerekasztal/models/game_state.dart';
import 'package:kerekasztal/models/role.dart';
import 'package:kerekasztal/models/rules.dart';

List<String> names(int count) => [for (var i = 0; i < count; i++) 'P$i'];

/// A game with fixed roles, leader order 0, 1, 2, ... and the reveal done.
Game fixedGame(List<Role> roles, {GameOptions options = const GameOptions()}) {
  return Game.fromState(GameState(
    playerNames: names(roles.length),
    roles: roles,
    options: options,
    leaderOrder: List<int>.generate(roles.length, (i) => i),
    phase: GamePhase.board,
  ));
}

/// 5 players: 0 Merlin, 1 Servant, 2 Servant, 3 Assassin, 4 Minion.
Game fivePlayerGame() => fixedGame(const [
      Role.merlin,
      Role.loyalServant,
      Role.loyalServant,
      Role.assassin,
      Role.minion,
    ]);

/// Proposes [team], approves it and plays [cards] (true = success).
void playMission(Game game, List<int> team, List<bool> cards) {
  game.startTeamSelection();
  game.proposeTeam(team);
  game.recordVote(approved: true);
  game.continueAfterVote();
  for (final card in cards) {
    game.playCard(success: card);
  }
  game.continueAfterMission();
}

void rejectTeam(Game game) {
  game.startTeamSelection();
  game.proposeTeam(List<int>.generate(game.requiredTeamSize, (i) => i));
  game.recordVote(approved: false);
  game.continueAfterVote();
}

void main() {
  group('setup', () {
    test('validateSetup catches bad input', () {
      const o = GameOptions();
      expect(validateSetup(names(4), o), SetupError.invalidPlayerCount);
      expect(validateSetup(names(11), o), SetupError.invalidPlayerCount);
      expect(validateSetup([...names(4), '  '], o), SetupError.emptyName);
      expect(validateSetup([...names(4), 'p0'], o), SetupError.duplicateNames);
      expect(validateSetup(names(5), o), isNull);
    });

    test('roles are dealt according to the tables and options', () {
      for (var n = minPlayers; n <= maxPlayers; n++) {
        for (final options in [
          const GameOptions(),
          const GameOptions(merlinAssassin: false),
          const GameOptions(merlinAssassin: false, mordred: true),
          const GameOptions(percival: true),
          const GameOptions(percival: true, morgana: true),
          if (n >= 7)
            const GameOptions(percival: true, morgana: true, mordred: true),
          if (n == 10)
            const GameOptions(
                percival: true, morgana: true, mordred: true, oberon: true),
        ]) {
          final game = Game.newGame(
            playerNames: names(n),
            options: options,
            random: Random(n),
          );
          final roles = game.state.roles;
          expect(roles.where((r) => r.isEvil).length, evilCountFor(n));
          final pair = options.merlinAssassin ? 1 : 0;
          expect(roles.where((r) => r == Role.merlin).length, pair);
          expect(roles.where((r) => r == Role.assassin).length, pair);
          expect(roles.contains(Role.percival), options.percival);
          expect(roles.contains(Role.morgana), options.morgana);
          expect(roles.contains(Role.mordred), options.mordred);
          expect(roles.contains(Role.oberon), options.oberon);
          expect(game.state.leaderOrder.toSet(),
              Set<int>.from(List<int>.generate(n, (i) => i)));
        }
      }
    });

    test('too many optional evil roles throws', () {
      expect(
        () => Game.newGame(
          playerNames: names(5),
          options: const GameOptions(mordred: true, oberon: true),
        ),
        throwsArgumentError,
      );
    });

    test('role reveal goes through every player, then to the board', () {
      final game = Game.newGame(
        playerNames: names(5),
        options: const GameOptions(),
        random: Random(1),
      );
      for (var i = 0; i < 5; i++) {
        expect(game.state.phase, GamePhase.roleReveal);
        expect(game.currentRevealPlayer, i);
        game.finishReveal();
      }
      expect(game.state.phase, GamePhase.board);
      expect(game.canUndo, isFalse);
    });
  });

  group('knowledge', () {
    // 0 Merlin, 1 Percival, 2 Servant, 3 Servant, 4 Servant,
    // 5 Assassin, 6 Morgana, 7 Mordred, 8 Oberon, 9 Minion
    final game = fixedGame(const [
      Role.merlin,
      Role.percival,
      Role.loyalServant,
      Role.loyalServant,
      Role.loyalServant,
      Role.assassin,
      Role.morgana,
      Role.mordred,
      Role.oberon,
      Role.minion,
    ]);

    test('Merlin sees evil except Mordred, including Oberon', () {
      final k = game.knowledgeFor(0);
      expect(k.kind, KnowledgeKind.evilPlayers);
      expect(k.players, [5, 6, 8, 9]);
    });

    test('Percival sees Merlin and Morgana', () {
      final k = game.knowledgeFor(1);
      expect(k.kind, KnowledgeKind.merlinCandidates);
      expect(k.players, [0, 6]);
    });

    test('Percival without Morgana sees only Merlin', () {
      final g = fixedGame(const [
        Role.merlin,
        Role.percival,
        Role.loyalServant,
        Role.assassin,
        Role.minion,
      ]);
      final k = g.knowledgeFor(1);
      expect(k.kind, KnowledgeKind.merlin);
      expect(k.players, [0]);
    });

    test('evil players see each other except Oberon', () {
      final k = game.knowledgeFor(5);
      expect(k.kind, KnowledgeKind.evilTeammates);
      expect(k.players, [6, 7, 9]);
      expect(game.knowledgeFor(7).players, [5, 6, 9]);
    });

    test('Oberon and servants see nothing', () {
      expect(game.knowledgeFor(8).kind, KnowledgeKind.none);
      expect(game.knowledgeFor(8).players, isEmpty);
      expect(game.knowledgeFor(2).kind, KnowledgeKind.none);
    });
  });

  group('team vote', () {
    test('team size must match the mission', () {
      final game = fivePlayerGame();
      game.startTeamSelection();
      expect(() => game.proposeTeam([0]), throwsA(isA<GameActionError>()));
      expect(() => game.proposeTeam([0, 0]), throwsA(isA<GameActionError>()));
      game.proposeTeam([1, 0]);
      expect(game.state.currentTeam, [0, 1]);
      expect(game.state.phase, GamePhase.teamVote);
    });

    test('rejection passes the lead and counts up', () {
      final game = fivePlayerGame();
      expect(game.state.currentLeader, 0);
      rejectTeam(game);
      expect(game.state.rejectionCount, 1);
      expect(game.state.currentLeader, 1);
      expect(game.state.phase, GamePhase.board);
    });

    test('five rejections in a row: evil wins', () {
      final game = fivePlayerGame();
      for (var i = 0; i < 4; i++) {
        rejectTeam(game);
      }
      expect(game.state.phase, GamePhase.board);
      rejectTeam(game);
      expect(game.state.phase, GamePhase.gameOver);
      expect(game.state.winner, Team.evil);
      expect(game.state.endReason, EndReason.fiveRejections);
    });

    test('approval resets the rejection counter', () {
      final game = fivePlayerGame();
      rejectTeam(game);
      rejectTeam(game);
      game.startTeamSelection();
      game.proposeTeam([0, 1]);
      game.recordVote(approved: true);
      expect(game.state.rejectionCount, 0);
    });

    test('leader order wraps around', () {
      final game = fivePlayerGame();
      for (var i = 0; i < 4; i++) {
        rejectTeam(game);
      }
      expect(game.state.currentLeader, 4);
      expect(game.state.nextLeader, 0);
    });
  });

  group('mission', () {
    test('good players cannot play fail', () {
      final game = fivePlayerGame();
      game.startTeamSelection();
      game.proposeTeam([0, 3]);
      game.recordVote(approved: true);
      game.continueAfterVote();
      expect(game.currentCardPlayer, 0);
      expect(game.canPlayFail(0), isFalse);
      expect(
          () => game.playCard(success: false), throwsA(isA<GameActionError>()));
      game.playCard(success: true);
      expect(game.currentCardPlayer, 3);
      expect(game.canPlayFail(3), isTrue);
      game.playCard(success: false);
      expect(game.state.phase, GamePhase.missionResult);
      final result = game.lastMission!;
      expect(result.successCount, 1);
      expect(result.failCount, 1);
      expect(result.failed, isTrue);
    });

    test('mission result stores only counts', () {
      final json = const MissionResult(
        missionIndex: 0,
        leader: 0,
        team: [0, 3],
        successCount: 1,
        failCount: 1,
        failed: true,
      ).toJson();
      expect(json.keys, isNot(contains('cards')));
    });

    test('the leader passes on after a mission', () {
      final game = fivePlayerGame();
      playMission(game, [0, 1], [true, true]);
      expect(game.state.currentLeader, 1);
      expect(game.state.successfulMissions, 1);
    });

    test('with 7 players the 4th mission survives a single fail', () {
      final game = fixedGame(const [
        Role.merlin,
        Role.loyalServant,
        Role.loyalServant,
        Role.loyalServant,
        Role.assassin,
        Role.minion,
        Role.minion,
      ]);
      playMission(game, [0, 4], [true, false]); // fail
      playMission(game, [0, 1, 2], [true, true, true]); // success
      playMission(game, [0, 1, 2], [true, true, true]); // success
      expect(game.requiredFails, 2);
      playMission(game, [0, 1, 2, 4], [true, true, true, false]);
      expect(game.state.missions.last.failed, isFalse);
      expect(game.state.phase, GamePhase.assassination);
    });

    test('three failed missions: evil wins', () {
      final game = fivePlayerGame();
      playMission(game, [3, 4], [false, false]);
      playMission(game, [0, 1, 3], [true, true, false]);
      expect(game.state.phase, GamePhase.board);
      playMission(game, [3, 4], [true, false]);
      expect(game.state.phase, GamePhase.gameOver);
      expect(game.state.winner, Team.evil);
      expect(game.state.endReason, EndReason.threeFailedMissions);
    });
  });

  group('assassination', () {
    Game toAssassination() {
      final game = fivePlayerGame();
      playMission(game, [0, 1], [true, true]);
      playMission(game, [0, 1, 2], [true, true, true]);
      playMission(game, [1, 2], [true, true]);
      expect(game.state.phase, GamePhase.assassination);
      return game;
    }

    test('naming Merlin: evil wins', () {
      final game = toAssassination();
      game.assassinate(0);
      expect(game.state.winner, Team.evil);
      expect(game.state.endReason, EndReason.merlinAssassinated);
      expect(game.state.assassinTarget, 0);
      expect(game.canUndo, isFalse);
    });

    test('missing Merlin: good wins; any other player may be named', () {
      final game = toAssassination();
      game.assassinate(4); // a fellow evil player
      expect(game.state.winner, Team.good);
      expect(game.state.endReason, EndReason.assassinMissed);
    });

    test('the Assassin cannot name themselves', () {
      final game = toAssassination();
      expect(() => game.assassinate(3), throwsA(isA<GameActionError>()));
    });
  });

  group('undo', () {
    test('public steps can be undone', () {
      final game = fivePlayerGame();
      game.startTeamSelection();
      game.proposeTeam([0, 1]);
      game.recordVote(approved: false);
      expect(game.state.rejectionCount, 1);
      game.undo();
      expect(game.state.phase, GamePhase.teamVote);
      expect(game.state.rejectionCount, 0);
      expect(game.state.proposals, isEmpty);
      expect(game.state.currentLeader, 0);
      game.undo();
      expect(game.state.phase, GamePhase.teamSelection);
      game.undo();
      expect(game.state.phase, GamePhase.board);
      expect(game.canUndo, isFalse);
    });

    test('nothing can be undone once a mission card is played', () {
      final game = fivePlayerGame();
      game.startTeamSelection();
      game.proposeTeam([0, 1]);
      game.recordVote(approved: true);
      game.continueAfterVote();
      expect(game.canUndo, isTrue);
      game.playCard(success: true);
      expect(game.canUndo, isFalse);
      expect(() => game.undo(), throwsA(isA<GameActionError>()));
      game.playCard(success: true);
      expect(game.canUndo, isFalse);
      game.continueAfterMission();
      expect(game.canUndo, isTrue);
      game.undo();
      expect(game.state.phase, GamePhase.missionResult);
      expect(game.canUndo, isFalse);
    });
  });

  group('persistence', () {
    test('a game in progress survives a JSON round trip, undo included', () {
      final game = Game.newGame(
        playerNames: names(7),
        options: const GameOptions(percival: true, morgana: true, oberon: true),
        random: Random(42),
      );
      for (var i = 0; i < 7; i++) {
        game.finishReveal();
      }
      game.startTeamSelection();
      game.proposeTeam([0, 1]);
      game.recordVote(approved: false);

      final encoded = jsonEncode(game.toJson());
      final restored =
          Game.fromJson(jsonDecode(encoded) as Map<String, dynamic>);

      expect(jsonEncode(restored.toJson()), encoded);
      expect(restored.state.roles, game.state.roles);
      expect(restored.state.phase, GamePhase.voteResult);
      expect(restored.canUndo, isTrue);
      restored.undo();
      expect(restored.state.phase, GamePhase.teamVote);
    });

    test('unknown save versions are rejected', () {
      expect(() => Game.fromJson({'version': 999}), throwsFormatException);
    });
  });

  group('optional Merlin and Assassin', () {
    // 0 Servant, 1 Servant, 2 Servant, 3 Minion, 4 Minion
    Game noMerlinGame() => fixedGame(
          const [
            Role.loyalServant,
            Role.loyalServant,
            Role.loyalServant,
            Role.minion,
            Role.minion,
          ],
          options: const GameOptions(merlinAssassin: false),
        );

    test('three successes win immediately without an Assassin', () {
      final game = noMerlinGame();
      playMission(game, [0, 1], [true, true]);
      playMission(game, [0, 1, 2], [true, true, true]);
      playMission(game, [1, 2], [true, true]);
      expect(game.state.phase, GamePhase.gameOver);
      expect(game.state.winner, Team.good);
      expect(game.state.endReason, EndReason.threeSuccessfulMissions);
    });

    test('evil still wins with three failures', () {
      final game = noMerlinGame();
      playMission(game, [3, 4], [false, false]);
      playMission(game, [0, 1, 3], [true, true, false]);
      playMission(game, [3, 4], [false, true]);
      expect(game.state.winner, Team.evil);
    });

    test('dependencies are validated', () {
      expect(
          const GameOptions(merlinAssassin: false, percival: true).validate(7),
          SetupError.percivalWithoutMerlin);
      expect(const GameOptions(morgana: true).validate(7),
          SetupError.morganaWithoutPercival);
      expect(const GameOptions(percival: true).validate(5), isNull);
    });

    test('copyWith switches off roles whose requirement is gone', () {
      const all = GameOptions(percival: true, morgana: true);
      final noMerlin = all.copyWith(merlinAssassin: false);
      expect(noMerlin.percival, isFalse);
      expect(noMerlin.morgana, isFalse);
      expect(all.copyWith(percival: false).morgana, isFalse);
      expect(const GameOptions().copyWith(morgana: true).morgana, isFalse);
    });

    test('old saves with the Percival-Morgana pair still load', () {
      final options = GameOptions.fromJson(
          {'percivalMorgana': true, 'mordred': false, 'oberon': true});
      expect(options,
          const GameOptions(percival: true, morgana: true, oberon: true));
    });
  });
}
