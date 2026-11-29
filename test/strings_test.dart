import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kerekasztal/l10n/app_strings.dart';
import 'package:kerekasztal/l10n/strings_de.dart';
import 'package:kerekasztal/l10n/strings_en.dart';
import 'package:kerekasztal/l10n/strings_hu.dart';
import 'package:kerekasztal/models/game_options.dart';
import 'package:kerekasztal/models/game_state.dart';
import 'package:kerekasztal/models/role.dart';

/// Every text of [s], with sample arguments for the parameterised ones.
Map<String, String> allTexts(AppStrings s) => {
      'languageName': s.languageName,
      'appTitle': s.appTitle,
      'next': s.next,
      'cancel': s.cancel,
      'close': s.close,
      'yes': s.yes,
      'delete': s.delete,
      'language': s.language,
      'newGame': s.newGame,
      'continueGame': s.continueGame,
      'rulebook': s.rulebook,
      'discardGameTitle': s.discardGameTitle,
      'discardGameMessage': s.discardGameMessage,
      for (final team in Team.values) 'teamName.$team': s.teamName(team),
      for (final role in Role.values) ...{
        'roleName.$role': s.roleName(role),
        'roleDescription.$role': s.roleDescription(role),
      },
      'roleSelectionTitle': s.roleSelectionTitle,
      'roleSelectionIntro': s.roleSelectionIntro,
      'alwaysInGame': s.alwaysInGame,
      'optionalRoles': s.optionalRoles,
      'merlinAssassinPair': s.merlinAssassinPair,
      'merlinAssassinNote': s.merlinAssassinNote,
      'percivalNote': s.percivalNote,
      'morganaNote': s.morganaNote,
      'optionalEvilLimitNote': s.optionalEvilLimitNote,
      'continueToPlayers': s.continueToPlayers,
      'roleInfoTooltip': s.roleInfoTooltip,
      'playersTitle': s.playersTitle,
      for (final count in [0, 1, 4, 5, 10])
        for (final showRange in [true, false])
          'playerCountStatus.$count.$showRange':
              s.playerCountStatus(count, showRange: showRange),
      'teamSplit': s.teamSplit(3, 2),
      'savedNames': s.savedNames,
      'savedNamesHint': s.savedNamesHint,
      'newNameHint': s.newNameHint,
      'addName': s.addName,
      'noPlayersYet': s.noPlayersYet,
      'removePlayerTooltip': s.removePlayerTooltip,
      'deleteSavedNameMessage': s.deleteSavedNameMessage('Anna'),
      'nameAlreadyAdded': s.nameAlreadyAdded,
      'startGame': s.startGame,
      for (final error in SetupError.values)
        'setupErrorMessage.$error': s.setupErrorMessage(error, 4, 1),
      'passPhoneTo': s.passPhoneTo,
      'onlyPlayerMayLook': s.onlyPlayerMayLook('Anna'),
      'iAmPlayer': s.iAmPlayer('Anna'),
      'hide': s.hide,
      'passOn': s.passOn,
      'yourRole': s.yourRole,
      for (final team in Team.values) 'yourTeam.$team': s.yourTeam(team),
      'knowledgeEvilPlayers': s.knowledgeEvilPlayers,
      'knowledgeMerlin': s.knowledgeMerlin,
      'knowledgeMerlinCandidates': s.knowledgeMerlinCandidates,
      'knowledgeEvilTeammates': s.knowledgeEvilTeammates,
      'knowledgeNoTeammates': s.knowledgeNoTeammates,
      'revealProgress': s.revealProgress(2, 5),
      'boardTitle': s.boardTitle,
      'missionNumber': s.missionNumber(3),
      'teamSizeShort': s.teamSizeShort(4),
      'twoFailsNeeded': s.twoFailsNeeded,
      'rejections': s.rejections(2, 5),
      'rejectionsLabel': s.rejectionsLabel,
      'leaderTitle': s.leaderTitle,
      'boardInstruction': s.boardInstruction(3, 'Anna', s.proposeTeam),
      'currentLeader': s.currentLeader('Anna'),
      'proposeTeam': s.proposeTeam,
      'history': s.history,
      'teamSelectionTitle': s.teamSelectionTitle,
      'chooseTeam': s.chooseTeam('Anna', 3),
      'selectedCount': s.selectedCount(1, 3),
      'toVote': s.toVote,
      'voteTitle': s.voteTitle,
      'voteInstructions': s.voteInstructions,
      'proposedTeam': s.proposedTeam,
      'teamApproved': s.teamApproved,
      'teamRejected': s.teamRejected,
      'lastChanceWarning': s.lastChanceWarning,
      'missionStarts': s.missionStarts,
      'leadPassesTo': s.leadPassesTo('Anna'),
      'fifthRejection': s.fifthRejection,
      'missionTitle': s.missionTitle(2),
      'chooseCard': s.chooseCard,
      'success': s.success,
      'fail': s.fail,
      'goodCannotFail': s.goodCannotFail,
      'submitCard': s.submitCard,
      'cardsProgress': s.cardsProgress(1, 3),
      'missionResultTitle': s.missionResultTitle,
      'showResultHint': s.showResultHint,
      'showMissionResult': s.showMissionResult,
      for (final fails in [0, 1, 2])
        'resultSummary.$fails': s.resultSummary(3 - fails, fails),
      'missionSucceeded': s.missionSucceeded,
      'missionFailed': s.missionFailed,
      'assassinationTitle': s.assassinationTitle,
      'assassinationIntro': s.assassinationIntro,
      'evilPlayersAre': s.evilPlayersAre,
      'assassinChooses': s.assassinChooses('Anna'),
      'confirmAssassination': s.confirmAssassination('Béla'),
      'assassinate': s.assassinate,
      'assassinTargetKicker': s.assassinTargetKicker,
      'isThisMerlin': s.isThisMerlin,
      'tapToRevealAll': s.tapToRevealAll,
      for (final team in Team.values) 'winnerTitle.$team': s.winnerTitle(team),
      for (final reason in EndReason.values) ...{
        'endReasonText.$reason': s.endReasonText(reason, 'Béla'),
        // Only an assassination has a target.
        if (reason != EndReason.merlinAssassinated &&
            reason != EndReason.assassinMissed)
          'endReasonText.$reason.noTarget': s.endReasonText(reason, null),
      },
      'allRoles': s.allRoles,
      'playAgain': s.playAgain,
      'mainMenu': s.mainMenu,
      'noHistory': s.noHistory,
      'leaderLabel': s.leaderLabel('Anna'),
      'approvedTag': s.approvedTag,
      'rejectedTag': s.rejectedTag,
      'undo': s.undo,
      'quitToMenu': s.quitToMenu,
      'quitToMenuMessage': s.quitToMenuMessage,
      'sizeTablePlayers': s.sizeTablePlayers,
      'sizeTableGood': s.sizeTableGood,
      'sizeTableEvil': s.sizeTableEvil,
      'sizeTableMissions': s.sizeTableMissions,
      'sizeTableMission': s.sizeTableMission(4),
      for (final (i, section) in s.rulebookSections.indexed) ...{
        'rulebook.$i.title': section.title,
        for (final (j, paragraph) in section.paragraphs.indexed)
          'rulebook.$i.$j': paragraph,
      },
    };

