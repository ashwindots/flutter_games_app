import 'package:shared_preferences/shared_preferences.dart';

import 'storage_service.dart';

/// SharedPreferences-based storage. Works on mobile and web.
class MobileStorage implements StorageService {
  final SharedPreferences _prefs;

  MobileStorage(this._prefs);

  static Future<MobileStorage> create() async {
    final prefs = await SharedPreferences.getInstance();
    return MobileStorage(prefs);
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
