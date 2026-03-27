import 'dart:math';

import 'package:flame/components.dart';
import 'package:flutter/material.dart';

import 'ludo_path.dart';
import 'ludo_player.dart';

/// Draws the Ludo board. Supports classic (2-4 players) and extended (5-15).
class LudoBoard extends PositionComponent {
  final int playerCount;
  final List<LudoPlayer> players;
  final double boardSize;
  late final double cellSize;
  final bool isClassic;

  LudoBoard({
    required this.playerCount,
    required this.players,
    required this.boardSize,
  }) : isClassic = playerCount <= 4 {
    size = Vector2.all(boardSize);
    cellSize = boardSize / 15;
  }

  /// Convert a path index to a screen position for the classic board.
  Vector2 classicCellToScreen(LudoCell cell) {
    return Vector2(cell.x * cellSize + cellSize / 2, cell.y * cellSize + cellSize / 2);
  }

  /// Convert a path index to screen position for the extended board.
  Vector2 extendedCellToScreen(LudoCell cell, ExtendedLudoPath extPath) {
    // Extended cells use logical coords centered at 200; scale to board.
    final scale = boardSize / 400.0;
    return Vector2(cell.x * scale, cell.y * scale);
  }

  /// Get screen position for a token given its player and path index.
  Vector2 getTokenPosition(int playerIndex, int pathIndex) {
    if (isClassic) {
      if (pathIndex == -1) {
        // In home base
        final base = ClassicLudoPath.homeBases[playerIndex];
        // Get the first available base slot (handled externally); return slot 0 as default.
        return classicCellToScreen(base[0]);
      }
      final path = ClassicLudoPath.fullPath(playerIndex);
      if (pathIndex < path.length) {
        return classicCellToScreen(path[pathIndex]);
      }
      return classicCellToScreen(path.last);
    } else {
      final extPath = ExtendedLudoPath(playerCount);
      if (pathIndex == -1) {
        return extendedCellToScreen(extPath.homeBases[playerIndex][0], extPath);
      }
      final path = extPath.fullPath(playerIndex);
      if (pathIndex < path.length) {
        return extendedCellToScreen(path[pathIndex], extPath);
      }
      return extendedCellToScreen(path.last, extPath);
    }
  }

  /// Get home base position for a specific token slot.
  Vector2 getHomeBasePosition(int playerIndex, int tokenIndex) {
    if (isClassic) {
      final base = ClassicLudoPath.homeBases[playerIndex];
      final cell = base[tokenIndex.clamp(0, 3)];
      return classicCellToScreen(cell);
    } else {
      final extPath = ExtendedLudoPath(playerCount);
      final base = extPath.homeBases[playerIndex];
      final cell = base[tokenIndex.clamp(0, 3)];
      return extendedCellToScreen(cell, extPath);
    }
  }

  @override
  void render(Canvas canvas) {
    if (isClassic) {
      _renderClassicBoard(canvas);
    } else {
      _renderExtendedBoard(canvas);
    }
  }

  void _renderClassicBoard(Canvas canvas) {
    final cs = cellSize;

    // Board background
    canvas.drawRect(
      Rect.fromLTWH(0, 0, boardSize, boardSize),
      Paint()..color = const Color(0xFF0D0D1A),
    );

    // Grid lines
    final gridPaint = Paint()
      ..color = const Color(0xFF1A1A2E)
      ..strokeWidth = 0.5;
    for (int i = 0; i <= 15; i++) {
      canvas.drawLine(Offset(i * cs, 0), Offset(i * cs, boardSize), gridPaint);
      canvas.drawLine(Offset(0, i * cs), Offset(boardSize, i * cs), gridPaint);
    }

    final playerColorList = [
      players.isNotEmpty ? players[0].color : Colors.red,
      players.length > 1 ? players[1].color : Colors.green,
      players.length > 2 ? players[2].color : Colors.yellow,
      players.length > 3 ? players[3].color : Colors.blue,
    ];

    // Draw home bases (colored quadrants)
    _drawHomeBase(canvas, 0, 0, playerColorList[0]); // Top-left: Red
    _drawHomeBase(canvas, 9 * cs, 0, playerColorList[1]); // Top-right: Green
    _drawHomeBase(canvas, 9 * cs, 9 * cs, playerColorList[2]); // Bottom-right: Yellow
    _drawHomeBase(canvas, 0, 9 * cs, playerColorList[3]); // Bottom-left: Blue

    // Draw path cells
    _drawPathCells(canvas, playerColorList);

    // Draw center home (triangles)
    _drawCenterHome(canvas, playerColorList);

    // Draw safe markers
    _drawSafeMarkers(canvas);
  }

