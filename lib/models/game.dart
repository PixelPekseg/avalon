import 'dart:math';

import 'game_options.dart';
import 'game_state.dart';
import 'role.dart';
import 'rules.dart';

/// What a player learns about the others when they see their role.
enum KnowledgeKind {
  /// Nothing (Loyal Servant, Oberon).
  none,

  /// Merlin: the evil players, except Mordred.
  evilPlayers,

  /// Percival without Morgana in the game: who Merlin is.
  merlin,

  /// Percival with Morgana in the game: Merlin and Morgana, in unknown order.
  merlinCandidates,

  /// Evil players (except Oberon): their fellow evil players, except Oberon.
  evilTeammates,
}

class RoleKnowledge {
  const RoleKnowledge(this.kind, this.players);

  final KnowledgeKind kind;

  /// Player indices, sorted by index so the order reveals nothing.
  final List<int> players;
}

/// Thrown when an action is not allowed in the current state.
class GameActionError extends StateError {
  GameActionError(super.message);
}

/// Checks the setup screen's input. Returns null if the game can start.
SetupError? validateSetup(List<String> names, GameOptions options) {
  final trimmed = names.map((n) => n.trim()).toList();
  if (!isValidPlayerCount(trimmed.length)) return SetupError.invalidPlayerCount;
  if (trimmed.any((n) => n.isEmpty)) return SetupError.emptyName;
  final lower = trimmed.map((n) => n.toLowerCase()).toSet();
  if (lower.length != trimmed.length) return SetupError.duplicateNames;
  return options.validate(trimmed.length);
}

/// The game engine: owns the [GameState], applies actions and keeps an undo
/// history of public steps.
///
/// Secret steps (playing a mission card, the assassination) cannot be undone,
/// and they also wipe the undo history, so no earlier step can be undone after
/// them either. Otherwise players could replay a card and learn who failed.
class Game {
  Game._(this._state, [List<Map<String, dynamic>>? undoStack])
      : _undoStack = undoStack ?? [];

  /// Starts a new game: deals the roles and draws a random leader order.
  factory Game.newGame({
    required List<String> playerNames,
    required GameOptions options,
    Random? random,
  }) {
    final error = validateSetup(playerNames, options);
    if (error != null) {
      throw ArgumentError('Invalid setup: ${error.name}');
    }
    final rng = random ?? Random();
    final names = playerNames.map((n) => n.trim()).toList();
    final count = names.length;

    final evil = <Role>[
      if (options.merlinAssassin) Role.assassin,
      if (options.morgana) Role.morgana,
      if (options.mordred) Role.mordred,
      if (options.oberon) Role.oberon,
    ];
    while (evil.length < evilCountFor(count)) {
      evil.add(Role.minion);
    }

    final good = <Role>[
      if (options.merlinAssassin) Role.merlin,
      if (options.percival) Role.percival,
    ];
    while (good.length < goodCountFor(count)) {
      good.add(Role.loyalServant);
    }

    final roles = [...good, ...evil]..shuffle(rng);
    final leaderOrder = List<int>.generate(count, (i) => i)..shuffle(rng);

    return Game._(GameState(
      playerNames: names,
      roles: roles,
      options: options,
      leaderOrder: leaderOrder,
    ));
  }

  /// Wraps an existing state (for example in tests). Starts with no undo
  /// history.
  factory Game.fromState(GameState state) => Game._(state);

  static const int maxUndoSteps = 100;

  GameState _state;
  final List<Map<String, dynamic>> _undoStack;

  GameState get state => _state;

  bool get canUndo => _undoStack.isNotEmpty;

  /// Reverts the last public step.
  void undo() {
    if (!canUndo) throw GameActionError('Nothing to undo');
    _state = GameState.fromJson(_undoStack.removeLast());
  }

  void _saveUndoPoint() {
    _undoStack.add(_state.toJson());
    if (_undoStack.length > maxUndoSteps) _undoStack.removeAt(0);
  }

