import '../models/game_options.dart';
import '../models/game_state.dart';
import '../models/role.dart';
import 'app_strings.dart';

class EnStrings extends AppStrings {
  const EnStrings();

  @override
  String get languageName => 'English';

  // General
  @override
  String get appTitle => 'Avalon';
  @override
  String get next => 'Next';
  @override
  String get cancel => 'Cancel';
  @override
  String get close => 'Close';
  @override
  String get yes => 'Yes';
  @override
  String get delete => 'Delete';
  @override
  String get language => 'Language';

  // Home
  @override
  String get newGame => 'New game';
  @override
  String get continueGame => 'Continue game';
  @override
  String get rulebook => 'Rulebook';
  @override
  String get discardGameTitle => 'Start a new game?';
  @override
  String get discardGameMessage =>
      'There is an unfinished game. Starting a new one will discard it.';

  // Roles
  @override
  String teamName(Team team) => switch (team) {
        Team.good => 'Good',
        Team.evil => 'Evil',
      };

  @override
  String roleName(Role role) => switch (role) {
        Role.merlin => 'Merlin',
        Role.percival => 'Percival',
        Role.loyalServant => 'Loyal Servant of Arthur',
        Role.assassin => 'Assassin',
        Role.morgana => 'Morgana',
        Role.mordred => 'Mordred',
        Role.oberon => 'Oberon',
        Role.minion => 'Minion of Mordred',
      };

  @override
  String roleDescription(Role role) => switch (role) {
        Role.merlin => 'Good. Knows who the evil players are (except '
            'Mordred). Must stay hidden: if the Assassin names Merlin at the '
            'end, evil wins.',
        Role.percival => 'Good. Knows who Merlin is. If Morgana is in the '
            'game, sees two names and does not know which one is real.',
        Role.loyalServant => 'Good. Has no special knowledge and relies on '
            'deduction and voting.',
        Role.assassin => 'Evil. If good is about to win, names who they think '
            'Merlin is. A correct guess wins the game for evil.',
        Role.morgana => 'Evil. Appears as Merlin to Percival.',
        Role.mordred => 'Evil. Hidden from Merlin.',
        Role.oberon => 'Evil, but the other evil players do not know him and '
            'he does not know them. Merlin can see him.',
        Role.minion => 'Evil. A plain minion with no special ability.',
      };

  // Role selection
  @override
  String get roleSelectionTitle => 'Roles';
  @override
  String get roleSelectionIntro =>
      'Choose which roles are in the game. Everyone else will be a plain good '
      'or evil player.';
  @override
  String get alwaysInGame => 'Everyone else';
  @override
  String get optionalRoles => 'Optional roles';
  @override
  String get merlinAssassinPair => 'Merlin and the Assassin';
  @override
  String get merlinAssassinNote => 'Only available together.';
  @override
  String get percivalNote => 'Needs Merlin.';
  @override
  String get morganaNote => 'Needs Percival.';
  @override
  String get optionalEvilLimitNote =>
      'Special evil roles (Assassin, Morgana, Mordred, Oberon): at most 2 '
      'with 5–6 players, 3 with 7–9, 4 with 10.';
  @override
  String get continueToPlayers => 'Continue to players';
  @override
  String get roleInfoTooltip => 'What does this role know?';

  // Players
  @override
  String get playersTitle => 'Players';
  @override
  String playerCountStatus(int count, {required bool showRange}) =>
      '$count ${count == 1 ? 'player' : 'players'}'
      '${showRange ? ' (5–10 needed)' : ''}';
  @override
  String teamSplit(int good, int evil) => '$good good, $evil evil';
  @override
  String get savedNames => 'Previous names';
  @override
  String get savedNamesHint => 'Tap a name to add it. Long-press to delete it.';
  @override
  String get newNameHint => 'New name';
  @override
  String get addName => 'Add';
  @override
  String get noPlayersYet => 'No players yet.';
  @override
  String get removePlayerTooltip => 'Remove';
  @override
  String deleteSavedNameMessage(String name) =>
      'Delete “$name” from the previous names?';
  @override
  String get nameAlreadyAdded => 'This name is already in the list.';
  @override
  String get startGame => 'Start game';
  @override
  String setupErrorMessage(SetupError error, int playerCount, int maxSpecial) =>
      switch (error) {
        SetupError.invalidPlayerCount => '5–10 players are needed.',
        SetupError.tooManySpecialEvilRoles =>
          'With $playerCount players at most $maxSpecial special evil '
              'roles are allowed. Go back and turn one off.',
        SetupError.percivalWithoutMerlin =>
          'Percival needs Merlin. Go back and turn Merlin on.',
        SetupError.morganaWithoutPercival =>
          'Morgana needs Percival. Go back and turn Percival on.',
        SetupError.duplicateNames => 'Two players cannot have the same name.',
        SetupError.emptyName => 'Every player needs a name.',
      };

