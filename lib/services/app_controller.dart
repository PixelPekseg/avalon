import 'dart:convert';

import 'package:flutter/widgets.dart';

import '../models/game.dart';
import '../models/game_options.dart';
import '../models/game_state.dart';
import 'app_storage.dart';

/// App-wide state: the current game, the chosen language, remembered player
/// names and the last setup. Every change is saved immediately.
class AppController extends ChangeNotifier {
  AppController(this._storage) {
    _load();
  }

  static const _gameKey = 'game';
  static const _localeKey = 'locale';
  static const _knownNamesKey = 'knownNames';
  static const _lastPlayersKey = 'lastPlayers';
  static const _lastOptionsKey = 'lastOptions';

  final AppStorage _storage;

  Game? _game;
  Locale? _locale;
  List<String> _knownNames = [];
  List<String> _lastPlayers = [];
  GameOptions _lastOptions = const GameOptions();

  Game? get game => _game;

  /// The language chosen by the user, or null to follow the device.
  Locale? get locale => _locale;

  /// Names entered in earlier games, alphabetically.
  List<String> get knownNames => List.unmodifiable(_knownNames);

  /// Players of the last started game, in the order they were added.
  List<String> get lastPlayers => List.unmodifiable(_lastPlayers);

  GameOptions get lastOptions => _lastOptions;

  /// Whether there is a game that can be continued from the main menu.
  bool get hasUnfinishedGame =>
      _game != null && _game!.state.phase != GamePhase.gameOver;

  void _load() {
    final localeCode = _storage.getString(_localeKey);
    _locale = localeCode == null ? null : Locale(localeCode);
    _knownNames = _storage.getStringList(_knownNamesKey) ?? [];
    _lastPlayers = _storage.getStringList(_lastPlayersKey) ?? [];

    final options = _storage.getString(_lastOptionsKey);
    if (options != null) {
      try {
        _lastOptions =
            GameOptions.fromJson(jsonDecode(options) as Map<String, dynamic>);
      } on Object {
        _lastOptions = const GameOptions();
      }
    }

    final saved = _storage.getString(_gameKey);
    if (saved != null) {
      try {
        _game = Game.fromJson(jsonDecode(saved) as Map<String, dynamic>);
      } on Object catch (e) {
        // A corrupt or outdated save must not stop the app from starting.
        debugPrint('Could not restore saved game: $e');
        _game = null;
        _storage.remove(_gameKey);
      }
    }
  }

  Future<void> setLocale(Locale? locale) async {
    _locale = locale;
    notifyListeners();
    if (locale == null) {
      await _storage.remove(_localeKey);
    } else {
      await _storage.setString(_localeKey, locale.languageCode);
    }
  }

  /// Remembers the role choice made on the role selection screen.
  Future<void> setLastOptions(GameOptions options) async {
    _lastOptions = options;
    notifyListeners();
    await _storage.setString(_lastOptionsKey, jsonEncode(options.toJson()));
  }

  Future<void> forgetName(String name) async {
    _knownNames.remove(name);
    notifyListeners();
    await _storage.setStringList(_knownNamesKey, _knownNames);
  }

  /// Starts a new game, replacing any saved one, and remembers the names.
  Future<void> startGame(List<String> playerNames, GameOptions options) async {
    final names = playerNames.map((n) => n.trim()).toList();
    _game = Game.newGame(playerNames: names, options: options);
    _lastPlayers = names;
    _lastOptions = options;
    final known = {..._knownNames, ...names}.toList()
      ..sort((a, b) => a.toLowerCase().compareTo(b.toLowerCase()));
    _knownNames = known;
    notifyListeners();
    await Future.wait([
      _saveGame(),
      _storage.setStringList(_knownNamesKey, _knownNames),
      _storage.setStringList(_lastPlayersKey, _lastPlayers),
      _storage.setString(_lastOptionsKey, jsonEncode(options.toJson())),
    ]);
  }

  /// Applies a game action, then saves and notifies listeners.
  Future<void> act(void Function(Game game) action) async {
    final game = _game;
    if (game == null) return;
    action(game);
    notifyListeners();
    await _saveGame();
  }

  Future<void> undo() => act((g) => g.undo());

  Future<void> discardGame() async {
    _game = null;
    notifyListeners();
    await _storage.remove(_gameKey);
  }

  Future<void> _saveGame() async {
    final game = _game;
    if (game == null) {
      await _storage.remove(_gameKey);
    } else {
      await _storage.setString(_gameKey, jsonEncode(game.toJson()));
    }
  }
}