  void _requirePhase(GamePhase phase) {
    if (_state.phase != phase) {
      throw GameActionError('Expected phase ${phase.name}, '
          'but the game is in ${_state.phase.name}');
    }
  }

  // ---------------------------------------------------------------------------
  // Role reveal

  /// The player who should receive the phone during the role reveal.
  int get currentRevealPlayer {
    _requirePhase(GamePhase.roleReveal);
    return _state.revealIndex;
  }

  /// Called when the current player hides their role.
  void finishReveal() {
    _requirePhase(GamePhase.roleReveal);
    _state.revealIndex++;
    if (_state.revealIndex >= _state.playerCount) {
      _state.phase = GamePhase.board;
    }
  }

  /// What [player] sees together with their role.
  RoleKnowledge knowledgeFor(int player) {
    final roles = _state.roles;
    final role = roles[player];
    List<int> where(bool Function(int i) test) => [
          for (var i = 0; i < roles.length; i++)
            if (i != player && test(i)) i,
        ];

    switch (role) {
      case Role.merlin:
        return RoleKnowledge(
          KnowledgeKind.evilPlayers,
          where((i) => roles[i].isEvil && roles[i] != Role.mordred),
        );
      case Role.percival:
        if (_state.hasRole(Role.morgana)) {
          return RoleKnowledge(
            KnowledgeKind.merlinCandidates,
            where((i) => roles[i] == Role.merlin || roles[i] == Role.morgana),
          );
        }
        return RoleKnowledge(
          KnowledgeKind.merlin,
          where((i) => roles[i] == Role.merlin),
        );
      case Role.assassin:
      case Role.morgana:
      case Role.mordred:
      case Role.minion:
        return RoleKnowledge(
          KnowledgeKind.evilTeammates,
          where((i) => roles[i].isEvil && roles[i] != Role.oberon),
        );
      case Role.loyalServant:
      case Role.oberon:
        return const RoleKnowledge(KnowledgeKind.none, []);
    }
  }

  // ---------------------------------------------------------------------------
  // Team selection and vote

  int get requiredTeamSize =>
      missionSizesFor(_state.playerCount)[_state.currentMissionIndex];

  int get requiredFails =>
      failsRequired(_state.playerCount, _state.currentMissionIndex);

  void startTeamSelection() {
    _requirePhase(GamePhase.board);
    _saveUndoPoint();
    _state.currentTeam = [];
    _state.phase = GamePhase.teamSelection;
  }

  void proposeTeam(List<int> team) {
    _requirePhase(GamePhase.teamSelection);
    final unique = team.toSet();
    if (unique.length != team.length) {
      throw GameActionError('A player was selected twice');
    }
    if (team.length != requiredTeamSize) {
      throw GameActionError('The team must have $requiredTeamSize members');
    }
    if (team.any((p) => p < 0 || p >= _state.playerCount)) {
      throw GameActionError('Unknown player');
    }
    _saveUndoPoint();
    _state.currentTeam = List<int>.of(team)..sort();
    _state.phase = GamePhase.teamVote;
  }

  /// Records the outcome of the live vote.
  void recordVote({required bool approved}) {
    _requirePhase(GamePhase.teamVote);
    _saveUndoPoint();
    _state.proposals.add(TeamProposal(
      missionIndex: _state.currentMissionIndex,
      leader: _state.currentLeader,
      team: List<int>.of(_state.currentTeam),
      approved: approved,
    ));
    if (approved) {
      _state.rejectionCount = 0;
    } else {
      _state.rejectionCount++;
      _state.leaderTurn++;
    }
    _state.phase = GamePhase.voteResult;
  }

  /// The most recent vote outcome (shown on the vote result screen).
  TeamProposal? get lastProposal =>
      _state.proposals.isEmpty ? null : _state.proposals.last;

  void continueAfterVote() {
    _requirePhase(GamePhase.voteResult);
    _saveUndoPoint();
    if (lastProposal!.approved) {
      _state.successCards = 0;
      _state.failCards = 0;
      _state.phase = GamePhase.mission;
    } else if (_state.rejectionCount >= maxRejections) {
      _endGame(Team.evil, EndReason.fiveRejections);
    } else {
      _state.currentTeam = [];
      _state.phase = GamePhase.board;
    }
  }