  // Passing the phone
  @override
  String get passPhoneTo => 'Pass the phone to:';
  @override
  String onlyPlayerMayLook(String name) =>
      'Only $name should look at the screen after tapping the button.';
  @override
  String iAmPlayer(String name) => 'I am $name';
  @override
  String get hide => 'Hide';
  @override
  String get passOn => 'Got it, pass it on';

  // Role reveal
  @override
  String get yourRole => 'Your role';
  @override
  String yourTeam(Team team) => team == Team.good
      ? 'You are on the good team.'
      : 'You are on the evil team.';
  @override
  String get knowledgeEvilPlayers => 'The evil players:';
  @override
  String get knowledgeMerlin => 'Merlin:';
  @override
  String get knowledgeMerlinCandidates =>
      'Merlin and Morgana (you do not know which is which):';
  @override
  String get knowledgeEvilTeammates => 'Your fellow evil players:';
  @override
  String get knowledgeNoTeammates => 'You do not know any other evil player.';
  @override
  String revealProgress(int current, int total) => '$current / $total';

  // Board
  @override
  String get boardTitle => 'Board';
  @override
  String missionNumber(int number) => '#$number';
  @override
  String teamSizeShort(int size) => '$size';
  @override
  String get twoFailsNeeded => '2 fails needed';
  @override
  String rejections(int count, int max) => 'Rejected teams: $count / $max';
  @override
  String get rejectionsLabel => 'Rejected teams';
  @override
  String get leaderTitle => 'Leader';
  @override
  String boardInstruction(int teamSize, String leader, String button) =>
      'The next mission needs $teamSize players. $leader picks them, then '
      'taps “$button”.';
  @override
  String currentLeader(String name) => 'Leader: $name';
  @override
  String get proposeTeam => 'Propose a team';
  @override
  String get history => 'History';

  // Team selection
  @override
  String get teamSelectionTitle => 'Team proposal';
  @override
  String chooseTeam(String leader, int size) =>
      '$leader, choose $size players for the mission!';
  @override
  String selectedCount(int selected, int required) =>
      '$selected / $required selected';
  @override
  String get toVote => 'To the vote';

  // Vote
  @override
  String get voteTitle => 'Vote';
  @override
  String get voteInstructions =>
      'Vote on the team!\n(It needs a majority to pass.)';
  @override
  String get proposedTeam => 'Proposed team';
  @override
  String get teamApproved => 'Team approved';
  @override
  String get teamRejected => 'Team rejected';
  @override
  String get lastChanceWarning =>
      'Warning: if you reject this team too, evil wins!';
  @override
  String get missionStarts => 'The mission can begin.';
  @override
  String leadPassesTo(String name) => 'The lead passes to $name.';
  @override
  String get fifthRejection => 'That was the fifth rejection in a row.';

  // Mission
  @override
  String missionTitle(int number) => 'Mission $number';
  @override
  String get chooseCard => 'Choose a card';
  @override
  String get success => 'Success';
  @override
  String get fail => 'Fail';
  @override
  String get goodCannotFail => 'As a good player you can only play Success.';
  @override
  String get submitCard => 'Play card';
  @override
  String cardsProgress(int played, int total) =>
      '$played / $total cards played';

  // Mission result
  @override
  String get missionResultTitle => 'Mission result';
  @override
  String get showResultHint =>
      'Hold the phone so everyone can see it. The results are shuffled.';
  @override
  String get showMissionResult => 'Mission result';
  @override
  String resultSummary(int successes, int fails) =>
      '$successes ${successes == 1 ? 'success' : 'successes'}, '
      '$fails ${fails == 1 ? 'fail' : 'fails'}';
  @override
  String get missionSucceeded => 'The mission succeeded';
  @override
  String get missionFailed => 'The mission failed';

  // Assassination
  @override
  String get assassinationTitle => 'Assassination';
  @override
  String get assassinationIntro =>
      'Good has won three missions. The evil players now reveal themselves, '
      'but may no longer talk: the Assassin must decide alone.';
  @override
  String get evilPlayersAre => 'The evil players:';
  @override
  String assassinChooses(String assassin) =>
      '$assassin (Assassin), who do you name as Merlin?';
  @override
  String confirmAssassination(String target) =>
      'Are you sure you name $target? This cannot be undone.';
  @override
  String get assassinate => 'Name them';
  @override
  String get assassinTargetKicker => 'The Assassin names';
  @override
  String get isThisMerlin => 'Is this Merlin?';
  @override
  String get tapToRevealAll => 'Tap to turn all cards';

