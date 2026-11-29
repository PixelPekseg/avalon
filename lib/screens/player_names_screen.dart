import 'package:flutter/material.dart';

import '../l10n/app_strings.dart';
import '../models/game.dart';
import '../models/game_options.dart';
import '../models/rules.dart';
import '../theme/app_theme.dart';
import '../widgets/app_scope.dart';
import '../widgets/dark_scaffold.dart';
import '../widgets/design.dart';
import 'game_screen.dart';

/// Second setup step: pick players from saved names or add new ones.
class PlayerNamesScreen extends StatefulWidget {
  const PlayerNamesScreen({super.key, required this.options});

  final GameOptions options;

  @override
  State<PlayerNamesScreen> createState() => _PlayerNamesScreenState();
}

class _PlayerNamesScreenState extends State<PlayerNamesScreen> {
  final _nameController = TextEditingController();
  final _nameFocus = FocusNode();
  List<String> _players = [];
  bool _initialized = false;
  bool _starting = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {
      _players = AppScope.read(context).lastPlayers.toList();
      _initialized = true;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _nameFocus.dispose();
    super.dispose();
  }

  bool _contains(String name) =>
      _players.any((p) => p.toLowerCase() == name.toLowerCase());

  void _addPlayer(String raw) {
    final name = raw.trim();
    if (name.isEmpty || _players.length >= maxPlayers) return;
    if (_contains(name)) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
            SnackBar(content: Text(AppStrings.of(context).nameAlreadyAdded)));
      return;
    }
    setState(() => _players.add(name));
  }

  void _removePlayer(String name) =>
      setState(() => _players.removeWhere((p) => p == name));

  void _submitNewName() {
    _addPlayer(_nameController.text);
    _nameController.clear();
    _nameFocus.requestFocus();
  }

  Future<void> _confirmForget(String name) async {
    final s = AppStrings.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        content: Text(s.deleteSavedNameMessage(name)),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(s.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(s.delete),
          ),
        ],
      ),
    );
    if (confirmed == true && mounted) {
      await AppScope.read(context).forgetName(name);
    }
  }

  Future<void> _start() async {
    setState(() => _starting = true);
    await AppScope.read(context).startGame(_players, widget.options);
    if (!mounted) return;
    await Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute<void>(builder: (_) => const GameScreen()),
      (route) => route.isFirst,
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(context);
    final controller = AppScope.of(context);
    final knownNames = controller.knownNames;
    final error = validateSetup(_players, widget.options);
    final count = _players.length;
    final isFull = count >= maxPlayers;

    String status =
        s.playerCountStatus(count, showRange: !isValidPlayerCount(count));
    if (isValidPlayerCount(count)) {
      status += ' · ${s.teamSplit(goodCountFor(count), evilCountFor(count))}';
    }
    String? errorText;
    if (error != null && error != SetupError.invalidPlayerCount) {
      errorText = s.setupErrorMessage(
        error,
        count,
        isValidPlayerCount(count) ? GameOptions.maxSpecialEvil(count) : 0,
      );
    }

    return DarkScaffold(
      title: s.playersTitle,
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
        children: [
          if (knownNames.isNotEmpty) ...[
            Text(caps(s.savedNames),
                style: AppText.kicker(color: AppColors.steel)),
            const SizedBox(height: 4),
            Text(s.savedNamesHint,
                style: AppText.body(14, color: AppColors.muted, italic: true)),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final name in knownNames)
                  GestureDetector(
                    onLongPress: () => _confirmForget(name),
                    child: FilterChip(
                      label: Text(name),
                      selected: _contains(name),
                      onSelected: (selected) {
                        if (selected) {
                          _addPlayer(name);
                        } else {
                          setState(() => _players.removeWhere(
                              (p) => p.toLowerCase() == name.toLowerCase()));
                        }
                      },
                    ),
                  ),
              ],
            ),
            const SuitDivider(),
          ],
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _nameController,
                  focusNode: _nameFocus,
                  enabled: !isFull,
                  style: AppText.display(18, spacing: 1),
                  textCapitalization: TextCapitalization.words,
                  textInputAction: TextInputAction.done,
                  decoration: InputDecoration(labelText: s.newNameHint),
                  onSubmitted: (_) => _submitNewName(),
                ),
              ),
              const SizedBox(width: 10),
              SizedBox(
                width: 56,
                height: 56,
                child: Material(
                  color: isFull ? AppColors.steelDark : AppColors.crimson,
                  child: IconButton(
                    tooltip: s.addName,
                    color: Colors.white,
                    onPressed: isFull ? null : _submitNewName,
                    icon: const Icon(Icons.person_add),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (_players.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Text(s.noPlayersYet,
                  style:
                      AppText.body(15, color: AppColors.muted, italic: true)),
            ),
          for (var i = 0; i < _players.length; i++)
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              // The row's own Material: a ListTile background is otherwise
              // painted on the page's Material, outside the list's clipping,
              // and shows through the buttons below when the list scrolls.
              child: Material(
                color: AppColors.panel,
                shape: Border.all(color: AppColors.line),
                child: ListTile(
                  leading: SuitGem(label: '${i + 1}', size: 34),
                  title: Text(_players[i]),
                  trailing: IconButton(
                    tooltip: s.removePlayerTooltip,
                    icon: const Icon(Icons.close),
                    onPressed: () => _removePlayer(_players[i]),
                  ),
                ),
              ),
            ),
        ],
      ),
      bottom: ButtonStack(
        header: Column(
          children: [
            Text(status,
                textAlign: TextAlign.center,
                style: AppText.display(14, color: AppColors.steel, spacing: 1)),
            if (errorText != null)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(
                  errorText,
                  textAlign: TextAlign.center,
                  style: AppText.body(14, color: AppColors.crimsonSoft),
                ),
              ),
          ],
        ),
        children: [
          SlantButton(
            label: s.startGame,
            onPressed: error == null && !_starting ? _start : null,
          ),
        ],
      ),
    );
  }
}
