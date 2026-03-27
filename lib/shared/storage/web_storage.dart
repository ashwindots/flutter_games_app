import 'package:shared_preferences/shared_preferences.dart';

import 'storage_service.dart';

/// Web storage implementation.
/// SharedPreferences on web uses localStorage internally,
/// so we use the same SharedPreferences API for cross-platform compatibility.
class WebStorage implements StorageService {
  final SharedPreferences _prefs;

  WebStorage(this._prefs);

  static Future<WebStorage> create() async {
    final prefs = await SharedPreferences.getInstance();
    return WebStorage(prefs);
  }

  @override
  Future<void> saveScore(String gameKey, int score) async {
    final current = await getHighScore(gameKey);
    if (score > current) {
      await _prefs.setInt(gameKey, score);
    }
  }

  @override
  Future<int> getHighScore(String gameKey) async {
    return _prefs.getInt(gameKey) ?? 0;
  }

  @override
  Future<void> saveInt(String key, int value) async {
    await _prefs.setInt(key, value);
  }

  @override
  Future<int> getInt(String key, {int defaultValue = 0}) async {
    return _prefs.getInt(key) ?? defaultValue;
  }
}
