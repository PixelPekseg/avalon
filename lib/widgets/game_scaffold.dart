import 'package:flutter/material.dart';

import '../l10n/app_strings.dart';
import '../screens/rulebook_screen.dart';
import '../theme/app_theme.dart';
import 'app_scope.dart';
import 'dark_scaffold.dart';
import 'language_menu.dart';

/// Frame for every in-game screen: title, undo, language, rulebook and a
/// button to leave the game, plus an optional bottom area for the main buttons.
class GameScaffold extends StatelessWidget {
  const GameScaffold({
    super.key,
    required this.title,
    required this.body,
    this.bottom,
  });

  final String title;
  final Widget body;
  final Widget? bottom;

  Future<void> _quit(BuildContext context) async {
    final s = AppStrings.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(caps(s.quitToMenu)),
        content: Text(s.quitToMenuMessage),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(caps(s.cancel)),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(caps(s.yes)),
          ),
        ],
      ),
    );
    if (confirmed == true && context.mounted) {
      Navigator.of(context).popUntil((route) => route.isFirst);
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(context);
    final controller = AppScope.of(context);
    final canUndo = controller.game?.canUndo ?? false;

    return DarkScaffold(
      showBack: false,
      title: title,
      actions: [
        if (canUndo)
          IconButton(
            tooltip: s.undo,
            icon: const Icon(Icons.undo),
            onPressed: () => AppScope.read(context).undo(),
          ),
        const LanguageMenu(compact: true),
        IconButton(
          tooltip: s.rulebook,
          icon: const Icon(Icons.menu_book_outlined),
          onPressed: () => Navigator.of(context).push(
            MaterialPageRoute<void>(builder: (_) => const RulebookScreen()),
          ),
        ),
        IconButton(
          tooltip: s.quitToMenu,
          icon: const Icon(Icons.home_outlined),
          onPressed: () => _quit(context),
        ),
      ],
      body: body,
      bottom: bottom,
    );
  }
}
