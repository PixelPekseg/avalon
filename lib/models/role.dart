/// Teams and roles. Display names and descriptions live in the localization
/// files, not here.
library;

enum Team { good, evil }

enum Role {
  merlin(Team.good),
  percival(Team.good),
  loyalServant(Team.good),
  assassin(Team.evil),
  morgana(Team.evil),
  mordred(Team.evil),
  oberon(Team.evil),
  minion(Team.evil);

  const Role(this.team);

  final Team team;

  bool get isEvil => team == Team.evil;
  bool get isGood => team == Team.good;
}