  void _drawHomeBase(Canvas canvas, double x, double y, Color color) {
    final cs = cellSize;
    final basePaint = Paint()..color = color.withValues(alpha: 0.15);
    final borderPaint = Paint()
      ..color = color.withValues(alpha: 0.4)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;

    final rect = Rect.fromLTWH(x, y, cs * 6, cs * 6);
    final rrect = RRect.fromRectAndRadius(rect, const Radius.circular(4));
    canvas.drawRRect(rrect, basePaint);
    canvas.drawRRect(rrect, borderPaint);

    // Inner circle area for tokens
    final innerRect = Rect.fromLTWH(x + cs * 0.8, y + cs * 0.8, cs * 4.4, cs * 4.4);
    final innerPaint = Paint()..color = const Color(0xFF0D0D1A);
    canvas.drawRRect(
      RRect.fromRectAndRadius(innerRect, const Radius.circular(8)),
      innerPaint,
    );
    final innerBorder = Paint()
      ..color = color.withValues(alpha: 0.3)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    canvas.drawRRect(
      RRect.fromRectAndRadius(innerRect, const Radius.circular(8)),
      innerBorder,
    );

    // 4 token placeholder circles
    final positions = [
      Offset(x + cs * 1.8, y + cs * 1.8),
      Offset(x + cs * 4.2, y + cs * 1.8),
      Offset(x + cs * 1.8, y + cs * 4.2),
      Offset(x + cs * 4.2, y + cs * 4.2),
    ];
    for (final p in positions) {
      canvas.drawCircle(
        p,
        cs * 0.5,
        Paint()..color = color.withValues(alpha: 0.2),
      );
      canvas.drawCircle(
        p,
        cs * 0.5,
        Paint()
          ..color = color.withValues(alpha: 0.3)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1,
      );
    }
  }

  void _drawPathCells(Canvas canvas, List<Color> playerColorList) {
    final cs = cellSize;
    final pathCellPaint = Paint()..color = const Color(0xFF1A1A2E);
    final pathBorder = Paint()
      ..color = const Color(0xFF2A2A4A)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.5;

    // Outer path cells (all 52 positions on the classic grid)
    for (final cell in ClassicLudoPath.outerPath) {
      final rect = Rect.fromLTWH(cell.x * cs, cell.y * cs, cs, cs);
      canvas.drawRect(rect, pathCellPaint);
      canvas.drawRect(rect, pathBorder);
    }

    // Home columns (colored)
    for (int p = 0; p < playerCount.clamp(2, 4); p++) {
      final columnPaint = Paint()..color = playerColorList[p].withValues(alpha: 0.2);
      for (final cell in ClassicLudoPath.homeColumns[p]) {
        final rect = Rect.fromLTWH(cell.x * cs, cell.y * cs, cs, cs);
        canvas.drawRect(rect, columnPaint);
        canvas.drawRect(rect, pathBorder);
      }
    }

    // Start cells (colored)
    for (int p = 0; p < playerCount.clamp(2, 4); p++) {
      final startIdx = ClassicLudoPath.startIndices[p];
      final startCell = ClassicLudoPath.outerPath[startIdx];
      final startPaint = Paint()..color = playerColorList[p].withValues(alpha: 0.3);
      canvas.drawRect(
        Rect.fromLTWH(startCell.x * cs, startCell.y * cs, cs, cs),
        startPaint,
      );
    }
  }

  void _drawCenterHome(Canvas canvas, List<Color> playerColorList) {
    final cs = cellSize;
    final center = Offset(7.5 * cs, 7.5 * cs);

    // Draw 4 triangles for center home
    final trianglePaints = <Paint>[
      for (int i = 0; i < 4; i++)
        Paint()..color = playerColorList[i].withValues(alpha: 0.25),
    ];

    // Top triangle (Red)
    _drawTriangle(canvas,
        Offset(6 * cs, 6 * cs), Offset(9 * cs, 6 * cs), center, trianglePaints[0]);
    // Right triangle (Green)
    _drawTriangle(canvas,
        Offset(9 * cs, 6 * cs), Offset(9 * cs, 9 * cs), center, trianglePaints[1]);
    // Bottom triangle (Yellow)
    _drawTriangle(canvas,
        Offset(6 * cs, 9 * cs), Offset(9 * cs, 9 * cs), center, trianglePaints[2]);
    // Left triangle (Blue)
    _drawTriangle(canvas,
        Offset(6 * cs, 6 * cs), Offset(6 * cs, 9 * cs), center, trianglePaints[3]);

    // Center border
    final centerBorder = Paint()
      ..color = const Color(0xFF00F0FF).withValues(alpha: 0.3)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    canvas.drawRect(
      Rect.fromLTWH(6 * cs, 6 * cs, 3 * cs, 3 * cs),
      centerBorder,
    );
  }

