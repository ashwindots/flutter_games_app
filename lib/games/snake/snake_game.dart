import 'dart:math';

import 'package:flame/events.dart';
import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'food_component.dart';
import 'snake_component.dart';

enum SnakeGameState { playing, paused, gameOver }

class SnakeGame extends FlameGame with KeyboardEvents {
  late SnakeComponent snake;
  late FoodComponent food;
  late int gridWidth;
  late int gridHeight;

  double _elapsed = 0;
  double moveInterval = 0.15; // seconds per tick

  int score = 0;
  SnakeGameState state = SnakeGameState.playing;

  VoidCallback? onScoreChanged;
  VoidCallback? onGameOver;

  @override
  Color backgroundColor() => const Color(0xFF0D0D1A);

  @override
  Future<void> onLoad() async {
    gridWidth = (size.x / SnakeComponent.cellSize).floor();
    gridHeight = (size.y / SnakeComponent.cellSize).floor();

    snake = SnakeComponent(gridWidth: gridWidth, gridHeight: gridHeight);
    food = FoodComponent(gridWidth: gridWidth, gridHeight: gridHeight);

    add(snake);
    add(food);
  }

  @override
  void update(double dt) {
    super.update(dt);
    if (state != SnakeGameState.playing) return;

    _elapsed += dt;
    if (_elapsed >= moveInterval) {
      _elapsed = 0;
      _tick();
    }
  }

  void _tick() {
    final ateFood = snake.body.first == food.gridPosition ||
        _willEat();

    final alive = snake.move(grow: ateFood);
    if (!alive) {
      state = SnakeGameState.gameOver;
      onGameOver?.call();
      return;
    }

    if (ateFood) {
      score++;
      onScoreChanged?.call();
      food.respawn(snake.body);
    }
  }

  bool _willEat() {
    final head = snake.body.first;
    late Point<int> next;
    switch (snake.direction) {
      case Direction.up:
        next = Point(head.x, head.y - 1);
        break;
      case Direction.down:
        next = Point(head.x, head.y + 1);
        break;
      case Direction.left:
        next = Point(head.x - 1, head.y);
        break;
      case Direction.right:
        next = Point(head.x + 1, head.y);
        break;
    }
    return next == food.gridPosition;
  }

  @override
  void render(Canvas canvas) {
    // Draw grid lines faintly
    final paint = Paint()
      ..color = const Color(0xFF1A1A2E)
      ..strokeWidth = 0.5;
    for (int x = 0; x <= gridWidth; x++) {
      canvas.drawLine(
        Offset(x * SnakeComponent.cellSize, 0),
        Offset(x * SnakeComponent.cellSize, gridHeight * SnakeComponent.cellSize),
        paint,
      );
    }
    for (int y = 0; y <= gridHeight; y++) {
      canvas.drawLine(
        Offset(0, y * SnakeComponent.cellSize),
        Offset(gridWidth * SnakeComponent.cellSize, y * SnakeComponent.cellSize),
        paint,
      );
    }

    // Draw food
    final foodPaint = Paint()..color = const Color(0xFFFF2079);
    canvas.drawCircle(
      Offset(
        food.gridX * SnakeComponent.cellSize + SnakeComponent.cellSize / 2,
        food.gridY * SnakeComponent.cellSize + SnakeComponent.cellSize / 2,
      ),
      SnakeComponent.cellSize / 2 - 2,
      foodPaint,
    );

    super.render(canvas);
  }

  @override
  KeyEventResult onKeyEvent(
    KeyEvent event,
    Set<LogicalKeyboardKey> keysPressed,
  ) {
    if (event is KeyDownEvent) {
      if (event.logicalKey == LogicalKeyboardKey.arrowUp) {
        snake.changeDirection(Direction.up);
      } else if (event.logicalKey == LogicalKeyboardKey.arrowDown) {
        snake.changeDirection(Direction.down);
      } else if (event.logicalKey == LogicalKeyboardKey.arrowLeft) {
        snake.changeDirection(Direction.left);
      } else if (event.logicalKey == LogicalKeyboardKey.arrowRight) {
        snake.changeDirection(Direction.right);
      }
    }
    return KeyEventResult.handled;
  }

  void setDirection(Direction dir) {
    if (state == SnakeGameState.playing) {
      snake.changeDirection(dir);
    }
  }

  void togglePause() {
    if (state == SnakeGameState.playing) {
      state = SnakeGameState.paused;
    } else if (state == SnakeGameState.paused) {
      state = SnakeGameState.playing;
    }
  }

  void restart() {
    score = 0;
    snake.reset();
    food.respawn(snake.body);
    state = SnakeGameState.playing;
    _elapsed = 0;
    onScoreChanged?.call();
  }
}
