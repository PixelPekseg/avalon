import '../models/game_options.dart';
import '../models/game_state.dart';
import '../models/role.dart';
import 'app_strings.dart';

class HuStrings extends AppStrings {
  const HuStrings();

  @override
  String get languageName => 'Magyar';

  // General
  @override
  String get appTitle => 'Avalon';
  @override
  String get next => 'Tovább';
  @override
  String get cancel => 'Mégse';
  @override
  String get close => 'Bezár';
  @override
  String get yes => 'Igen';
  @override
  String get delete => 'Törlés';
  @override
  String get language => 'Nyelv';

  // Home
  @override
  String get newGame => 'Új játék';
  @override
  String get continueGame => 'Játék folytatása';
  @override
  String get rulebook => 'Szabálykönyv';
  @override
  String get discardGameTitle => 'Új játék?';
  @override
  String get discardGameMessage =>
      'Van egy félbehagyott játék. Ha újat kezdesz, az elvész.';

  // Roles
  @override
  String teamName(Team team) => switch (team) {
        Team.good => 'Jók',
        Team.evil => 'Gonoszok',
      };

  @override
  String roleName(Role role) => switch (role) {
        Role.merlin => 'Merlin',
        Role.percival => 'Percival',
        Role.loyalServant => 'Artúr hű szolgája',
        Role.assassin => 'Orgyilkos',
        Role.morgana => 'Morgana',
        Role.mordred => 'Mordred',
        Role.oberon => 'Oberon',
        Role.minion => 'Mordred csatlósa',
      };

  @override
  String roleDescription(Role role) => switch (role) {
        Role.merlin => 'Jó. Tudja, kik a gonoszok (Mordredet kivéve). '
            'Nem árulhatja el magát: ha a végén az Orgyilkos leleplezi, '
            'a jók veszítenek.',
        Role.percival => 'Jó. Látja, ki Merlin. Ha Morgana is játékban van, '
            'két nevet lát, és nem tudja, melyikük az igazi.',
        Role.loyalServant => 'Jó. Nincs különleges tudása, a nyomozásra és '
            'a szavazásra támaszkodik.',
        Role.assassin => 'Gonosz. Ha a jók nyernének, megnevezi, szerinte ki '
            'Merlin. Ha eltalálja, a gonoszok nyernek.',
        Role.morgana => 'Gonosz. Percival előtt Merlinnek látszik.',
        Role.mordred => 'Gonosz. Merlin nem látja gonosznak.',
        Role.oberon => 'Gonosz, de a többi gonosz nem tud róla, és ő sem '
            'ismeri őket. Merlin viszont látja.',
        Role.minion => 'Gonosz. Egyszerű szolga, nincs különleges képessége.',
      };

  // Role selection
  @override
  String get roleSelectionTitle => 'Szerepek';
  @override
  String get roleSelectionIntro =>
      'Válaszd ki, mely szerepek legyenek a játékban. A többiek egyszerű '
      'jók és gonoszok lesznek.';
  @override
  String get alwaysInGame => 'A többiek';
  @override
  String get optionalRoles => 'Választható szerepek';
  @override
  String get merlinAssassinPair => 'Merlin és az Orgyilkos';
  @override
  String get merlinAssassinNote => 'Csak együtt vehetőek igénybe.';
  @override
  String get percivalNote => 'Merlin nélkül nem vehető be.';
  @override
  String get morganaNote => 'Percival nélkül nem vehető be.';
  @override
  String get optionalEvilLimitNote =>
      'Különleges gonosz szerep (Orgyilkos, Morgana, Mordred, Oberon): '
      '5–6 főnél legfeljebb 2, 7–9 főnél 3, 10 főnél 4.';
  @override
  String get continueToPlayers => 'Tovább a játékosokhoz';
  @override
  String get roleInfoTooltip => 'Mit tud ez a szerep?';

