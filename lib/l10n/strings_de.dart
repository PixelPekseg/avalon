import '../models/game_options.dart';
import '../models/game_state.dart';
import '../models/role.dart';
import 'app_strings.dart';

class DeStrings extends AppStrings {
  const DeStrings();

  @override
  String get languageName => 'Deutsch';

  // General
  @override
  String get appTitle => 'False Crown';
  @override
  String get next => 'Weiter';
  @override
  String get cancel => 'Abbrechen';
  @override
  String get close => 'Schließen';
  @override
  String get yes => 'Ja';
  @override
  String get delete => 'Löschen';
  @override
  String get language => 'Sprache';

  // Home
  @override
  String get newGame => 'Neues Spiel';
  @override
  String get continueGame => 'Spiel fortsetzen';
  @override
  String get rulebook => 'Spielregeln';
  @override
  String get discardGameTitle => 'Neues Spiel starten?';
  @override
  String get discardGameMessage =>
      'Es gibt ein unbeendetes Spiel. Ein neues Spiel verwirft es.';

  // Roles
  @override
  String teamName(Team team) => switch (team) {
        Team.good => 'Gut',
        Team.evil => 'Böse',
      };

  @override
  String roleName(Role role) => switch (role) {
        Role.merlin => 'Merlin',
        Role.percival => 'Percival',
        Role.loyalServant => 'Getreuer Diener Artus’',
        Role.assassin => 'Attentäter',
        Role.morgana => 'Morgana',
        Role.mordred => 'Mordred',
        Role.oberon => 'Oberon',
        Role.minion => 'Scherge Mordreds',
      };

  @override
  String roleDescription(Role role) => switch (role) {
        Role.merlin => 'Gut. Weiß, wer die Bösen sind (außer Mordred). Muss '
            'verborgen bleiben: Nennt der Attentäter am Ende Merlin, gewinnen '
            'die Bösen.',
        Role.percival => 'Gut. Weiß, wer Merlin ist. Ist Morgana im Spiel, '
            'sieht er zwei Namen und weiß nicht, welcher der echte ist.',
        Role.loyalServant =>
          'Gut. Hat kein besonderes Wissen und verlässt sich '
              'auf Kombinieren und Abstimmen.',
        Role.assassin => 'Böse. Stehen die Guten kurz vor dem Sieg, nennt er, '
            'wen er für Merlin hält. Trifft er, gewinnen die Bösen.',
        Role.morgana => 'Böse. Erscheint Percival als Merlin.',
        Role.mordred => 'Böse. Merlin erkennt ihn nicht als böse.',
        Role.oberon => 'Böse, aber die anderen Bösen kennen ihn nicht, und er '
            'kennt sie nicht. Merlin sieht ihn jedoch.',
        Role.minion => 'Böse. Ein einfacher Scherge ohne besondere Fähigkeit.',
      };

  // Role selection
  @override
  String get roleSelectionTitle => 'Rollen';
  @override
  String get roleSelectionIntro =>
      'Wählt, welche Rollen im Spiel sind. Alle anderen sind einfache Gute '
      'oder Böse.';
  @override
  String get alwaysInGame => 'Alle anderen';
  @override
  String get optionalRoles => 'Wählbare Rollen';
  @override
  String get merlinAssassinPair => 'Merlin und der Attentäter';
  @override
  String get merlinAssassinNote => 'Nur gemeinsam wählbar.';
  @override
  String get percivalNote => 'Braucht Merlin.';
  @override
  String get morganaNote => 'Braucht Percival.';
  @override
  String get optionalEvilLimitNote =>
      'Besondere böse Rollen (Attentäter, Morgana, Mordred, Oberon): höchstens '
      '2 bei 5–6 Spielern, 3 bei 7–9, 4 bei 10.';
  @override
  String get continueToPlayers => 'Weiter zu den Spielern';
  @override
  String get roleInfoTooltip => 'Was weiß diese Rolle?';

