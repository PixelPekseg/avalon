import 'package:flutter/material.dart';

import '../l10n/app_strings.dart';
import '../widgets/app_scope.dart';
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
          title: Text(s.discardGameTitle),
          content: Text(s.discardGameMessage),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: Text(s.cancel),
            ),
            TextButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: Text(s.newGame),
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
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(actions: const [_LanguageMenu()]),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Icon(Icons.shield_moon_outlined,
                      size: 96, color: theme.colorScheme.primary),
                  const SizedBox(height: 16),
                  Text(
                    s.appTitle,
                    style: theme.textTheme.displaySmall
                        ?.copyWith(fontWeight: FontWeight.bold),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    s.appSubtitle,
                    style: theme.textTheme.bodyLarge,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 48),
                  if (controller.hasUnfinishedGame) ...[
                    FilledButton.icon(
                      onPressed: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                            builder: (_) => const GameScreen()),
                      ),
                      icon: const Icon(Icons.play_arrow),
                      label: Text(s.continueGame),
                    ),
                    const SizedBox(height: 12),
                    OutlinedButton.icon(
                      onPressed: () => _newGame(context),
                      icon: const Icon(Icons.add),
                      label: Text(s.newGame),
                    ),
                  ] else
                    FilledButton.icon(
                      onPressed: () => _newGame(context),
                      icon: const Icon(Icons.play_arrow),
                      label: Text(s.newGame),
                    ),
                  const SizedBox(height: 12),
                  OutlinedButton.icon(
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                          builder: (_) => const RulebookScreen()),
                    ),
                    icon: const Icon(Icons.menu_book),
                    label: Text(s.rulebook),
                  ),
                ],
              ),
            ),
          ),
        ),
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
      icon: const Icon(Icons.language),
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
