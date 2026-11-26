import 'game_options.dart';
import 'role.dart';

/// The screen/step the game is currently in.
enum GamePhase {
  /// Players receive their secret roles one by one.
  roleReveal,

  /// Public board between rounds.
  board,

  /// The leader picks the team.
  teamSelection,

  /// The table votes live; the phone records only the outcome.
  teamVote,

  /// Shows whether the team was approved or rejected.
  voteResult,

  /// Team members play their secret mission cards one by one.
  mission,

  /// Shows the number of success and fail cards.
  missionResult,

  /// Good won three missions; the Assassin names Merlin.
  assassination,

  /// The game has ended.
  gameOver,
}

enum EndReason {
  threeFailedMissions,
  fiveRejections,
  merlinAssassinated,
  assassinMissed,

  /// Good won three missions in a game without Merlin and the Assassin.
  threeSuccessfulMissions,
}

/// One proposed team and the outcome of its vote.
class TeamProposal {
  const TeamProposal({
    required this.missionIndex,
    required this.leader,
    required this.team,
    required this.approved,
  });

  final int missionIndex;
  final int leader;
  final List<int> team;
  final bool approved;

  Map<String, dynamic> toJson() => {
        'missionIndex': missionIndex,
        'leader': leader,
        'team': team,
        'approved': approved,
      };

  factory TeamProposal.fromJson(Map<String, dynamic> json) => TeamProposal(
        missionIndex: json['missionIndex'] as int,
        leader: json['leader'] as int,
        team: _intList(json['team']),
        approved: json['approved'] as bool,
      );
}

/// The result of a completed mission. Only card counts are stored, never who
/// played which card.
class MissionResult {
  const MissionResult({
    required this.missionIndex,
    required this.leader,
    required this.team,
    required this.successCount,
    required this.failCount,
    required this.failed,
  });

  final int missionIndex;
  final int leader;
  final List<int> team;
  final int successCount;
  final int failCount;
  final bool failed;

  bool get succeeded => !failed;

  Map<String, dynamic> toJson() => {
        'missionIndex': missionIndex,
        'leader': leader,
        'team': team,
        'successCount': successCount,
        'failCount': failCount,
        'failed': failed,
      };

  factory MissionResult.fromJson(Map<String, dynamic> json) => MissionResult(
        missionIndex: json['missionIndex'] as int,
        leader: json['leader'] as int,
        team: _intList(json['team']),
        successCount: json['successCount'] as int,
        failCount: json['failCount'] as int,
        failed: json['failed'] as bool,
      );
}

/// Complete, serializable game state. Players are referred to by their index
/// in [playerNames].
class GameState {
  GameState({
    required this.playerNames,
    required this.roles,
    required this.options,
    required this.leaderOrder,
    this.leaderTurn = 0,
    this.phase = GamePhase.roleReveal,
    this.revealIndex = 0,
    this.rejectionCount = 0,
    List<int>? currentTeam,
    this.successCards = 0,
    this.failCards = 0,
    List<TeamProposal>? proposals,
    List<MissionResult>? missions,
    this.assassinTarget,
    this.winner,
    this.endReason,
  })  : currentTeam = currentTeam ?? [],
        proposals = proposals ?? [],
        missions = missions ?? [];

  final List<String> playerNames;
  final List<Role> roles;
  final GameOptions options;

  /// Random leader order fixed at the start of the game (player indices).
  final List<int> leaderOrder;

  /// Ever-increasing counter; the leader is `leaderOrder[leaderTurn % n]`.
  int leaderTurn;

  GamePhase phase;

  /// During [GamePhase.roleReveal]: whose turn it is to see their role.
  int revealIndex;

  /// Consecutive rejected teams for the current mission.
  int rejectionCount;

  /// The team being voted on or on the mission.
  List<int> currentTeam;

  /// Cards played so far on the current mission.
  int successCards;
  int failCards;

  final List<TeamProposal> proposals;
  final List<MissionResult> missions;

  int? assassinTarget;
  Team? winner;
  EndReason? endReason;

  int get playerCount => playerNames.length;

  int get currentLeader => leaderOrder[leaderTurn % playerCount];

  int get nextLeader => leaderOrder[(leaderTurn + 1) % playerCount];

  /// 0-based index of the mission being played (or about to be played).
  int get currentMissionIndex => missions.length;

  int get cardsPlayed => successCards + failCards;

  int get successfulMissions => missions.where((m) => m.succeeded).length;

  int get failedMissions => missions.where((m) => m.failed).length;

  int playerWithRole(Role role) => roles.indexOf(role);

  bool hasRole(Role role) => roles.contains(role);

  Map<String, dynamic> toJson() => {
        'playerNames': playerNames,
        'roles': roles.map((r) => r.name).toList(),
        'options': options.toJson(),
        'leaderOrder': leaderOrder,
        'leaderTurn': leaderTurn,
        'phase': phase.name,
        'revealIndex': revealIndex,
        'rejectionCount': rejectionCount,
        'currentTeam': List<int>.of(currentTeam),
        'successCards': successCards,
        'failCards': failCards,
        'proposals': proposals.map((p) => p.toJson()).toList(),
        'missions': missions.map((m) => m.toJson()).toList(),
        'assassinTarget': assassinTarget,
        'winner': winner?.name,
        'endReason': endReason?.name,
      };

  factory GameState.fromJson(Map<String, dynamic> json) => GameState(
        playerNames: List<String>.from(json['playerNames'] as List),
        roles: (json['roles'] as List)
            .map((r) => Role.values.byName(r as String))
            .toList(),
        options: GameOptions.fromJson(
            Map<String, dynamic>.from(json['options'] as Map)),
        leaderOrder: _intList(json['leaderOrder']),
        leaderTurn: json['leaderTurn'] as int,
        phase: GamePhase.values.byName(json['phase'] as String),
        revealIndex: json['revealIndex'] as int,
        rejectionCount: json['rejectionCount'] as int,
        currentTeam: _intList(json['currentTeam']),
        successCards: json['successCards'] as int,
        failCards: json['failCards'] as int,
        proposals: (json['proposals'] as List)
            .map((p) =>
                TeamProposal.fromJson(Map<String, dynamic>.from(p as Map)))
            .toList(),
        missions: (json['missions'] as List)
            .map((m) =>
                MissionResult.fromJson(Map<String, dynamic>.from(m as Map)))
            .toList(),
        assassinTarget: json['assassinTarget'] as int?,
        winner: json['winner'] == null
            ? null
            : Team.values.byName(json['winner'] as String),
        endReason: json['endReason'] == null
            ? null
            : EndReason.values.byName(json['endReason'] as String),
      );
}

List<int> _intList(Object? value) =>
    (value as List).map((e) => e as int).toList();
