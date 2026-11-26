import 'package:flutter/material.dart';

import '../l10n/app_strings.dart';
import '../models/game.dart';
import '../models/game_options.dart';
import '../models/rules.dart';
import '../widgets/app_scope.dart';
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
    final theme = Theme.of(context);
    final controller = AppScope.of(context);
    final knownNames = controller.knownNames;
    final error = validateSetup(_players, widget.options);
    final count = _players.length;
    final isFull = count >= maxPlayers;

    String status = s.playerCountStatus(count);
    if (isValidPlayerCount(count)) {
      status += ' · ${s.teamSplit(goodCountFor(count), evilCountFor(count))}';
    }
    String? errorText;
    if (error != null && error != SetupError.invalidPlayerCount) {
      errorText = s.setupErrorMessage(
        error,
        count,
        isValidPlayerCount(count) ? GameOptions.maxOptionalEvil(count) : 0,
      );
    }

    return Scaffold(
      appBar: AppBar(title: Text(s.playersTitle)),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(vertical: 8),
                children: [
                  if (knownNames.isNotEmpty) ...[
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
                      child: Text(s.savedNames,
                          style: theme.textTheme.titleMedium),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Text(s.savedNamesHint,
                          style: theme.textTheme.bodySmall),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 8),
                      child: Wrap(
                        spacing: 8,
                        runSpacing: 4,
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
                                    setState(() => _players.removeWhere((p) =>
                                        p.toLowerCase() == name.toLowerCase()));
                                  }
                                },
                              ),
                            ),
                        ],
                      ),
                    ),
                    const Divider(),
                  ],
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                    child: Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _nameController,
                            focusNode: _nameFocus,
                            enabled: !isFull,
                            textCapitalization: TextCapitalization.words,
                            textInputAction: TextInputAction.done,
                            decoration: InputDecoration(
                              labelText: s.newNameHint,
                              border: const OutlineInputBorder(),
                            ),
                            onSubmitted: (_) => _submitNewName(),
                          ),
                        ),
                        const SizedBox(width: 8),
                        IconButton.filled(
                          tooltip: s.addName,
                          onPressed: isFull ? null : _submitNewName,
                          icon: const Icon(Icons.person_add),
                        ),
                      ],
                    ),
                  ),
                  if (_players.isEmpty)
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: Text(s.noPlayersYet,
                          style: theme.textTheme.bodyMedium),
                    ),
                  for (var i = 0; i < _players.length; i++)
                    ListTile(
                      leading: CircleAvatar(child: Text('${i + 1}')),
                      title: Text(_players[i]),
                      trailing: IconButton(
                        tooltip: s.removePlayerTooltip,
                        icon: const Icon(Icons.close),
                        onPressed: () => _removePlayer(_players[i]),
                      ),
                    ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(status, textAlign: TextAlign.center),
                  if (errorText != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Text(
                        errorText,
                        textAlign: TextAlign.center,
                        style: TextStyle(color: theme.colorScheme.error),
                      ),
                    ),
                  const SizedBox(height: 8),
                  FilledButton.icon(
                    onPressed: error == null && !_starting ? _start : null,
                    icon: const Icon(Icons.play_arrow),
                    label: Text(s.startGame),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
