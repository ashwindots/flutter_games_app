import 'dart:math';

import 'package:flutter/material.dart';

/// All 15 available player colors.
const List<Color> ludoPlayerColors = [
  Colors.red,
  Colors.green,
  Colors.yellow,
  Colors.blue,
  Colors.purple,
  Colors.orange,
  Colors.pink,
  Colors.teal,
  Colors.cyan,
  Colors.lime,
  Colors.indigo,
  Colors.brown,
  Colors.amber,
  Colors.deepOrange,
  Colors.lightBlue,
];

const List<String> ludoColorNames = [
  'Red', 'Green', 'Yellow', 'Blue', 'Purple', 'Orange', 'Pink', 'Teal',
  'Cyan', 'Lime', 'Indigo', 'Brown', 'Amber', 'Deep Orange', 'Light Blue',
];

enum PlayerType { human, cpu }
enum BotDifficulty { easy, medium }

class LudoPlayer {
  final int index;
  final String name;
  final Color color;
  final PlayerType type;
  final BotDifficulty botDifficulty;

  /// Path index for each of the 4 tokens. -1 means in home base.
  final List<int> tokenPathIndices;

  /// Whether each token has finished (reached final home).
  final List<bool> tokenFinished;

  int finishOrder; // 0 = not finished, 1 = 1st place, etc.
  int consecutiveSixes;

  LudoPlayer({
    required this.index,
    required this.name,
    required this.color,
    this.type = PlayerType.human,
    this.botDifficulty = BotDifficulty.easy,
  })  : tokenPathIndices = List.filled(4, -1),
        tokenFinished = List.filled(4, false),
        finishOrder = 0,
        consecutiveSixes = 0;

  bool get allTokensHome => tokenFinished.every((f) => f);

  int get tokensAtHome => tokenFinished.where((f) => f).length;

  int get tokensInBase => tokenPathIndices
      .asMap()
      .entries
      .where((e) => e.value == -1 && !tokenFinished[e.key])
      .length;

  int get tokensOnBoard => 4 - tokensAtHome - tokensInBase;

  void reset() {
    for (int i = 0; i < 4; i++) {
      tokenPathIndices[i] = -1;
      tokenFinished[i] = false;
    }
    finishOrder = 0;
    consecutiveSixes = 0;
  }
}

/// AI logic for CPU players.
class LudoAI {
  static final Random _random = Random();

  /// Choose which token to move. Returns token index (0-3) or -1 if no move.
  static int chooseToken(
    LudoPlayer player,
    int diceValue,
    bool Function(int tokenIndex, int steps) canMove,
    int Function(int tokenIndex, int steps)? getTargetIndex,
    bool Function(int pathIndex, int playerIndex)? hasOpponentAt,
    int maxPathIndex,
  ) {
    final validTokens = <int>[];
    for (int t = 0; t < 4; t++) {
      if (canMove(t, diceValue)) validTokens.add(t);
    }
    if (validTokens.isEmpty) return -1;
    if (validTokens.length == 1) return validTokens.first;

    if (player.botDifficulty == BotDifficulty.easy) {
      return validTokens[_random.nextInt(validTokens.length)];
    }

    // Medium: priority-based
    // 1. Capture opponent if possible
    if (hasOpponentAt != null && getTargetIndex != null) {
      for (final t in validTokens) {
        final target = getTargetIndex(t, diceValue);
        if (target >= 0 && hasOpponentAt(target, player.index)) {
          return t;
        }
      }
    }

    // 2. Move token closest to home
    int bestToken = validTokens.first;
    int bestDistance = -1;
    for (final t in validTokens) {
      final pos = player.tokenPathIndices[t];
      if (pos > bestDistance) {
        bestDistance = pos;
        bestToken = t;
      }
    }

    // 3. Unlock new token on 6 if all others are blocked
    if (diceValue == 6) {
      for (final t in validTokens) {
        if (player.tokenPathIndices[t] == -1) {
          // Prefer unlocking if we have few tokens on board
          if (player.tokensOnBoard <= 1) return t;
        }
      }
    }

    return bestToken;
  }
}
