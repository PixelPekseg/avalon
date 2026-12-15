/// Rule tables from docs/false-crown-szabalyok.md.
library;

const int minPlayers = 5;
const int maxPlayers = 10;
const int missionCount = 5;
const int missionsToWin = 3;
const int maxRejections = 5;

bool isValidPlayerCount(int playerCount) =>
    playerCount >= minPlayers && playerCount <= maxPlayers;

void _checkPlayerCount(int playerCount) {
  if (!isValidPlayerCount(playerCount)) {
    throw ArgumentError.value(
      playerCount,
      'playerCount',
      'must be between $minPlayers and $maxPlayers',
    );
  }
}

/// Number of evil players for a given player count.
int evilCountFor(int playerCount) {
  _checkPlayerCount(playerCount);
  const table = {5: 2, 6: 2, 7: 3, 8: 3, 9: 3, 10: 4};
  return table[playerCount]!;
}

/// Number of good players for a given player count.
int goodCountFor(int playerCount) => playerCount - evilCountFor(playerCount);

/// Team size for each of the five missions.
List<int> missionSizesFor(int playerCount) {
  _checkPlayerCount(playerCount);
  switch (playerCount) {
    case 5:
      return const [2, 3, 2, 3, 3];
    case 6:
      return const [2, 3, 4, 3, 4];
    case 7:
      return const [2, 3, 3, 4, 4];
    default:
      return const [3, 4, 4, 5, 5];
  }
}

/// Number of fail cards needed to fail a mission (missionIndex is 0-based).
/// With 7+ players the 4th mission needs two fails.
int failsRequired(int playerCount, int missionIndex) {
  _checkPlayerCount(playerCount);
  if (missionIndex < 0 || missionIndex >= missionCount) {
    throw RangeError.range(missionIndex, 0, missionCount - 1, 'missionIndex');
  }
  return (playerCount >= 7 && missionIndex == 3) ? 2 : 1;
}
