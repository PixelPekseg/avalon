import 'package:flutter/material.dart';

import '../l10n/app_strings.dart';
import '../models/rules.dart';
import '../theme/app_theme.dart';
import '../widgets/dark_scaffold.dart';
import '../widgets/design.dart';

class RulebookScreen extends StatelessWidget {
  const RulebookScreen({super.key});

  static const _suits = [Suits.spade, Suits.heart, Suits.club, Suits.diamond];

  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(context);
    final sections = s.rulebookSections;

    return DarkScaffold(
      title: s.rulebook,
      body: ListView.builder(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
        itemCount: sections.length,
        itemBuilder: (context, i) {
          final section = sections[i];
          final suit = _suits[i % _suits.length];
          final red = suit == Suits.heart || suit == Suits.diamond;
          return Padding(
            padding: const EdgeInsets.only(top: 22),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(suit,
                        style: TextStyle(
                          fontSize: 16,
                          color: red ? AppColors.crimson : AppColors.steelLight,
                        )),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(caps(section.title),
                          style: AppText.display(18, spacing: 3)),
                    ),
                  ],
                ),
                Container(
                  height: 1,
                  margin: const EdgeInsets.only(top: 8, bottom: 10),
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                        colors: [AppColors.crimson, Colors.transparent]),
                  ),
                ),
                if (section.sizeTable) const _SizeTable(),
                for (final paragraph in section.paragraphs)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Text(paragraph,
                        style: AppText.body(16, color: AppColors.steelLight)),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}

/// Good and evil players and the five mission team sizes for every player
/// count, taken straight from the rule tables. The mission columns share a
/// two-level header: "Missions" above the mission numbers.
class _SizeTable extends StatelessWidget {
  const _SizeTable();

  // Relative column widths: players, good, evil, then each mission.
  static const _playersFlex = 14;
  static const _goodFlex = 11;
  static const _evilFlex = 12;
  static const _missionFlex = 9;

  static const _line = BorderSide(color: AppColors.line);

  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(context);
    final header = AppText.display(12, color: AppColors.steel, spacing: 0.5);
    final value = AppText.body(16, color: AppColors.steelLight);

    Widget cell(String text, TextStyle style,
            {bool right = true, bool bottom = false}) =>
        Container(
          alignment: Alignment.center,
          padding: const EdgeInsets.symmetric(horizontal: 3, vertical: 7),
          decoration: BoxDecoration(
            border: Border(
              right: right ? _line : BorderSide.none,
              bottom: bottom ? _line : BorderSide.none,
            ),
          ),
          child: Text(text, textAlign: TextAlign.center, style: style),
        );

    Widget row(List<Widget> cells, {bool last = false}) => Container(
          decoration: BoxDecoration(
            border: Border(bottom: last ? BorderSide.none : _line),
          ),
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: cells,
            ),
          ),
        );

    final headerRow = Container(
      decoration: const BoxDecoration(
        color: Color(0x1FC3142F),
        border: Border(bottom: _line),
      ),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
                flex: _playersFlex, child: cell(s.sizeTablePlayers, header)),
            Expanded(flex: _goodFlex, child: cell(s.sizeTableGood, header)),
            Expanded(flex: _evilFlex, child: cell(s.sizeTableEvil, header)),
            Expanded(
              flex: _missionFlex * missionCount,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  cell(s.sizeTableMissions, header, right: false, bottom: true),
                  Expanded(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        for (var m = 1; m <= missionCount; m++)
                          Expanded(
                            child: cell(s.sizeTableMission(m), header,
                                right: m < missionCount),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        border: Border.all(color: AppColors.lineStrong),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          headerRow,
          for (var players = minPlayers; players <= maxPlayers; players++)
            row(
              [
                Expanded(
                  flex: _playersFlex,
                  child: cell('$players',
                      AppText.display(16, weight: 600, color: AppColors.text)),
                ),
                Expanded(
                  flex: _goodFlex,
                  child: cell('${goodCountFor(players)}', value),
                ),
                Expanded(
                  flex: _evilFlex,
                  child: cell('${evilCountFor(players)}',
                      AppText.body(16, color: AppColors.crimson)),
                ),
                for (var m = 0; m < missionCount; m++)
                  Expanded(
                    flex: _missionFlex,
                    child: cell(
                      '${missionSizesFor(players)[m]}'
                      '${failsRequired(players, m) > 1 ? '*' : ''}',
                      value,
                      right: m < missionCount - 1,
                    ),
                  ),
              ],
              last: players == maxPlayers,
            ),
        ],
      ),
    );
  }
}