  // Players
  @override
  String get playersTitle => 'Játékosok';
  @override
  String playerCountStatus(int count, {required bool showRange}) =>
      showRange ? '$count játékos (5–10 kell)' : '$count játékos';
  @override
  String teamSplit(int good, int evil) => '$good jó, $evil gonosz';
  @override
  String get savedNames => 'Korábbi nevek';
  @override
  String get savedNamesHint =>
      'Érintsd meg a nevet a hozzáadáshoz. Hosszan nyomva törölheted.';
  @override
  String get newNameHint => 'Új név';
  @override
  String get addName => 'Hozzáad';
  @override
  String get noPlayersYet => 'Még nincs játékos.';
  @override
  String get removePlayerTooltip => 'Eltávolítás';
  @override
  String deleteSavedNameMessage(String name) =>
      'Törlöd a(z) „$name” nevet a korábbi nevek közül?';
  @override
  String get nameAlreadyAdded => 'Ez a név már szerepel.';
  @override
  String get startGame => 'Játék indítása';
  @override
  String setupErrorMessage(SetupError error, int playerCount, int maxSpecial) =>
      switch (error) {
        SetupError.invalidPlayerCount => '5–10 játékos kell.',
        SetupError.tooManySpecialEvilRoles =>
          '$playerCount játékosnál legfeljebb $maxSpecial különleges '
              'gonosz szerep lehet. Lépj vissza, és kapcsolj ki egyet.',
        SetupError.percivalWithoutMerlin =>
          'Percivalhoz Merlin is kell. Lépj vissza, és kapcsold be.',
        SetupError.morganaWithoutPercival =>
          'Morganához Percival is kell. Lépj vissza, és kapcsold be.',
        SetupError.duplicateNames => 'Két játékosnak nem lehet ugyanaz a neve.',
        SetupError.emptyName => 'Minden játékosnak kell név.',
      };

  // Passing the phone
  @override
  String get passPhoneTo => 'Add át a telefont:';
  @override
  String onlyPlayerMayLook(String name) =>
      'Csak $name nézze a képernyőt, amikor megérinti a gombot.';
  @override
  String iAmPlayer(String name) => 'Én vagyok $name';
  @override
  String get hide => 'Elrejt';
  @override
  String get passOn => 'Megjegyeztem, továbbadom';

  // Role reveal
  @override
  String get yourRole => 'A szereped';
  @override
  String yourTeam(Team team) => team == Team.good
      ? 'A jók csapatában vagy.'
      : 'A gonoszok csapatában vagy.';
  @override
  String get knowledgeEvilPlayers => 'A gonoszok:';
  @override
  String get knowledgeMerlin => 'Merlin:';
  @override
  String get knowledgeMerlinCandidates =>
      'Merlin és Morgana (nem tudod, melyik melyik):';
  @override
  String get knowledgeEvilTeammates => 'A gonosz társaid:';
  @override
  String get knowledgeNoTeammates => 'Nem ismersz más gonoszt.';
  @override
  String revealProgress(int current, int total) => '$current / $total';

  // Board
  @override
  String get boardTitle => 'Játéktábla';
  @override
  String missionNumber(int number) => '$number.';
  @override
  String teamSizeShort(int size) => '$size fő';
  @override
  String get twoFailsNeeded => '2 kudarc kell';
  @override
  String rejections(int count, int max) => 'Elutasítások: $count / $max';
  @override
  String get rejectionsLabel => 'Elutasítások';
  @override
  String get leaderTitle => 'Vezér';
  @override
  String boardInstruction(int teamSize, String leader, String button) =>
      'A következő küldetésre $teamSize embert kell küldenetek. $leader '
      'jelölje ki őket, majd nyomjon a „$button” gombra.';
  @override
  String currentLeader(String name) => 'Vezér: $name';
  @override
  String get proposeTeam => 'Csapatjelölés';
  @override
  String get history => 'Előzmények';

  // Team selection
  @override
  String get teamSelectionTitle => 'Csapatjelölés';
  @override
  String chooseTeam(String leader, int size) =>
      '$leader, jelölj ki $size játékost a küldetésre!';
  @override
  String selectedCount(int selected, int required) =>
      '$selected / $required kijelölve';
  @override
  String get toVote => 'Szavazásra';

  // Vote
  @override
  String get voteTitle => 'Szavazás';
  @override
  String get voteInstructions =>
      'Szavazzatok a csapatról!\n(Az elfogadáshoz többség kell.)';
  @override
  String get proposedTeam => 'A jelölt csapat';
  @override
  String get teamApproved => 'Csapat megválasztva';
  @override
  String get teamRejected => 'Csapat elutasítva';
  @override
  String get lastChanceWarning =>
      'Figyelem: ha ezt a csapatot is elutasítjátok, a gonoszok nyernek!';
  @override
  String get missionStarts => 'Indulhat a küldetés.';
  @override
  String leadPassesTo(String name) => 'A vezérség továbbszáll: $name';
  @override
  String get fifthRejection => 'Ez volt az ötödik elutasítás egymás után.';

