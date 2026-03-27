import 'package:flame/events.dart';
import 'package:flame/game.dart';
import 'package:flutter/material.dart';

import 'ludo_board.dart';
import 'ludo_controller.dart';
import 'ludo_dice.dart';
import 'ludo_player.dart';
import 'ludo_token.dart';

/// Main Flame game class for Ludo.
class LudoGame extends FlameGame with TapCallbacks {
  final LudoController controller;
  late LudoBoard board;
  late LudoDice dice;
  final List<LudoToken> tokens = [];

  double _boardSize = 0;
  double _tokenRadius = 0;
  bool _paused = false;

  VoidCallback? onStateChanged;

  LudoGame({required this.controller});

  @override
  Color backgroundColor() => const Color(0xFF0D0D1A);

  @override
  Future<void> onLoad() async {
    _boardSize = size.x < size.y - 140 ? size.x - 16 : size.y - 156;
    _tokenRadius = _boardSize / 15 * 0.42;

    final boardX = (size.x - _boardSize) / 2;
    final boardY = 8.0;

    board = LudoBoard(
      playerCount: controller.players.length,
      players: controller.players,
      boardSize: _boardSize,
    )..position = Vector2(boardX, boardY);
    add(board);

    // Create tokens
    _createTokens(boardX, boardY);

    // Dice
    dice = LudoDice(
      position: Vector2(size.x / 2, _boardSize + 50),
    );
    dice.onRollComplete = _onDiceRollComplete;
    add(dice);

    controller.addListener(_onControllerUpdate);
  }

  void _createTokens(double boardX, double boardY) {
    for (final token in tokens) {
      token.removeFromParent();
    }
    tokens.clear();

    for (int p = 0; p < controller.players.length; p++) {
      final player = controller.players[p];
      for (int t = 0; t < 4; t++) {
        final basePos = board.getHomeBasePosition(p, t);
        final token = LudoToken(
          playerIndex: p,
          tokenIndex: t,
          color: player.color,
          position: Vector2(boardX + basePos.x, boardY + basePos.y),
          radius: _tokenRadius,
        );
        tokens.add(token);
        add(token);
      }
    }
  }

  @override
  void onTapUp(TapUpEvent event) {
    if (_paused) return;

    final pos = event.localPosition;

    // Check if dice was tapped
    if (controller.phase == LudoPhase.waitingForRoll) {
      final diceRect = Rect.fromCenter(
        center: Offset(dice.position.x, dice.position.y),
        width: LudoDice.diceSize + 20,
        height: LudoDice.diceSize + 20,
      );
      if (diceRect.contains(Offset(pos.x, pos.y))) {
        _rollDice();
        return;
      }
    }

    // Check if a token was tapped
    if (controller.phase == LudoPhase.waitingForTokenSelect) {
      for (final token in tokens) {
        if (token.playerIndex != controller.currentPlayerIndex) continue;
        final dist = (token.position - pos).length;
        if (dist < _tokenRadius * 2) {
          final dv = controller.lastDiceValue ?? 0;
          if (controller.canMoveToken(token.tokenIndex, dv)) {
            controller.moveToken(token.tokenIndex, dv);
            return;
          }
        }
      }
    }
  }

  void _rollDice() {
    if (dice.isRolling) return;
    dice.value = controller.rollDice();
    dice.roll();
  }

  void _onDiceRollComplete() {
    controller.onDiceRolled(dice.value);
  }

  void _onControllerUpdate() {
    _updateTokenPositions();
    _updateTokenHighlights();
    onStateChanged?.call();
  }

  void _updateTokenPositions() {
    final boardX = board.position.x;
    final boardY = board.position.y;

    for (final token in tokens) {
      final player = controller.players[token.playerIndex];
      final pathIdx = player.tokenPathIndices[token.tokenIndex];

      Vector2 targetPos;
      if (player.tokenFinished[token.tokenIndex]) {
        // At center home — stack finished tokens
        if (board.isClassic) {
          targetPos = Vector2(
            _boardSize / 2 + (token.tokenIndex - 1.5) * _tokenRadius,
            _boardSize / 2,
          );
        } else {
          targetPos = Vector2(
            _boardSize / 2 + (token.tokenIndex - 1.5) * _tokenRadius,
            _boardSize / 2,
          );
        }
      } else if (pathIdx == -1) {
        targetPos = board.getHomeBasePosition(token.playerIndex, token.tokenIndex);
      } else {
        targetPos = board.getTokenPosition(token.playerIndex, pathIdx);
        // Apply small offset for stacked tokens on same cell
        final stackOffset = _getStackOffset(token.playerIndex, token.tokenIndex, pathIdx);
        targetPos = targetPos + stackOffset;
      }

      final screenPos = Vector2(boardX + targetPos.x, boardY + targetPos.y);
      token.animateMoveTo(screenPos);
    }
  }

  Vector2 _getStackOffset(int playerIndex, int tokenIndex, int pathIndex) {
    // Count how many of this player's tokens are on the same cell
    final player = controller.players[playerIndex];
    int count = 0;
    int myOrder = 0;
    for (int t = 0; t < 4; t++) {
      if (player.tokenPathIndices[t] == pathIndex && !player.tokenFinished[t]) {
        if (t < tokenIndex) myOrder++;
        count++;
      }
    }
    if (count <= 1) return Vector2.zero();

    final offset = (myOrder - (count - 1) / 2) * _tokenRadius * 0.6;
    return Vector2(offset, 0);
  }

  void _updateTokenHighlights() {
    final dv = controller.lastDiceValue ?? 0;
    for (final token in tokens) {
      token.highlighted = controller.phase == LudoPhase.waitingForTokenSelect &&
          token.playerIndex == controller.currentPlayerIndex &&
          controller.canMoveToken(token.tokenIndex, dv);
    }
  }

  void togglePause() {
    _paused = !_paused;
  }

  bool get isPaused => _paused;

  void restart() {
    controller.restart();
    _updateTokenPositions();
    onStateChanged?.call();
  }

  @override
  void update(double dt) {
    if (_paused) return;
    super.update(dt);
  }

  @override
  void onRemove() {
    controller.removeListener(_onControllerUpdate);
    super.onRemove();
  }

  /// Trigger a CPU roll (called from the screen widget after a delay).
  void cpuRoll() {
    if (controller.phase == LudoPhase.waitingForRoll &&
        controller.currentPlayer.type == PlayerType.cpu) {
      _rollDice();
    }
  }
}
