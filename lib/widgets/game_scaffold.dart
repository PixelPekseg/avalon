import 'package:flutter/material.dart';

import '../l10n/app_strings.dart';
import '../screens/rulebook_screen.dart';
import 'app_scope.dart';

/// Common frame for every in-game screen: title, undo, rulebook and a menu to
/// leave the game, plus an optional bottom area for the main buttons.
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
        title: Text(s.quitToMenu),
        content: Text(s.quitToMenuMessage),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(s.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(s.yes),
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

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: Text(title),
        actions: [
          if (canUndo)
            IconButton(
              tooltip: s.undo,
              icon: const Icon(Icons.undo),
              onPressed: () => AppScope.read(context).undo(),
            ),
          IconButton(
            tooltip: s.rulebook,
            icon: const Icon(Icons.menu_book),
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
      ),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(child: body),
            if (bottom != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                child: bottom,
              ),
          ],
        ),
      ),
    );
  }
}