  // Players
  @override
  String get playersTitle => 'Spieler';
  @override
  String playerCountStatus(int count, {required bool showRange}) =>
      '$count Spieler${showRange ? ' (5–10 nötig)' : ''}';
  @override
  String teamSplit(int good, int evil) => '$good gut, $evil böse';
  @override
  String get savedNames => 'Frühere Namen';
  @override
  String get savedNamesHint =>
      'Tippe auf einen Namen, um ihn hinzuzufügen. Lange drücken zum Löschen.';
  @override
  String get newNameHint => 'Neuer Name';
  @override
  String get addName => 'Hinzufügen';
  @override
  String get noPlayersYet => 'Noch keine Spieler.';
  @override
  String get removePlayerTooltip => 'Entfernen';
  @override
  String deleteSavedNameMessage(String name) =>
      '„$name“ aus den früheren Namen löschen?';
  @override
  String get nameAlreadyAdded => 'Dieser Name ist schon in der Liste.';
  @override
  String get startGame => 'Spiel starten';
  @override
  String setupErrorMessage(SetupError error, int playerCount, int maxSpecial) =>
      switch (error) {
        SetupError.invalidPlayerCount => 'Es werden 5–10 Spieler gebraucht.',
        SetupError.tooManySpecialEvilRoles =>
          'Bei $playerCount Spielern sind höchstens $maxSpecial besondere '
              'böse Rollen erlaubt. Geh zurück und schalte eine aus.',
        SetupError.percivalWithoutMerlin =>
          'Percival braucht Merlin. Geh zurück und schalte Merlin ein.',
        SetupError.morganaWithoutPercival =>
          'Morgana braucht Percival. Geh zurück und schalte Percival ein.',
        SetupError.duplicateNames =>
          'Zwei Spieler dürfen nicht denselben Namen haben.',
        SetupError.emptyName => 'Jeder Spieler braucht einen Namen.',
      };

  // Passing the phone
  @override
  String get passPhoneTo => 'Gib das Handy an:';
  @override
  String onlyPlayerMayLook(String name) =>
      'Nur $name sollte auf den Bildschirm schauen, nachdem die Taste '
      'gedrückt wurde.';
  @override
  String iAmPlayer(String name) => 'Ich bin $name';
  @override
  String get hide => 'Verbergen';
  @override
  String get passOn => 'Gemerkt, weitergeben';

  // Role reveal
  @override
  String get yourRole => 'Deine Rolle';
  @override
  String yourTeam(Team team) => team == Team.good
      ? 'Du gehörst zu den Guten.'
      : 'Du gehörst zu den Bösen.';
  @override
  String get knowledgeEvilPlayers => 'Die Bösen:';
  @override
  String get knowledgeMerlin => 'Merlin:';
  @override
  String get knowledgeMerlinCandidates =>
      'Merlin und Morgana (du weißt nicht, wer wer ist):';
  @override
  String get knowledgeEvilTeammates => 'Deine bösen Verbündeten:';
  @override
  String get knowledgeNoTeammates => 'Du kennst keine anderen Bösen.';
  @override
  String revealProgress(int current, int total) => '$current / $total';

  // Board
  @override
  String get boardTitle => 'Spielbrett';
  @override
  String missionNumber(int number) => '#$number';
  @override
  String teamSizeShort(int size) => '$size';
  @override
  String get twoFailsNeeded => '2 Fehlschläge nötig';
  @override
  String rejections(int count, int max) => 'Abgelehnte Teams: $count / $max';
  @override
  String get rejectionsLabel => 'Abgelehnte Teams';
  @override
  String get leaderTitle => 'Anführer';
  @override
  String boardInstruction(int teamSize, String leader, String button) =>
      'Für die nächste Mission müsst ihr $teamSize Spieler schicken. $leader '
      'wählt sie aus und tippt nach der Diskussion auf „$button“.';
  @override
  String currentLeader(String name) => 'Anführer: $name';
  @override
  String get proposeTeam => 'Team vorschlagen';
  @override
  String get history => 'Verlauf';

  // Team selection
  @override
  String get teamSelectionTitle => 'Teamvorschlag';
  @override
  String chooseTeam(String leader, int size) =>
      '$leader, wähle $size Spieler für die Mission!';
  @override
  String selectedCount(int selected, int required) =>
      '$selected / $required ausgewählt';
  @override
  String get toVote => 'Zur Abstimmung';

  // Vote
  @override
  String get voteTitle => 'Abstimmung';
  @override
  String get voteInstructions =>
      'Stimmt über das Team ab!\n(Es braucht eine Mehrheit.)';
  @override
  String get proposedTeam => 'Vorgeschlagenes Team';
  @override
  String get teamApproved => 'Team angenommen';
  @override
  String get teamRejected => 'Team abgelehnt';
  @override
  String get lastChanceWarning =>
      'Achtung: Lehnt ihr auch dieses Team ab, gewinnen die Bösen!';
  @override
  String get missionStarts => 'Die Mission kann beginnen.';
  @override
  String leadPassesTo(String name) => 'Die Führung geht an $name.';
  @override
  String get fifthRejection => 'Das war die fünfte Ablehnung in Folge.';

