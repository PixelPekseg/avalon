import 'package:flutter/material.dart';

import '../l10n/app_strings.dart';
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
