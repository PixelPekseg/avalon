import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../models/game_options.dart';
import '../models/game_state.dart';
import '../models/role.dart';
import 'strings_de.dart';
import 'strings_en.dart';
import 'strings_hu.dart';

/// A titled section of the rulebook.
class RuleSection {
  const RuleSection(this.title, this.paragraphs, {this.sizeTable = false});

  final String title;
  final List<String> paragraphs;

  /// Whether the table of team and mission sizes is shown before the
  /// paragraphs. Its numbers come from the rule tables, not the translation.
  final bool sizeTable;
}

/// Every user-facing text in the app. Each language implements this class, so
/// a missing translation is a compile error.
///
/// To add a language: create `strings_xx.dart`, implement [AppStrings], and
/// register it in [AppStrings.supportedLocales] and [AppStrings.forLocale].
abstract class AppStrings {
  const AppStrings();

  static const List<Locale> supportedLocales = [
    Locale('hu'),
    Locale('en'),
    Locale('de'),
  ];

  static AppStrings forLocale(Locale locale) {
    switch (locale.languageCode) {
      case 'hu':
        return const HuStrings();
      case 'de':
        return const DeStrings();
      default:
        return const EnStrings();
    }
  }

  static AppStrings of(BuildContext context) =>
      Localizations.of<AppStrings>(context, AppStrings)!;

  static const LocalizationsDelegate<AppStrings> delegate = _Delegate();

  /// The language's own name, shown in the language picker.
  String get languageName;

  // General
  String get appTitle;
  String get next;
  String get cancel;
  String get close;
  String get yes;
  String get delete;
  String get language;

  // Home
  String get newGame;
  String get continueGame;
  String get rulebook;
  String get discardGameTitle;
  String get discardGameMessage;

  // Roles
  String teamName(Team team);
  String roleName(Role role);
  String roleDescription(Role role);

  // Role selection
  String get roleSelectionTitle;
  String get roleSelectionIntro;
  String get alwaysInGame;
  String get optionalRoles;
  String get merlinAssassinPair;
  String get merlinAssassinNote;
  String get percivalNote;
  String get morganaNote;
  String get optionalEvilLimitNote;
  String get continueToPlayers;
  String get roleInfoTooltip;

  // Players
  String get playersTitle;

  /// Player count under the list. [showRange] adds the allowed range; it is
  /// only shown while the count is not yet valid.
  String playerCountStatus(int count, {required bool showRange});
  String teamSplit(int good, int evil);
  String get savedNames;
  String get savedNamesHint;
  String get newNameHint;
  String get addName;
  String get noPlayersYet;
  String get removePlayerTooltip;
  String deleteSavedNameMessage(String name);
  String get nameAlreadyAdded;
  String get startGame;
  String setupErrorMessage(SetupError error, int playerCount, int maxSpecial);

  // Passing the phone
  String get passPhoneTo;
  String onlyPlayerMayLook(String name);
  String iAmPlayer(String name);
  String get hide;
  String get passOn;

  // Role reveal
  String get yourRole;
  String yourTeam(Team team);
  String get knowledgeEvilPlayers;
  String get knowledgeMerlin;
  String get knowledgeMerlinCandidates;
  String get knowledgeEvilTeammates;
  String get knowledgeNoTeammates;
  String revealProgress(int current, int total);

  // Board
  String get boardTitle;
  String missionNumber(int number);
  String teamSizeShort(int size);
  String get twoFailsNeeded;
  String rejections(int count, int max);
  String get rejectionsLabel;
  String get leaderTitle;

  /// Board hint: how many players the next mission needs and what the
  /// leader should do. [button] is the label of the propose-team button.
  String boardInstruction(int teamSize, String leader, String button);
  String currentLeader(String name);
  String get proposeTeam;
  String get history;

  // Team selection
  String get teamSelectionTitle;
  String chooseTeam(String leader, int size);
  String selectedCount(int selected, int required);
  String get toVote;

  // Vote
  String get voteTitle;
  String get voteInstructions;
  String get proposedTeam;
  String get teamApproved;
  String get teamRejected;
  String get lastChanceWarning;
  String get missionStarts;
  String leadPassesTo(String name);
  String get fifthRejection;

  // Mission
  String missionTitle(int number);
  String get chooseCard;
  String get success;
  String get fail;
  String get goodCannotFail;
  String get submitCard;
  String cardsProgress(int played, int total);

  // Mission result
  String get missionResultTitle;

  /// Shown before the mission result, so the whole table looks at it.
  String get showResultHint;

  /// Button that starts revealing the mission cards.
  String get showMissionResult;
  String resultSummary(int successes, int fails);
  String get missionSucceeded;
  String get missionFailed;

  // Assassination
  String get assassinationTitle;
  String get assassinationIntro;
  String get evilPlayersAre;
  String assassinChooses(String assassin);
  String confirmAssassination(String target);
  String get assassinate;

  /// Shown above the named player while the result is held back.
  String get assassinTargetKicker;
  String get isThisMerlin;

  /// Hint on the mission result while the cards are still turning.
  String get tapToRevealAll;

  // Game over
  String winnerTitle(Team team);
  String endReasonText(EndReason reason, String? assassinTarget);
  String get allRoles;
  String get playAgain;
  String get mainMenu;

  // History
  String get noHistory;
  String leaderLabel(String name);
  String get approvedTag;
  String get rejectedTag;

  // In-game menu
  String get undo;
  String get quitToMenu;
  String get quitToMenuMessage;

  // Rulebook
  List<RuleSection> get rulebookSections;

  // Column headers of the rulebook's size table.
  String get sizeTablePlayers;
  String get sizeTableGood;
  String get sizeTableEvil;

  /// Group header above the mission number columns.
  String get sizeTableMissions;

  /// Column header for mission [number] (1-based).
  String sizeTableMission(int number);
}

class _Delegate extends LocalizationsDelegate<AppStrings> {
  const _Delegate();

  @override
  bool isSupported(Locale locale) => AppStrings.supportedLocales
      .any((l) => l.languageCode == locale.languageCode);

  @override
  Future<AppStrings> load(Locale locale) =>
      SynchronousFuture(AppStrings.forLocale(locale));

  @override
  bool shouldReload(_Delegate old) => false;
}
