import 'dart:math';

import 'package:flutter/material.dart';

import 'ludo_path.dart';
import 'ludo_player.dart';

enum LudoPhase { waitingForRoll, waitingForTokenSelect, animating, gameOver }

/// Central game state manager for the Ludo game.
class LudoController extends ChangeNotifier {
  final List<LudoPlayer> players;
  final bool isClassic;

  int currentPlayerIndex = 0;
  int? lastDiceValue;
  LudoPhase phase = LudoPhase.waitingForRoll;
  final List<int> finishOrder = [];
  final Random _random = Random();

  // Turn timer
  int turnTimeLeft = 15;
  bool timerEnabled;

  LudoController({
    required this.players,
    this.timerEnabled = false,
  }) : isClassic = players.length <= 4;

  LudoPlayer get currentPlayer => players[currentPlayerIndex];

  bool get isGameOver => phase == LudoPhase.gameOver;

  int get maxPathIndex => isClassic ? 56 : ExtendedLudoPath(players.length).maxPathIndex;

  /// Roll the dice. Returns the value.
  int rollDice() {
    final value = _random.nextInt(6) + 1;
    lastDiceValue = value;
    return value;
  }

  /// Called after dice animation completes.
  void onDiceRolled(int value) {
    lastDiceValue = value;
    turnTimeLeft = 15;

    // Check three consecutive 6s
    if (value == 6) {
      currentPlayer.consecutiveSixes++;
      if (currentPlayer.consecutiveSixes >= 3) {
        // Penalty: send last moved token back to base
        _penalizeTripleSix();
        currentPlayer.consecutiveSixes = 0;
        _advanceTurn();
        return;
      }
    } else {
      currentPlayer.consecutiveSixes = 0;
    }

    // Check if any valid moves exist
    final validTokens = getValidTokens(value);
    if (validTokens.isEmpty) {
      // No valid moves, pass turn
      if (value != 6) {
        _advanceTurn();
      } else {
        // Got a 6 but no moves; still pass
        _advanceTurn();
      }
      return;
    }

    if (validTokens.length == 1) {
      // Auto-select
      moveToken(validTokens.first, value);
      return;
    }

    // For CPU, choose automatically
    if (currentPlayer.type == PlayerType.cpu) {
      final chosen = LudoAI.chooseToken(
        currentPlayer,
        value,
        canMoveToken,
        _getTargetIndex,
        _hasOpponentAt,
        maxPathIndex,
      );
      if (chosen >= 0) {
        moveToken(chosen, value);
      } else {
        _advanceTurn();
      }
      return;
    }

    // Human player: wait for token selection
    phase = LudoPhase.waitingForTokenSelect;
    notifyListeners();
  }

  /// Get list of token indices that can make a valid move.
  List<int> getValidTokens(int diceValue) {
    final valid = <int>[];
    for (int t = 0; t < 4; t++) {
      if (canMoveToken(t, diceValue)) valid.add(t);
    }
    return valid;
  }

  /// Check if a specific token can move with the given dice value.
  bool canMoveToken(int tokenIndex, int diceValue) {
    final player = currentPlayer;
    if (player.tokenFinished[tokenIndex]) return false;

    final pathIdx = player.tokenPathIndices[tokenIndex];

    // Token in base: can only come out on a 6
    if (pathIdx == -1) return diceValue == 6;

    // Check if target is within bounds
    final target = _getTargetIndex(tokenIndex, diceValue);
    return target >= 0;
  }

  int _getTargetIndex(int tokenIndex, int diceValue) {
    final player = currentPlayer;
    final pathIdx = player.tokenPathIndices[tokenIndex];

    if (pathIdx == -1) {
      // Coming out of base on 6 → go to index 0
      return diceValue == 6 ? 0 : -1;
    }

    if (isClassic) {
      final result = ClassicLudoPath.getNextIndex(pathIdx, diceValue, currentPlayerIndex);
      return result ?? -1;
    } else {
      final extPath = ExtendedLudoPath(players.length);
      final result = extPath.getNextIndex(pathIdx, diceValue, currentPlayerIndex);
      return result ?? -1;
    }
  }

  /// Move a token. Returns captured player/token info or null.
  void moveToken(int tokenIndex, int diceValue) {
    final player = currentPlayer;
    final pathIdx = player.tokenPathIndices[tokenIndex];

    phase = LudoPhase.animating;
    notifyListeners();

    int targetIdx;
    if (pathIdx == -1) {
      // Coming out of base
      targetIdx = 0;
    } else {
      targetIdx = _getTargetIndex(tokenIndex, diceValue);
    }

    player.tokenPathIndices[tokenIndex] = targetIdx;

    // Check if token reached final home
    if (targetIdx == maxPathIndex) {
      player.tokenFinished[tokenIndex] = true;
      if (player.allTokensHome && player.finishOrder == 0) {
        finishOrder.add(currentPlayerIndex);
        player.finishOrder = finishOrder.length;
        _checkGameEnd();
      }
    } else {
      // Check capture
      _checkCapture(tokenIndex, targetIdx);
    }

    // Determine next turn
    if (!isGameOver) {
      if (diceValue == 6) {
        // Extra turn
        phase = LudoPhase.waitingForRoll;
        turnTimeLeft = 15;
      } else {
        _advanceTurn();
      }
    }

    notifyListeners();
  }

