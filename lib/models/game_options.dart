import 'rules.dart';

/// Why a setup cannot be started. The UI maps these to localized messages.
enum SetupError {
  invalidPlayerCount,
  tooManySpecialEvilRoles,
  percivalWithoutMerlin,
  morganaWithoutPercival,
  duplicateNames,
  emptyName,
}

/// Roles that can be toggled on the setup screen.
///
/// Dependencies between them:
/// - Merlin and the Assassin are in or out together. Without them there is no
///   assassination: three successful missions win the game for good.
/// - Percival needs Merlin (he is there to recognise Merlin).
/// - Morgana needs Percival (her only power is to fool Percival).
class GameOptions {
  const GameOptions({
    this.merlinAssassin = true,
    this.percival = false,
    this.morgana = false,
    this.mordred = false,
    this.oberon = false,
  });

  final bool merlinAssassin;
  final bool percival;
  final bool morgana;
  final bool mordred;
  final bool oberon;

  /// Evil roles other than plain minions that are switched on.
  int get specialEvilCount =>
      (merlinAssassin ? 1 : 0) +
      (morgana ? 1 : 0) +
      (mordred ? 1 : 0) +
      (oberon ? 1 : 0);

  /// How many special evil roles fit: one per evil player.
  static int maxSpecialEvil(int playerCount) => evilCountFor(playerCount);

  /// Returns the first problem with these options for [playerCount], or null.
  SetupError? validate(int playerCount) {
    if (!isValidPlayerCount(playerCount)) return SetupError.invalidPlayerCount;
    if (percival && !merlinAssassin) return SetupError.percivalWithoutMerlin;
    if (morgana && !percival) return SetupError.morganaWithoutPercival;
    if (specialEvilCount > maxSpecialEvil(playerCount)) {
      return SetupError.tooManySpecialEvilRoles;
    }
    return null;
  }

  /// Returns a copy with the change applied and dependent roles switched off
  /// (turning off Merlin also removes Percival and Morgana, and so on).
  GameOptions copyWith({
    bool? merlinAssassin,
    bool? percival,
    bool? morgana,
    bool? mordred,
    bool? oberon,
  }) {
    final m = merlinAssassin ?? this.merlinAssassin;
    final p = m && (percival ?? this.percival);
    final mo = p && (morgana ?? this.morgana);
    return GameOptions(
      merlinAssassin: m,
      percival: p,
      morgana: mo,
      mordred: mordred ?? this.mordred,
      oberon: oberon ?? this.oberon,
    );
  }

  Map<String, dynamic> toJson() => {
        'merlinAssassin': merlinAssassin,
        'percival': percival,
        'morgana': morgana,
        'mordred': mordred,
        'oberon': oberon,
      };

  factory GameOptions.fromJson(Map<String, dynamic> json) {
    // Saves from before 0.2 stored Percival and Morgana as one pair.
    final legacyPair = json['percivalMorgana'] as bool?;
    return GameOptions(
      merlinAssassin: json['merlinAssassin'] as bool? ?? true,
      percival: json['percival'] as bool? ?? legacyPair ?? false,
      morgana: json['morgana'] as bool? ?? legacyPair ?? false,
      mordred: json['mordred'] as bool? ?? false,
      oberon: json['oberon'] as bool? ?? false,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is GameOptions &&
      other.merlinAssassin == merlinAssassin &&
      other.percival == percival &&
      other.morgana == morgana &&
      other.mordred == mordred &&
      other.oberon == oberon;

  @override
  int get hashCode =>
      Object.hash(merlinAssassin, percival, morgana, mordred, oberon);
}