  void _drawTriangle(Canvas canvas, Offset p1, Offset p2, Offset p3, Paint paint) {
    final path = Path()
      ..moveTo(p1.dx, p1.dy)
      ..lineTo(p2.dx, p2.dy)
      ..lineTo(p3.dx, p3.dy)
      ..close();
    canvas.drawPath(path, paint);
  }

  void _drawSafeMarkers(Canvas canvas) {
    final cs = cellSize;
    final safePaint = Paint()..color = const Color(0xFFFFE600).withValues(alpha: 0.4);

    for (final idx in ClassicLudoPath.safeIndices) {
      if (idx < ClassicLudoPath.outerPath.length) {
        final cell = ClassicLudoPath.outerPath[idx];
        // Draw star marker
        final cx = cell.x * cs + cs / 2;
        final cy = cell.y * cs + cs / 2;
        _drawStar(canvas, Offset(cx, cy), cs * 0.3, 5, safePaint);
      }
    }
  }

  void _drawStar(Canvas canvas, Offset center, double radius, int points, Paint paint) {
    final path = Path();
    final innerRadius = radius * 0.4;
    for (int i = 0; i < points * 2; i++) {
      final r = i.isEven ? radius : innerRadius;
      final angle = (pi / 2) - (i * pi / points);
      final x = center.dx + r * cos(angle);
      final y = center.dy - r * sin(angle);
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }
    path.close();
    canvas.drawPath(path, paint);
  }

  // --- Extended Board ---

  void _renderExtendedBoard(Canvas canvas) {
    final extPath = ExtendedLudoPath(playerCount);
    final scale = boardSize / 400.0;
    final centerX = 200.0 * scale;
    final centerY = 200.0 * scale;

    // Background
    canvas.drawRect(
      Rect.fromLTWH(0, 0, boardSize, boardSize),
      Paint()..color = const Color(0xFF0D0D1A),
    );

    // Draw outer ring
    final outerCellPaint = Paint()..color = const Color(0xFF1A1A2E);
    final outerBorderPaint = Paint()
      ..color = const Color(0xFF2A2A4A)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.5;

    final cellRadius = 8.0 * scale;

    for (int i = 0; i < extPath.outerPath.length; i++) {
      final cell = extPath.outerPath[i];
      final x = cell.x * scale;
      final y = cell.y * scale;

      // Check if safe
      final isSafe = extPath.safeIndices.contains(i);
      final paint = isSafe
          ? (Paint()..color = const Color(0xFFFFE600).withValues(alpha: 0.3))
          : outerCellPaint;

      canvas.drawCircle(Offset(x, y), cellRadius, paint);
      canvas.drawCircle(Offset(x, y), cellRadius, outerBorderPaint);
    }

    // Draw home columns
    for (int p = 0; p < playerCount; p++) {
      final color = players[p].color;
      final colPaint = Paint()..color = color.withValues(alpha: 0.25);
      final colBorder = Paint()
        ..color = color.withValues(alpha: 0.4)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1;

      for (final cell in extPath.homeColumns[p]) {
        final x = cell.x * scale;
        final y = cell.y * scale;
        canvas.drawCircle(Offset(x, y), cellRadius, colPaint);
        canvas.drawCircle(Offset(x, y), cellRadius, colBorder);
      }
    }

    // Draw home bases
    for (int p = 0; p < playerCount; p++) {
      final color = players[p].color;
      for (final cell in extPath.homeBases[p]) {
        final x = cell.x * scale;
        final y = cell.y * scale;
        canvas.drawCircle(
          Offset(x, y),
          cellRadius * 0.8,
          Paint()..color = color.withValues(alpha: 0.2),
        );
        canvas.drawCircle(
          Offset(x, y),
          cellRadius * 0.8,
          Paint()
            ..color = color.withValues(alpha: 0.3)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1,
        );
      }
    }

    // Center home area
    canvas.drawCircle(
      Offset(centerX, centerY),
      20 * scale,
      Paint()..color = const Color(0xFF1A1A2E),
    );
    canvas.drawCircle(
      Offset(centerX, centerY),
      20 * scale,
      Paint()
        ..color = const Color(0xFF00F0FF).withValues(alpha: 0.3)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5,
    );

    // Player color arcs around center
    for (int p = 0; p < playerCount; p++) {
      final startAngle = (2 * pi * p / playerCount) - pi / 2 - pi / playerCount;
      final sweepAngle = 2 * pi / playerCount;
      final arcPaint = Paint()
        ..color = players[p].color.withValues(alpha: 0.15)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 6 * scale;
      canvas.drawArc(
        Rect.fromCenter(
          center: Offset(centerX, centerY),
          width: 36 * scale,
          height: 36 * scale,
        ),
        startAngle,
        sweepAngle,
        false,
        arcPaint,
      );
    }
  }
}
