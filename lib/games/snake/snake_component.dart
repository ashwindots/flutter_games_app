import 'dart:math';

import 'package:flame/components.dart';
import 'package:flame/game.dart';
import 'package:flutter/material.dart';

enum Direction { up, down, left, right }

class SnakeComponent extends PositionComponent with HasGameReference<FlameGame> {
  static const double cellSize = 20.0;

  final int gridWidth;
  final int gridHeight;
  List<Point<int>> body = [];
  Direction direction = Direction.right;
  Direction _nextDirection = Direction.right;

  SnakeComponent({required this.gridWidth, required this.gridHeight});

  @override
  Future<void> onLoad() async {
    reset();
  }

  void reset() {
    final startX = gridWidth ~/ 2;
    final startY = gridHeight ~/ 2;
    body = [
      Point(startX, startY),
      Point(startX - 1, startY),
      Point(startX - 2, startY),
    ];
    direction = Direction.right;
    _nextDirection = Direction.right;
  }

  void changeDirection(Direction newDir) {
    // Prevent 180-degree turn
    if ((direction == Direction.up && newDir == Direction.down) ||
        (direction == Direction.down && newDir == Direction.up) ||
        (direction == Direction.left && newDir == Direction.right) ||
        (direction == Direction.right && newDir == Direction.left)) {
      return;
    }
    _nextDirection = newDir;
  }

  /// Returns true if alive after move, false if game over.
  bool move({required bool grow}) {
    direction = _nextDirection;
    final head = body.first;
    late Point<int> newHead;

    switch (direction) {
      case Direction.up:
        newHead = Point(head.x, head.y - 1);
        break;
      case Direction.down:
        newHead = Point(head.x, head.y + 1);
        break;
      case Direction.left:
        newHead = Point(head.x - 1, head.y);
        break;
      case Direction.right:
        newHead = Point(head.x + 1, head.y);
        break;
    }

    // Wall collision
    if (newHead.x < 0 ||
        newHead.x >= gridWidth ||
        newHead.y < 0 ||
        newHead.y >= gridHeight) {
      return false;
    }

    // Self collision
    if (body.contains(newHead)) {
      return false;
    }

    body.insert(0, newHead);
    if (!grow) {
      body.removeLast();
    }

    return true;
  }

  @override
  void render(Canvas canvas) {
    final paint = Paint();
    for (int i = 0; i < body.length; i++) {
      final segment = body[i];
      final brightness = (1.0 - i / (body.length + 5)).clamp(0.4, 1.0);
      paint.color = Color.fromRGBO(57, 255, 20, brightness); // neon green
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(
            segment.x * cellSize + 1,
            segment.y * cellSize + 1,
            cellSize - 2,
            cellSize - 2,
          ),
          const Radius.circular(4),
        ),
        paint,
      );
    }
  }
}