  // Mission
  @override
  String missionTitle(int number) => 'Mission $number';
  @override
  String get chooseCard => 'Wähle eine Karte';
  @override
  String get success => 'Erfolg';
  @override
  String get fail => 'Fehlschlag';
  @override
  String get goodCannotFail =>
      'Als Guter kannst du die Mission nicht sabotieren.';
  @override
  String get submitCard => 'Karte abgeben';
  @override
  String cardsProgress(int played, int total) =>
      '$played / $total Karten abgegeben';

  // Mission result
  @override
  String get missionResultTitle => 'Ergebnis der Mission';
  @override
  String get showResultHint =>
      'Halte das Handy so, dass alle es sehen. Die Reihenfolge der Ergebnisse '
      'ist gemischt.';
  @override
  String get showMissionResult => 'Ergebnis der Mission';
  @override
  String resultSummary(int successes, int fails) =>
      '$successes ${successes == 1 ? 'Erfolg' : 'Erfolge'}, '
      '$fails ${fails == 1 ? 'Fehlschlag' : 'Fehlschläge'}';
  @override
  String get missionSucceeded => 'Die Mission ist gelungen';
  @override
  String get missionFailed => 'Die Mission ist gescheitert';

  // Assassination
  @override
  String get assassinationTitle => 'Attentat';
  @override
  String get assassinationIntro =>
      'Die Guten haben drei Missionen gewonnen. Die Bösen geben sich jetzt zu '
      'erkennen, dürfen aber nicht mehr sprechen: Der Attentäter muss allein '
      'entscheiden.';
  @override
  String get evilPlayersAre => 'Die Bösen:';
  @override
  String assassinChooses(String assassin) =>
      '$assassin (Attentäter), wen nennst du als Merlin?';
  @override
  String confirmAssassination(String target) =>
      'Nennst du wirklich $target? Das lässt sich nicht rückgängig machen.';
  @override
  String get assassinate => 'Nennen';
  @override
  String get assassinTargetKicker => 'Der Attentäter nennt';
  @override
  String get isThisMerlin => 'Ist das Merlin?';
  @override
  String get tapToRevealAll => 'Tippen, um alle Karten aufzudecken';

  // Game over
  @override
  String winnerTitle(Team team) =>
      team == Team.good ? 'Die Guten gewinnen!' : 'Die Bösen gewinnen!';
  @override
  String endReasonText(EndReason reason, String? assassinTarget) =>
      switch (reason) {
        EndReason.threeFailedMissions => 'Drei Missionen sind gescheitert.',
        EndReason.fiveRejections => 'Fünf Teams wurden nacheinander abgelehnt.',
        EndReason.merlinAssassinated =>
          'Der Attentäter hat Merlin gefunden: $assassinTarget.',
        EndReason.assassinMissed =>
          'Der Attentäter lag falsch: $assassinTarget ist nicht Merlin.',
        EndReason.threeSuccessfulMissions => 'Drei Missionen sind gelungen.',
      };
  @override
  String get allRoles => 'Rollen';
  @override
  String get playAgain => 'Nochmal mit diesen Spielern';
  @override
  String get mainMenu => 'Hauptmenü';

  // History
  @override
  String get noHistory => 'Noch kein Verlauf.';
  @override
  String leaderLabel(String name) => 'Anführer: $name';
  @override
  String get approvedTag => 'angenommen';
  @override
  String get rejectedTag => 'abgelehnt';

  // In-game menu
  @override
  String get undo => 'Rückgängig';
  @override
  String get quitToMenu => 'Zurück zum Hauptmenü';
  @override
  String get quitToMenuMessage =>
      'Das Spiel bleibt gespeichert, du kannst es im Hauptmenü fortsetzen.';

