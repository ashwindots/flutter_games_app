import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'storage/mobile_storage.dart';
import 'storage/storage_service.dart';

const String _snakeHighScoreKey = 'snake_high_score';
const String _bubbleHighScoreKey = 'bubble_high_score';
const String _cardHighScoreKey = 'card_high_score';
const String _ludoWinsKey = 'ludo_wins';

final scoreServiceProvider = Provider<ScoreService>((ref) {
  throw UnimplementedError('Must be overridden with a concrete instance');
});

final snakeHighScoreProvider = StateProvider<int>((ref) => 0);
final bubbleHighScoreProvider = StateProvider<int>((ref) => 0);
final cardHighScoreProvider = StateProvider<int>((ref) => 0);
final ludoWinsProvider = StateProvider<int>((ref) => 0);

class ScoreService {
  final StorageService _storage;

  ScoreService(this._storage);

  static Future<ScoreService> create() async {
    final storage = await MobileStorage.create();
    return ScoreService(storage);
  }

  Future<int> getSnakeHighScore() => _storage.getInt(_snakeHighScoreKey);
  Future<int> getBubbleHighScore() => _storage.getInt(_bubbleHighScoreKey);
  Future<int> getCardHighScore() => _storage.getInt(_cardHighScoreKey);
  Future<int> getLudoWins() => _storage.getInt(_ludoWinsKey);

  Future<void> setSnakeHighScore(int score) async {
    final current = await getSnakeHighScore();
    if (score > current) {
      await _storage.saveInt(_snakeHighScoreKey, score);
    }
  }

  Future<void> setBubbleHighScore(int score) async {
    final current = await getBubbleHighScore();
    if (score > current) {
      await _storage.saveInt(_bubbleHighScoreKey, score);
    }
  }

  Future<void> setCardHighScore(int moves) async {
    final current = await getCardHighScore();
    if (current == 0 || moves < current) {
      await _storage.saveInt(_cardHighScoreKey, moves);
    }
  }

  Future<void> incrementLudoWins() async {
    final current = await getLudoWins();
    await _storage.saveInt(_ludoWinsKey, current + 1);
  }

  Future<void> loadInto(WidgetRef ref) async {
    ref.read(snakeHighScoreProvider.notifier).state = await getSnakeHighScore();
    ref.read(bubbleHighScoreProvider.notifier).state =
        await getBubbleHighScore();
    ref.read(cardHighScoreProvider.notifier).state = await getCardHighScore();
    ref.read(ludoWinsProvider.notifier).state = await getLudoWins();
  }
}
