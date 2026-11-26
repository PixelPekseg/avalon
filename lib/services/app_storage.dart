import 'package:shared_preferences/shared_preferences.dart';

/// Persistent key-value storage used by the app. The interface keeps the
/// controller testable without a device.
abstract class AppStorage {
  String? getString(String key);
  List<String>? getStringList(String key);
  Future<void> setString(String key, String value);
  Future<void> setStringList(String key, List<String> value);
  Future<void> remove(String key);
}

class SharedPreferencesStorage implements AppStorage {
  SharedPreferencesStorage(this._prefs);

  static Future<SharedPreferencesStorage> create() async =>
      SharedPreferencesStorage(await SharedPreferences.getInstance());

  final SharedPreferences _prefs;

  @override
  String? getString(String key) => _prefs.getString(key);

  @override
  List<String>? getStringList(String key) => _prefs.getStringList(key);

  @override
  Future<void> setString(String key, String value) =>
      _prefs.setString(key, value);

  @override
  Future<void> setStringList(String key, List<String> value) =>
      _prefs.setStringList(key, value);

  @override
  Future<void> remove(String key) => _prefs.remove(key);
}

/// In-memory storage for tests.
class MemoryStorage implements AppStorage {
  final Map<String, Object> values = {};

  @override
  String? getString(String key) => values[key] as String?;

  @override
  List<String>? getStringList(String key) =>
      (values[key] as List<String>?)?.toList();

  @override
  Future<void> setString(String key, String value) async => values[key] = value;

  @override
  Future<void> setStringList(String key, List<String> value) async =>
      values[key] = List<String>.of(value);

  @override
  Future<void> remove(String key) async => values.remove(key);
}
