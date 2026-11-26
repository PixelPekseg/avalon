import 'rules.dart';

/// Why a setup cannot be started. The UI maps these to localized messages.
enum SetupError {
  invalidPlayerCount,
  tooManyOptionalEvilRoles,
  duplicateNames,
  emptyName
}

/// Optional roles that can be toggled on the setup screen.
class GameOptions {
  const GameOptions({
    this.percivalMorgana = false,
    this.mordred = false,
    this.oberon = false,
  });

  /// Percival (good) and Morgana (evil) always come as a pair.
  final bool percivalMorgana;
  final bool mordred;
  final bool oberon;

  /// Number of optional evil roles switched on.
  int get optionalEvilCount =>
      (percivalMorgana ? 1 : 0) + (mordred ? 1 : 0) + (oberon ? 1 : 0);

  /// How many optional evil roles fit (the Assassin is always in the game).
  static int maxOptionalEvil(int playerCount) => evilCountFor(playerCount) - 1;

  /// Returns the first problem with these options for [playerCount], or null.
  SetupError? validate(int playerCount) {
    if (!isValidPlayerCount(playerCount)) return SetupError.invalidPlayerCount;
    if (optionalEvilCount > maxOptionalEvil(playerCount)) {
      return SetupError.tooManyOptionalEvilRoles;
    }
    return null;
  }

  GameOptions copyWith({bool? percivalMorgana, bool? mordred, bool? oberon}) =>
      GameOptions(
        percivalMorgana: percivalMorgana ?? this.percivalMorgana,
        mordred: mordred ?? this.mordred,
        oberon: oberon ?? this.oberon,
      );

  Map<String, dynamic> toJson() => {
        'percivalMorgana': percivalMorgana,
        'mordred': mordred,
        'oberon': oberon,
      };

  factory GameOptions.fromJson(Map<String, dynamic> json) => GameOptions(
        percivalMorgana: json['percivalMorgana'] as bool? ?? false,
        mordred: json['mordred'] as bool? ?? false,
        oberon: json['oberon'] as bool? ?? false,
      );

  @override
  bool operator ==(Object other) =>
      other is GameOptions &&
      other.percivalMorgana == percivalMorgana &&
      other.mordred == mordred &&
      other.oberon == oberon;

  @override
  int get hashCode => Object.hash(percivalMorgana, mordred, oberon);
}