  void _checkCapture(int movingTokenIndex, int targetPathIdx) {
    // Determine the actual cell on the board for the moving token
    List<LudoCell> moverPath;
    List<int> safeIndices;

    if (isClassic) {
      moverPath = ClassicLudoPath.fullPath(currentPlayerIndex);
      safeIndices = ClassicLudoPath.safeIndices;
    } else {
      final extPath = ExtendedLudoPath(players.length);
      moverPath = extPath.fullPath(currentPlayerIndex);
      safeIndices = extPath.safeIndices;
    }

    if (targetPathIdx < 0 || targetPathIdx >= moverPath.length) return;
    final targetCell = moverPath[targetPathIdx];

    // Check if this cell is safe (only check outer path cells)
    final outerLen = isClassic ? 51 : ExtendedLudoPath(players.length).outerPathLength - 1;
    if (targetPathIdx < outerLen) {
      // Find the index on the outer path
      final outerPath = isClassic
          ? ClassicLudoPath.outerPath
          : ExtendedLudoPath(players.length).outerPath;
      final outerIdx = outerPath.indexWhere((c) => c == targetCell);
      if (outerIdx >= 0 && safeIndices.contains(outerIdx)) return; // Safe cell
    } else {
      return; // In home column, no capture possible
    }

    // Check all other players' tokens
    for (int p = 0; p < players.length; p++) {
      if (p == currentPlayerIndex) continue;
      final other = players[p];

      List<LudoCell> otherPath;
      if (isClassic) {
        otherPath = ClassicLudoPath.fullPath(p);
      } else {
        otherPath = ExtendedLudoPath(players.length).fullPath(p);
      }

      // Count tokens from same player on the same cell (for stacking check)
      int samePlayerCount = 0;
      for (int t = 0; t < 4; t++) {
        if (other.tokenFinished[t]) continue;
        final idx = other.tokenPathIndices[t];
        if (idx >= 0 && idx < otherPath.length && otherPath[idx] == targetCell) {
          samePlayerCount++;
        }
      }

      // Stacked tokens (2+ same player on same cell) are safe
      if (samePlayerCount >= 2) continue;

      for (int t = 0; t < 4; t++) {
        if (other.tokenFinished[t]) continue;
        final idx = other.tokenPathIndices[t];
        if (idx >= 0 && idx < otherPath.length && otherPath[idx] == targetCell) {
          // Capture! Send back to base.
          other.tokenPathIndices[t] = -1;
        }
      }
    }
  }

  bool _hasOpponentAt(int pathIndex, int playerIndex) {
    List<LudoCell> moverPath;
    if (isClassic) {
      moverPath = ClassicLudoPath.fullPath(playerIndex);
    } else {
      moverPath = ExtendedLudoPath(players.length).fullPath(playerIndex);
    }

    if (pathIndex < 0 || pathIndex >= moverPath.length) return false;
    final targetCell = moverPath[pathIndex];

    for (int p = 0; p < players.length; p++) {
      if (p == playerIndex) continue;
      final other = players[p];
      List<LudoCell> otherPath;
      if (isClassic) {
        otherPath = ClassicLudoPath.fullPath(p);
      } else {
        otherPath = ExtendedLudoPath(players.length).fullPath(p);
      }

      for (int t = 0; t < 4; t++) {
        if (other.tokenFinished[t]) continue;
        final idx = other.tokenPathIndices[t];
        if (idx >= 0 && idx < otherPath.length && otherPath[idx] == targetCell) {
          return true;
        }
      }
    }
    return false;
  }

  void _penalizeTripleSix() {
    // Send the last token that was on the board back to base
    final player = currentPlayer;
    for (int t = 3; t >= 0; t--) {
      if (!player.tokenFinished[t] && player.tokenPathIndices[t] >= 0) {
        player.tokenPathIndices[t] = -1;
        break;
      }
    }
  }

  void _advanceTurn() {
    int next = (currentPlayerIndex + 1) % players.length;
    // Skip finished players
    int attempts = 0;
    while (players[next].allTokensHome && attempts < players.length) {
      next = (next + 1) % players.length;
      attempts++;
    }
    if (attempts >= players.length) {
      _endGame();
      return;
    }
    currentPlayerIndex = next;
    phase = LudoPhase.waitingForRoll;
    turnTimeLeft = 15;
    notifyListeners();

    // If next player is CPU, auto-roll after a short delay
    // (handled in the game widget)
  }

  void _checkGameEnd() {
    final activePlayers = players.where((p) => !p.allTokensHome).length;
    if (activePlayers <= 1) {
      // Add remaining players to finish order
      for (int p = 0; p < players.length; p++) {
        if (!finishOrder.contains(p)) {
          finishOrder.add(p);
          players[p].finishOrder = finishOrder.length;
        }
      }
      _endGame();
    }
  }

  void _endGame() {
    phase = LudoPhase.gameOver;
    // Ensure all players are in finish order
    for (int p = 0; p < players.length; p++) {
      if (!finishOrder.contains(p)) {
        finishOrder.add(p);
        players[p].finishOrder = finishOrder.length;
      }
    }
    notifyListeners();
  }

  void onTimerTick() {
    if (!timerEnabled || phase != LudoPhase.waitingForRoll && phase != LudoPhase.waitingForTokenSelect) return;
    turnTimeLeft--;
    if (turnTimeLeft <= 0) {
      // Auto-skip
      _advanceTurn();
    }
    notifyListeners();
  }

  void restart() {
    for (final p in players) {
      p.reset();
    }
    currentPlayerIndex = 0;
    lastDiceValue = null;
    phase = LudoPhase.waitingForRoll;
    finishOrder.clear();
    turnTimeLeft = 15;
    notifyListeners();
  }
}