  // Game over
  @override
  String winnerTitle(Team team) =>
      team == Team.good ? 'Good wins!' : 'Evil wins!';
  @override
  String endReasonText(EndReason reason, String? assassinTarget) =>
      switch (reason) {
        EndReason.threeFailedMissions => 'Three missions failed.',
        EndReason.fiveRejections => 'Five teams were rejected in a row.',
        EndReason.merlinAssassinated =>
          'The Assassin found Merlin: $assassinTarget.',
        EndReason.assassinMissed =>
          'The Assassin was wrong: $assassinTarget is not Merlin.',
        EndReason.threeSuccessfulMissions => 'Three missions succeeded.',
      };
  @override
  String get allRoles => 'Roles';
  @override
  String get playAgain => 'Play again with these players';
  @override
  String get mainMenu => 'Main menu';

  // History
  @override
  String get noHistory => 'No history yet.';
  @override
  String leaderLabel(String name) => 'Leader: $name';
  @override
  String get approvedTag => 'approved';
  @override
  String get rejectedTag => 'rejected';

  // In-game menu
  @override
  String get undo => 'Undo';
  @override
  String get quitToMenu => 'Back to main menu';
  @override
  String get quitToMenuMessage =>
      'The game stays saved; you can continue it from the main menu.';

  // Rulebook
  @override
  String get sizeTablePlayers => 'Number of players';
  @override
  String get sizeTableGood => 'Good team';
  @override
  String get sizeTableEvil => 'Evil team';
  @override
  String get sizeTableMissions => 'Missions';
  @override
  String sizeTableMission(int number) => '$number.';
  @override
  List<RuleSection> get rulebookSections => const [
        RuleSection('The idea', [
          '5–10 players in two teams. Good (the Loyal Servants of Arthur) '
              'wants the missions to succeed; evil (the Minions of Mordred) '
              'secretly sabotages them.',
          'The evil players know each other; the good players do not know who '
              'is who. There are five missions: good wins if 3 missions '
              'succeed, evil wins if they sabotage 3. Good must also survive '
              'the assassination at the end.',
        ]),
        RuleSection(
          'Player counts',
          [
            'How many good and evil players there are, and how many players '
                'go on missions 1–5.',
            '* With 7 or more players the 4th mission fails only with 2 fail '
                'cards.',
          ],
          sizeTable: true,
        ),
        RuleSection('Teams', [
          'Loyal Servants of Arthur (good): want the missions to succeed but '
              'do not know who is who. Anyone without a special role is a '
              'plain servant with no special knowledge.',
          'Minions of Mordred (evil): secretly sabotage the missions and know '
              'each other (except Oberon). Anyone without a special role is a '
              'plain minion with no special ability.',
        ]),
        RuleSection('Roles', [
          'Merlin (good): knows the evil players (except Mordred) but must not '
              'give himself away.',
          'Percival (good, needs Merlin): knows who Merlin is. If Morgana is '
              'in the game, sees two names.',
          'Assassin (evil, only together with Merlin): tries to find Merlin at '
              'the end.',
          'Morgana (evil, needs Percival): appears as Merlin to Percival.',
          'Mordred (evil): hidden from Merlin.',
          'Oberon (evil): unknown to the other evil players and does not know '
              'them. Merlin can see him.',
        ]),
        RuleSection('A round', [
          '1. The leader gets the phone and must choose as many players as '
              'the mission needs. They may choose themselves.',
          '2. Discussion: together you discuss whether to accept the team.',
          '3. Vote: everyone votes openly at the same time. A majority is '
              'needed; a tie rejects the team. On a rejection the lead passes '
              'on. After five rejections in a row evil wins. An approved team '
              'resets the rejection counter.',
          '4. Mission: team members secretly play one card each. Good can only '
              'play Success; evil may play Success or Fail. One fail is enough '
              'to fail the mission (except the 4th mission noted above).',
          '5. The lead passes on and the next mission starts.',
        ]),
        RuleSection('End of the game', [
          '3 failed missions: evil wins.',
          '5 rejected teams in a row: evil wins.',
          '3 successful missions: the assassination follows. The evil players '
              'reveal themselves but may no longer talk; the Assassin alone '
              'names one player. If it is Merlin, evil wins; otherwise good wins.',
          'Without Merlin and the Assassin there is no assassination: three '
              'successful missions win the game for good.',
        ]),
        RuleSection('Using the app', [
          'Secret information (role, mission card) is only for the player whose '
              'name is on the screen. It appears after tapping the button and '
              '“Hide” turns it back over, “Got it, pass it on” moves to the '
              'next player.',
          'After a mission only the number of success and fail cards is shown, '
              'never who played which.',
          '“Undo” reverts the last public step. There is no undo after a '
              'mission card or the assassination.',
          'The game is saved automatically and can be continued after closing '
              'the app.',
        ]),
      ];
}