  // Mission
  @override
  String missionTitle(int number) => '$number. küldetés';
  @override
  String get chooseCard => 'Válassz lapot';
  @override
  String get success => 'Siker';
  @override
  String get fail => 'Kudarc';
  @override
  String get goodCannotFail => 'Jóként csak Sikert adhatsz.';
  @override
  String get submitCard => 'Leadom';
  @override
  String cardsProgress(int played, int total) => '$played / $total lap leadva';

  // Mission result
  @override
  String get missionResultTitle => 'A küldetés eredménye';
  @override
  String get showResultHint =>
      'Tartsd úgy a telefont, hogy mindenki lássa. Az eredmények sorrendjét '
      'megkevertük.';
  @override
  String get showMissionResult => 'Küldetés eredménye';
  @override
  String resultSummary(int successes, int fails) =>
      '$successes siker, $fails kudarc';
  @override
  String get missionSucceeded => 'A küldetés sikerült';
  @override
  String get missionFailed => 'A küldetés elbukott';

  // Assassination
  @override
  String get assassinationTitle => 'Merénylet';
  @override
  String get assassinationIntro =>
      'A jók három küldetést nyertek. A gonoszok most felfedik magukat, de '
      'már nem beszélhetnek: az Orgyilkosnak egyedül kell döntenie.';
  @override
  String get evilPlayersAre => 'A gonoszok:';
  @override
  String assassinChooses(String assassin) =>
      '$assassin (Orgyilkos), kit nevezel meg Merlinnek?';
  @override
  String confirmAssassination(String target) =>
      'Biztosan $target a célpont? Ez nem vonható vissza.';
  @override
  String get assassinate => 'Megnevezem';
  @override
  String get assassinTargetKicker => 'Az Orgyilkos célpontja';
  @override
  String get isThisMerlin => 'Ő Merlin?';
  @override
  String get tapToRevealAll => 'Érintsd meg az összes lap felfordításához';

  // Game over
  @override
  String winnerTitle(Team team) =>
      team == Team.good ? 'A jók nyertek!' : 'A gonoszok nyertek!';
  @override
  String endReasonText(EndReason reason, String? assassinTarget) =>
      switch (reason) {
        EndReason.threeFailedMissions => 'Három küldetés elbukott.',
        EndReason.fiveRejections => 'Öt csapatot utasítottatok el egymás után.',
        EndReason.merlinAssassinated =>
          'Az Orgyilkos leleplezte Merlint: $assassinTarget.',
        EndReason.assassinMissed =>
          'Az Orgyilkos tévedett: $assassinTarget nem Merlin.',
        EndReason.threeSuccessfulMissions => 'Három küldetés sikerült.',
      };
  @override
  String get allRoles => 'Szerepek';
  @override
  String get playAgain => 'Új játék ugyanezekkel';
  @override
  String get mainMenu => 'Főmenü';

  // History
  @override
  String get noHistory => 'Még nincs előzmény.';
  @override
  String leaderLabel(String name) => 'Vezér: $name';
  @override
  String get approvedTag => 'megválasztva';
  @override
  String get rejectedTag => 'elutasítva';

  // In-game menu
  @override
  String get undo => 'Visszavonás';
  @override
  String get quitToMenu => 'Kilépés a főmenübe';
  @override
  String get quitToMenuMessage =>
      'A játék mentve marad, a főmenüből bármikor folytathatod.';