  // Rulebook
  @override
  String get sizeTablePlayers => 'Anzahl Spieler';
  @override
  String get sizeTableGood => 'Gute';
  @override
  String get sizeTableEvil => 'Böse';
  @override
  String get sizeTableMissions => 'Missionen';
  @override
  String sizeTableMission(int number) => '$number.';
  @override
  List<RuleSection> get rulebookSections => const [
        RuleSection('Worum es geht', [
          '5–10 Spieler in zwei Teams. Die Guten (die getreuen Diener Artus’) '
              'wollen, dass die Missionen gelingen; die Bösen (die Schergen '
              'Mordreds) sabotieren sie heimlich.',
          'Die Bösen kennen sich, die Guten wissen nicht, wer wer ist. Es gibt '
              'fünf Missionen: Die Guten gewinnen, wenn 3 Missionen gelingen, '
              'die Bösen, wenn sie 3 sabotieren. Am Ende müssen die Guten '
              'außerdem das Attentat überstehen.',
        ]),
        RuleSection(
          'Spielerzahlen',
          [
            '* Ab 7 Spielern scheitert die 4. Mission erst mit 2 '
                'Fehlschlag-Karten.',
          ],
          sizeTable: true,
        ),
        RuleSection('Teams', [
          'Getreue Diener Artus’ (gut): wollen, dass die Missionen gelingen, '
              'wissen aber nicht, wer wer ist. Wer keine besondere Rolle hat, '
              'ist ein einfacher Diener ohne besonderes Wissen.',
          'Schergen Mordreds (böse): sabotieren heimlich die Missionen und '
              'kennen sich (außer Oberon). Wer keine besondere Rolle hat, ist '
              'ein einfacher Scherge ohne besondere Fähigkeit.',
        ]),
        RuleSection('Rollen', [
          'Merlin (gut): kennt die Bösen (außer Mordred), darf sich aber nicht '
              'verraten.',
          'Percival (gut, braucht Merlin): weiß, wer Merlin ist. Ist Morgana im '
              'Spiel, sieht er zwei Namen.',
          'Attentäter (böse, nur zusammen mit Merlin): versucht am Ende, '
              'Merlin zu finden.',
          'Morgana (böse, braucht Percival): erscheint Percival als Merlin.',
          'Mordred (böse): Merlin erkennt ihn nicht als böse.',
          'Oberon (böse): die anderen Bösen kennen ihn nicht, und er kennt sie '
              'nicht. Merlin sieht ihn jedoch.',
        ]),
        RuleSection('Ablauf einer Runde', [
          '1. Der Anführer bekommt das Handy. Er muss so viele Spieler für die '
              'Mission auswählen, wie sie verlangt. Er darf sich selbst wählen.',
          '2. Diskussion: Gemeinsam besprecht ihr, ob ihr das Team annehmt.',
          '3. Abstimmung: Alle stimmen gleichzeitig und offen ab. Es braucht '
              'eine Mehrheit, bei Gleichstand ist das Team abgelehnt. Bei einer '
              'Ablehnung geht die Führung weiter. Nach fünf Ablehnungen in '
              'Folge gewinnen die Bösen. Wird ein Team angenommen, wird der '
              'Ablehnungszähler zurückgesetzt.',
          '4. Mission: Die Teammitglieder geben geheim je eine Karte ab. Gute '
              'können nur Erfolg spielen, Böse Erfolg oder Fehlschlag. Ein '
              'Fehlschlag genügt zum Scheitern (außer bei der oben genannten '
              '4. Mission).',
          '5. Die Führung geht weiter, und die nächste Mission folgt.',
        ]),
        RuleSection('Spielende', [
          '3 gescheiterte Missionen: Die Bösen gewinnen.',
          '5 abgelehnte Teams in Folge: Die Bösen gewinnen.',
          '3 gelungene Missionen: Es folgt das Attentat. Die Bösen geben sich '
              'zu erkennen, dürfen aber nicht mehr sprechen: Der Attentäter '
              'nennt allein einen Spieler. Ist es Merlin, gewinnen die Bösen, '
              'sonst die Guten.',
          'Ohne Merlin und Attentäter gibt es kein Attentat: Nach 3 gelungenen '
              'Missionen gewinnen die Guten.',
        ]),
        RuleSection('Die App benutzen', [
          'Geheime Informationen (Rolle, Missionskarte) sind nur für den '
              'Spieler, dessen Name auf dem Bildschirm steht. Sie erscheinen '
              'nach dem Tippen auf die Taste. „Verbergen“ dreht sie wieder um, '
              '„Gemerkt, weitergeben“ geht zum nächsten Spieler.',
          'Nach einer Mission wird nur die Zahl der Erfolgs- und '
              'Fehlschlag-Karten gezeigt, nie, wer welche abgegeben hat.',
          '„Rückgängig“ macht den letzten öffentlichen Schritt rückgängig. '
              'Nach dem Abgeben einer Missionskarte und nach dem Attentat geht '
              'das nicht.',
          'Das Spiel wird automatisch gespeichert und kann nach dem Schließen '
              'fortgesetzt werden.',
        ]),
      ];
}
