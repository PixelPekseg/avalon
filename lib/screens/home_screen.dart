import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../l10n/app_strings.dart';
import '../theme/app_theme.dart';
import '../widgets/app_scope.dart';
import '../widgets/dark_scaffold.dart';
import '../widgets/design.dart';
import 'game_screen.dart';
import 'role_selection_screen.dart';
import 'rulebook_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  Future<void> _newGame(BuildContext context) async {
    final controller = AppScope.read(context);
    final s = AppStrings.of(context);
    if (controller.hasUnfinishedGame) {
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(caps(s.discardGameTitle)),
          content: Text(s.discardGameMessage),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: Text(caps(s.cancel)),
            ),
            TextButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: Text(caps(s.newGame)),
            ),
          ],
        ),
      );
      if (confirmed != true || !context.mounted) return;
    }
    await Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => const RoleSelectionScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(context);
    final controller = AppScope.of(context);
    final unfinished = controller.hasUnfinishedGame;

    void openGame() => Navigator.of(context).push(
          MaterialPageRoute<void>(builder: (_) => const GameScreen()),
        );
    void openRules() => Navigator.of(context).push(
          MaterialPageRoute<void>(builder: (_) => const RulebookScreen()),
        );

    return DarkScaffold(
      showBack: false,
      actions: const [_LanguageMenu()],
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 28),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Center(child: _Medallion()),
                const SizedBox(height: 22),
                Text(
                  caps(s.appTitle),
                  textAlign: TextAlign.center,
                  style: AppText.display(34, weight: 600, spacing: 4),
                ),
                const SizedBox(height: 4),
                Text(
                  s.appSubtitle,
                  textAlign: TextAlign.center,
                  style: AppText.body(16, color: AppColors.steel, italic: true),
                ),
                const SuitDivider(),
              ],
            ),
          ),
        ),
      ),
      bottom: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: ButtonStack(
            children: [
              if (unfinished)
                SlantButton(label: s.continueGame, onPressed: openGame),
              SlantButton(
                label: s.newGame,
                primary: !unfinished,
                onPressed: () => _newGame(context),
              ),
              SlantButton(
                label: s.rulebook,
                primary: false,
                onPressed: openRules,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Diamond emblem with crossed swords and the four suits around it.
class _Medallion extends StatelessWidget {
  const _Medallion();

  @override
  Widget build(BuildContext context) {
    const size = 168.0;
    const suitStyle = TextStyle(fontSize: 22, color: AppColors.steelLight);
    final redStyle = suitStyle.copyWith(color: AppColors.crimson);

    return SizedBox.square(
      dimension: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Transform.rotate(
            angle: math.pi / 4,
            child: Container(
              width: 96,
              height: 96,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color(0xFF1B1D21), Color(0xFF0D0D0F)],
                ),
                border: Border.all(color: AppColors.lineStrong),
                boxShadow: const [
                  BoxShadow(
                      color: Colors.black54,
                      blurRadius: 20,
                      offset: Offset(0, 8)),
                ],
              ),
              padding: const EdgeInsets.all(8),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  border: Border.all(
                      color: AppColors.crimson.withValues(alpha: 0.6)),
                ),
              ),
            ),
          ),
          const Text(Suits.crown,
              style: TextStyle(fontSize: 46, color: Colors.white)),
          const Align(
              alignment: Alignment.topCenter,
              child: Text(Suits.spade, style: suitStyle)),
          Align(
              alignment: Alignment.centerRight,
              child: Text(Suits.heart, style: redStyle)),
          const Align(
              alignment: Alignment.bottomCenter,
              child: Text(Suits.club, style: suitStyle)),
          Align(
              alignment: Alignment.centerLeft,
              child: Text(Suits.diamond, style: redStyle)),
        ],
      ),
    );
  }
}

class _LanguageMenu extends StatelessWidget {
  const _LanguageMenu();

  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(context);
    final current = Localizations.localeOf(context).languageCode;
    return PopupMenuButton<Locale>(
      tooltip: s.language,
      // The current language code in a thin frame instead of a globe icon.
      child: Padding(
        padding: const EdgeInsets.all(8),
        child: Container(
          padding: const EdgeInsets.fromLTRB(10, 5, 8, 5),
          decoration: BoxDecoration(
            color: AppColors.panel.withValues(alpha: 0.6),
            border: Border.all(color: AppColors.lineStrong),
          ),
          child: Text(
            current.toUpperCase(),
            style: AppText.display(13, color: AppColors.steelLight, spacing: 2),
          ),
        ),
      ),
      onSelected: (locale) => AppScope.read(context).setLocale(locale),
      itemBuilder: (context) => [
        for (final locale in AppStrings.supportedLocales)
          CheckedPopupMenuItem<Locale>(
            value: locale,
            checked: locale.languageCode == current,
            child: Text(AppStrings.forLocale(locale).languageName),
          ),
      ],
    );
  }
}