void main() {
  const languages = <String, AppStrings>{
    'hu': HuStrings(),
    'en': EnStrings(),
    'de': DeStrings(),
  };

  for (final MapEntry(key: code, value: s) in languages.entries) {
    group('$code strings', () {
      test('no text is empty or has a leftover placeholder', () {
        for (final MapEntry(:key, :value) in allTexts(s).entries) {
          expect(value.trim(), isNotEmpty, reason: key);
          expect(value, isNot(contains(r'$')), reason: key);
          expect(value, isNot(contains('{')), reason: key);
          // A missing argument shows up as a separate word "null" ("\b" would
          // also match before Hungarian accented letters).
          expect(value, isNot(contains(RegExp(r'(^|[\s:(])null([\s.,)]|$)'))),
              reason: key);
        }
      });

      test('parameters show up in the text', () {
        expect(s.onlyPlayerMayLook('Zsófi'), contains('Zsófi'));
        expect(s.iAmPlayer('Zsófi'), contains('Zsófi'));
        expect(
            s.chooseTeam('Zsófi', 4), allOf(contains('Zsófi'), contains('4')));
        expect(s.boardInstruction(4, 'Zsófi', 'X'),
            allOf(contains('4'), contains('Zsófi'), contains('X')));
        expect(s.selectedCount(2, 3), allOf(contains('2'), contains('3')));
        expect(s.revealProgress(2, 7), allOf(contains('2'), contains('7')));
        expect(s.cardsProgress(1, 4), allOf(contains('1'), contains('4')));
        expect(s.resultSummary(2, 1), allOf(contains('2'), contains('1')));
        expect(s.teamSplit(6, 4), allOf(contains('6'), contains('4')));
        expect(s.leadPassesTo('Zsófi'), contains('Zsófi'));
        expect(s.assassinChooses('Zsófi'), contains('Zsófi'));
        expect(s.confirmAssassination('Zsófi'), contains('Zsófi'));
        expect(s.leaderLabel('Zsófi'), contains('Zsófi'));
        expect(s.currentLeader('Zsófi'), contains('Zsófi'));
        expect(s.deleteSavedNameMessage('Zsófi'), contains('Zsófi'));
        expect(s.missionTitle(3), contains('3'));
        expect(s.sizeTableMission(5), contains('5'));
        expect(s.endReasonText(EndReason.merlinAssassinated, 'Zsófi'),
            contains('Zsófi'));
      });

      test('the player count range shows only when asked', () {
        expect(s.playerCountStatus(3, showRange: true), contains('5'));
        expect(s.playerCountStatus(3, showRange: false), isNot(contains('10')));
      });

      test('every role has its own name and description', () {
        final names = {for (final r in Role.values) s.roleName(r)};
        final descriptions = {
          for (final r in Role.values) s.roleDescription(r),
        };
        expect(names, hasLength(Role.values.length));
        expect(descriptions, hasLength(Role.values.length));
      });

      test('the rulebook has one size table', () {
        expect(s.rulebookSections.where((r) => r.sizeTable), hasLength(1));
      });
    });
  }

  test('every language translates the same set of texts', () {
    final keys = allTexts(const HuStrings()).keys.toSet();
    for (final s in languages.values) {
      expect(allTexts(s).keys.toSet(), keys, reason: s.languageName);
      expect(
          s.rulebookSections.length, const HuStrings().rulebookSections.length);
    }
  });

  test('unknown languages fall back to English', () {
    expect(AppStrings.forLocale(const Locale('hu')), isA<HuStrings>());
    expect(AppStrings.forLocale(const Locale('de')), isA<DeStrings>());
    expect(AppStrings.forLocale(const Locale('fr')), isA<EnStrings>());
  });

  test('languages differ from each other', () {
    final newGames = {for (final s in languages.values) s.newGame};
    expect(newGames, hasLength(languages.length));
  });

  test('every supported language has its own translation and name', () {
    final names = {
      for (final locale in AppStrings.supportedLocales)
        AppStrings.forLocale(locale).languageName,
    };
    expect(names, hasLength(AppStrings.supportedLocales.length));
  });
}