  // Rulebook
  @override
  String get sizeTablePlayers => 'Játékosok száma';
  @override
  String get sizeTableGood => 'Jó csapat';
  @override
  String get sizeTableEvil => 'Gonosz csapat';
  @override
  String get sizeTableMissions => 'Küldetések';
  @override
  String sizeTableMission(int number) => '$number.';
  @override
  List<RuleSection> get rulebookSections => const [
        RuleSection('A játék lényege', [
          '5–10 játékos, két csapat. A jók (Artúr hű szolgái) azt akarják, '
              'hogy a küldetések sikerüljenek, a gonoszok (Mordred csatlósai) '
              'titokban szabotálják őket.',
          'A gonoszok ismerik egymást, a jók nem tudják, ki kicsoda. Öt '
              'küldetés van: a jók nyernek, ha 3 küldetés sikeresen zárul, a '
              'gonoszok, ha 3-at szabotálnak. '
              'A jóknak a végén még túl kell élniük a merényletet is.',
        ]),
        RuleSection(
          'Létszámok',
          [
            'Hány jó és hány gonosz van, és az 1–5. küldetésre hány játékost '
                'kell küldeni.',
            '* 7 vagy több játékosnál a 4. küldetés csak 2 kudarc lappal bukik '
                'el.',
          ],
          sizeTable: true,
        ),
        RuleSection('Csapatok', [
          'Artúr hű szolgái (jók): azt akarják, hogy a küldetések '
              'sikerüljenek, de nem tudják, ki kicsoda. Aki nem kap különleges '
              'szerepet, egyszerű hű szolga, nincs különleges tudása.',
          'Mordred csatlósai (gonoszok): titokban szabotálják a küldetéseket, '
              'és ismerik egymást (Oberont kivéve). Aki nem kap különleges '
              'szerepet, egyszerű csatlós, nincs különleges képessége.',
        ]),
        RuleSection('Szerepek', [
          'Merlin (jó): tudja, kik a gonoszok (Mordredet kivéve), de nem '
              'árulhatja el magát.',
          'Percival (jó, Merlin kell hozzá): látja, ki Merlin. Ha Morgana is '
              'játékban van, két nevet lát.',
          'Orgyilkos (gonosz, csak Merlinnel együtt): a végén megpróbálja '
              'kitalálni, ki Merlin.',
          'Morgana (gonosz, Percival kell hozzá): Percival előtt Merlinnek '
              'látszik.',
          'Mordred (gonosz): Merlin nem látja gonosznak.',
          'Oberon (gonosz): a többi gonosz nem tud róla, és ő sem ismeri '
              'őket. Merlin viszont látja.',
        ]),
        RuleSection('Egy kör menete', [
          '1. A vezér megkapja a telefont. Annyi embert kell jelölnie a '
              'küldetésre, ahányat az megkíván. Önmagát is jelölheti.',
          '2. Vita: közösen megvitatjátok, hogy elfogadjátok-e a csapatot.',
          '3. Szavazás: mindenki egyszerre, nyíltan szavaz. Többség kell, '
              'döntetlennél a csapat elutasítva. Elutasításnál a vezérség '
              'továbbszáll. Öt egymás utáni elutasítás után a gonoszok nyernek. '
              'Megválasztásnál az elutasítás-számláló nullázódik.',
          '4. Küldetés: a csapattagok titokban egy-egy lapot adnak le. A jó '
              'csak Sikert adhat, a gonosz Sikert vagy Kudarcot. Egy kudarc '
              'elég a bukáshoz (kivéve a fenti 4. küldetést).',
          '5. A vezérség továbbmegy, és jön a következő küldetés.',
        ]),
        RuleSection('A játék vége', [
          '3 bukott küldetés: a gonoszok nyernek.',
          '5 elutasított csapat egymás után: a gonoszok nyernek.',
          '3 sikeres küldetés: jön a merénylet. A gonoszok felfedik magukat, '
              'de már nem beszélhetnek: az Orgyilkos egyedül nevez meg egy '
              'játékost. Ha '
              'eltalálja Merlint, a gonoszok nyernek, ha nem, a jók.',
          'Ha Merlin és az Orgyilkos nincs játékban, nincs merénylet: '
              '3 sikeres küldetés után a jók nyernek.',
        ]),
        RuleSection('Az app használata', [
          'A titkos információt (szerep, küldetéslap) mindig csak az nézze, '
              'akinek a nevét a képernyő mutatja. A gomb megérintése után '
              'jelenik meg. Az „Elrejt” visszafordítja, a „Megjegyeztem, '
              'továbbadom” a következő játékosra lép.',
          'A küldetés után csak a siker és kudarc lapok száma látszik, az '
              'soha, hogy ki melyiket adta.',
          'A „Visszavonás” az utolsó nyilvános lépést vonja vissza. '
              'Küldetéslap leadása és a merénylet után nincs visszavonás.',
          'A játék automatikusan mentődik, bezárás után folytatható.',
        ]),
      ];
}
