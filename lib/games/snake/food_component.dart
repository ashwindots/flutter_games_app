import 'dart:math';

import 'package:flame/components.dart';
import 'package:flame/game.dart';

import 'snake_component.dart';

class FoodComponent extends PositionComponent with HasGameReference<FlameGame> {
  static const double cellSize = SnakeComponent.cellSize;
  final int gridWidth;
  final int gridHeight;
  final Random _random = Random();

  FoodComponent({required this.gridWidth, required this.gridHeight});

  int gridX = 0;
  int gridY = 0;

  @override
  Future<void> onLoad() async {
    size = Vector2.all(cellSize);
    _spawn(<Point<int>>[]);
  }

  void _spawn(List<Point<int>> snakeBody) {
    final available = <Point<int>>[];
    for (int x = 0; x < gridWidth; x++) {
      for (int y = 0; y < gridHeight; y++) {
        final p = Point(x, y);
        if (!snakeBody.contains(p)) {
          available.add(p);
        }
      }
    }
    if (available.isEmpty) return;
    final chosen = available[_random.nextInt(available.length)];
    gridX = chosen.x;
    gridY = chosen.y;
    position = Vector2(gridX * cellSize, gridY * cellSize);
  }

  void respawn(List<Point<int>> snakeBody) => _spawn(snakeBody);

  Point<int> get gridPosition => Point(gridX, gridY);
}
