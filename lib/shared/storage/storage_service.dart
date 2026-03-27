/// Abstract storage interface for score persistence.
/// Implementations use SharedPreferences (works on both mobile and web).
abstract class StorageService {
  Future<void> saveScore(String gameKey, int score);
  Future<int> getHighScore(String gameKey);
  Future<void> saveInt(String key, int value);
  Future<int> getInt(String key, {int defaultValue = 0});
}
