import 'dart:math';

import 'package:flame/events.dart';
import 'package:flame/game.dart';
import 'package:flutter/material.dart';

import 'bubble_component.dart';
import 'shooter_component.dart';

enum BubbleGameState { playing, paused, gameOver }

class BubbleGame extends FlameGame
    with HasCollisionDetection, TapCallbacks, PanDetector {
  late ShooterComponent shooter;
  final List<BubbleComponent> gridBubbles = [];
  BubbleComponent? projectile;

  int score = 0;
  BubbleGameState state = BubbleGameState.playing;

  VoidCallback? onScoreChanged;
  VoidCallback? onGameOver;

  static const int gridCols = 9;
  static const int initialRows = 6;
  static const double bubbleDiameter = BubbleComponent.bubbleRadius * 2;
  static const double rowHeight = BubbleComponent.bubbleRadius * 1.75;

  final Random _random = Random();
  final double _projectileSpeed = 600;

  @override
  Color backgroundColor() => const Color(0xFF0D0D1A);

  @override
  Future<void> onLoad() async {
    shooter = ShooterComponent();
    add(shooter);
    _initGrid();
  }

  void _initGrid() {
    for (final b in gridBubbles) {
      b.removeFromParent();
    }
    gridBubbles.clear();

    for (int row = 0; row < initialRows; row++) {
      final cols = row.isEven ? gridCols : gridCols - 1;
      for (int col = 0; col < cols; col++) {
        final colorIdx =
            _random.nextInt(BubbleComponent.bubbleColors.length);
        final bubble = BubbleComponent(
          colorIndex: colorIdx,
          gridRow: row,
          gridCol: col,
          position: _gridToPosition(row, col, row.isEven),
        );
        gridBubbles.add(bubble);
        add(bubble);
      }
    }
  }

  Vector2 _gridToPosition(int row, int col, bool isEvenRow) {
    final offsetX = isEvenRow ? BubbleComponent.bubbleRadius : bubbleDiameter;
    return Vector2(
      offsetX + col * bubbleDiameter,
      BubbleComponent.bubbleRadius + row * rowHeight,
    );
  }

  @override
  void onPanUpdate(DragUpdateInfo info) {
    if (state != BubbleGameState.playing) return;
    shooter.updateAim(info.eventPosition.global);
  }

  @override
  void onPanEnd(DragEndInfo info) {
    if (state != BubbleGameState.playing || projectile != null) return;
    _shoot();
  }

  @override
  void onTapUp(TapUpEvent event) {
    if (state != BubbleGameState.playing || projectile != null) return;
    shooter.updateAim(event.localPosition);
    _shoot();
  }

  void _shoot() {
    final bubble = shooter.shoot();
    projectile = bubble;
    add(bubble);
  }

  @override
  void update(double dt) {
    super.update(dt);
    if (state != BubbleGameState.playing) return;

    if (projectile != null) {
      _moveProjectile(dt);
    }
  }

  void _moveProjectile(double dt) {
    final p = projectile!;
    final dx = cos(shooter.aimAngle) * _projectileSpeed * dt;
    final dy = sin(shooter.aimAngle) * _projectileSpeed * dt;
    p.position.x += dx;
    p.position.y += dy;

    // Bounce off walls
    if (p.position.x - BubbleComponent.bubbleRadius < 0) {
      p.position.x = BubbleComponent.bubbleRadius;
      shooter.aimAngle = pi - shooter.aimAngle;
    } else if (p.position.x + BubbleComponent.bubbleRadius > size.x) {
      p.position.x = size.x - BubbleComponent.bubbleRadius;
      shooter.aimAngle = pi - shooter.aimAngle;
    }

    // Reached top
    if (p.position.y - BubbleComponent.bubbleRadius <= 0) {
      _snapToGrid(p);
      return;
    }

    // Check collision with grid bubbles
    for (final gb in gridBubbles) {
      if (gb.popping) continue;
      final dist = p.position.distanceTo(gb.position);
      if (dist < bubbleDiameter * 0.9) {
        _snapToGrid(p);
        return;
      }
    }
  }

  void _snapToGrid(BubbleComponent p) {
    // Find nearest grid position
    int bestRow = 0;
    int bestCol = 0;
    double bestDist = double.infinity;

    for (int row = 0; row < 20; row++) {
      final isEven = row.isEven;
      final cols = isEven ? gridCols : gridCols - 1;
      for (int col = 0; col < cols; col++) {
        final pos = _gridToPosition(row, col, isEven);
        final dist = p.position.distanceTo(pos);
        if (dist < bestDist) {
          // Check this position is not occupied
          final occupied = gridBubbles.any(
              (b) => b.gridRow == row && b.gridCol == col && !b.popping);
          if (!occupied) {
            bestDist = dist;
            bestRow = row;
            bestCol = col;
          }
        }
      }
    }

    p.gridRow = bestRow;
    p.gridCol = bestCol;
    p.isProjectile = false;
    p.position.setFrom(_gridToPosition(bestRow, bestCol, bestRow.isEven));
    gridBubbles.add(p);
    projectile = null;

    // Check matches
    final matches = _findMatches(p);
    if (matches.length >= 3) {
      int popped = 0;
      for (final m in matches) {
        m.startPop();
        gridBubbles.remove(m);
        popped++;
      }
      // Remove disconnected bubbles
      final disconnected = _findDisconnected();
      for (final d in disconnected) {
        d.startPop();
        gridBubbles.remove(d);
        popped++;
      }
      score += popped;
      onScoreChanged?.call();
    }

    // Check game over: any bubble below shooter line
    _checkGameOver();
  }

  List<BubbleComponent> _findMatches(BubbleComponent start) {
    final visited = <BubbleComponent>{};
    final queue = <BubbleComponent>[start];
    final matches = <BubbleComponent>[];

    while (queue.isNotEmpty) {
      final current = queue.removeAt(0);
      if (visited.contains(current)) continue;
      visited.add(current);

      if (current.colorIndex == start.colorIndex && !current.popping) {
        matches.add(current);
        // Find neighbors
        final neighbors = _getNeighbors(current);
        queue.addAll(neighbors);
      }
    }
    return matches;
  }

  List<BubbleComponent> _getNeighbors(BubbleComponent bubble) {
    final row = bubble.gridRow;
    final col = bubble.gridCol;
    final isEvenRow = row.isEven;
    final neighbors = <BubbleComponent>[];

    // Same row: left and right
    final adjacentOffsets = <List<int>>[
      [0, -1],
      [0, 1],
    ];

    // Rows above and below depend on even/odd row
    if (isEvenRow) {
      adjacentOffsets.addAll([
        [-1, -1], [-1, 0],
        [1, -1], [1, 0],
      ]);
    } else {
      adjacentOffsets.addAll([
        [-1, 0], [-1, 1],
        [1, 0], [1, 1],
      ]);
    }

    for (final offset in adjacentOffsets) {
      final nr = row + offset[0];
      final nc = col + offset[1];
      final neighbor = gridBubbles.cast<BubbleComponent?>().firstWhere(
            (b) => b!.gridRow == nr && b.gridCol == nc && !b.popping,
            orElse: () => null,
          );
      if (neighbor != null) neighbors.add(neighbor);
    }

    return neighbors;
  }

  List<BubbleComponent> _findDisconnected() {
    // BFS from top row to find connected
    final connected = <BubbleComponent>{};
    final queue = <BubbleComponent>[];

    for (final b in gridBubbles) {
      if (b.gridRow == 0 && !b.popping) {
        queue.add(b);
      }
    }

    while (queue.isNotEmpty) {
      final current = queue.removeAt(0);
      if (connected.contains(current)) continue;
      connected.add(current);
      final neighbors = _getNeighbors(current);
      for (final n in neighbors) {
        if (!connected.contains(n) && !n.popping) {
          queue.add(n);
        }
      }
    }

    return gridBubbles
        .where((b) => !connected.contains(b) && !b.popping)
        .toList();
  }

  void _checkGameOver() {
    final threshold = size.y - 100;
    for (final b in gridBubbles) {
      if (!b.popping && b.position.y > threshold) {
        state = BubbleGameState.gameOver;
        onGameOver?.call();
        return;
      }
    }
  }

  void togglePause() {
    if (state == BubbleGameState.playing) {
      state = BubbleGameState.paused;
    } else if (state == BubbleGameState.paused) {
      state = BubbleGameState.playing;
    }
  }

  void restart() {
    score = 0;
    state = BubbleGameState.playing;
    projectile?.removeFromParent();
    projectile = null;
    _initGrid();
    shooter.pickNextColor();
    onScoreChanged?.call();
  }
}