  // ---------------------------------------------------------------------------
  // Mission

  /// The team member who should receive the phone to play a card.
  int get currentCardPlayer {
    _requirePhase(GamePhase.mission);
    return _state.currentTeam[_state.cardsPlayed];
  }

  /// Whether [player] may play a fail card (only evil players can).
  bool canPlayFail(int player) => _state.roles[player].isEvil;

  /// Plays a secret mission card for [currentCardPlayer]. Cannot be undone.
  void playCard({required bool success}) {
    final player = currentCardPlayer;
    if (!success && !canPlayFail(player)) {
      throw GameActionError('Good players can only play success');
    }
    if (success) {
      _state.successCards++;
    } else {
      _state.failCards++;
    }
    _undoStack.clear();

    if (_state.cardsPlayed == _state.currentTeam.length) {
      final missionIndex = _state.currentMissionIndex;
      _state.missions.add(MissionResult(
        missionIndex: missionIndex,
        leader: _state.currentLeader,
        team: List<int>.of(_state.currentTeam),
        successCount: _state.successCards,
        failCount: _state.failCards,
        failed:
            _state.failCards >= failsRequired(_state.playerCount, missionIndex),
      ));
      _state.leaderTurn++;
      _state.phase = GamePhase.missionResult;
    }
  }

  /// The mission just completed (shown on the mission result screen).
  MissionResult? get lastMission =>
      _state.missions.isEmpty ? null : _state.missions.last;

  void continueAfterMission() {
    _requirePhase(GamePhase.missionResult);
    _saveUndoPoint();
    _state.currentTeam = [];
    _state.successCards = 0;
    _state.failCards = 0;
    if (_state.failedMissions >= missionsToWin) {
      _endGame(Team.evil, EndReason.threeFailedMissions);
    } else if (_state.successfulMissions >= missionsToWin) {
      if (_state.hasRole(Role.assassin)) {
        _state.phase = GamePhase.assassination;
      } else {
        // Without Merlin and the Assassin there is no assassination.
        _endGame(Team.good, EndReason.threeSuccessfulMissions);
      }
    } else {
      _state.phase = GamePhase.board;
    }
  }

  // ---------------------------------------------------------------------------
  // Assassination

  int get assassin => _state.playerWithRole(Role.assassin);

  /// The Assassin names who they think Merlin is. Cannot be undone.
  void assassinate(int target) {
    _requirePhase(GamePhase.assassination);
    if (target < 0 || target >= _state.playerCount) {
      throw GameActionError('Unknown player');
    }
    if (target == assassin) {
      throw GameActionError('The Assassin cannot name themselves');
    }
    _undoStack.clear();
    _state.assassinTarget = target;
    if (_state.roles[target] == Role.merlin) {
      _endGame(Team.evil, EndReason.merlinAssassinated);
    } else {
      _endGame(Team.good, EndReason.assassinMissed);
    }
  }

  void _endGame(Team winner, EndReason reason) {
    _state.winner = winner;
    _state.endReason = reason;
    _state.phase = GamePhase.gameOver;
  }

  // ---------------------------------------------------------------------------
  // Persistence

  static const int _saveVersion = 1;

  Map<String, dynamic> toJson() => {
        'version': _saveVersion,
        'state': _state.toJson(),
        'undo': List<Map<String, dynamic>>.of(_undoStack),
      };

  factory Game.fromJson(Map<String, dynamic> json) {
    final version = json['version'];
    if (version != _saveVersion) {
      throw FormatException('Unsupported save version: $version');
    }
    return Game._(
      GameState.fromJson(Map<String, dynamic>.from(json['state'] as Map)),
      (json['undo'] as List)
          .map((e) => Map<String, dynamic>.from(e as Map))
          .toList(),
    );
  }
}
