import 'dart:math';

import 'package:flame/components.dart';
import 'package:flame/effects.dart';
import 'package:flutter/material.dart';

import 'ludo_game.dart';

class LudoDice extends PositionComponent with HasGameReference<LudoGame> {
  int value = 1;
  bool isRolling = false;
  double _rollTimer = 0;
  final double _rollDuration = 0.6;
  int _rollFrames = 0;
  final Random _random = Random();
  VoidCallback? onRollComplete;

  static const double diceSize = 56;

  LudoDice({super.position})
      : super(size: Vector2.all(diceSize), anchor: Anchor.center);

  void roll() {
    if (isRolling) return;
    isRolling = true;
    _rollTimer = 0;
    _rollFrames = 0;

    // Add a shake effect
    add(
      MoveEffect.by(
        Vector2(4, 0),
        EffectController(
          duration: 0.05,
          repeatCount: 6,
          reverseDuration: 0.05,
        ),
      ),
    );
  }

  @override
  void update(double dt) {
    super.update(dt);
    if (!isRolling) return;

    _rollTimer += dt;
    _rollFrames++;

    // Change face rapidly during roll
    if (_rollFrames % 3 == 0) {
      value = _random.nextInt(6) + 1;
    }

    if (_rollTimer >= _rollDuration) {
      isRolling = false;
      value = _random.nextInt(6) + 1;
      onRollComplete?.call();
    }
  }

  @override
  void render(Canvas canvas) {
    final rect = Rect.fromLTWH(0, 0, diceSize, diceSize);
    final rrect = RRect.fromRectAndRadius(rect, const Radius.circular(10));

    // Background
    final bgPaint = Paint()
      ..color = isRolling
          ? const Color(0xFF2A2A4A)
          : const Color(0xFF1A1A2E);
    canvas.drawRRect(rrect, bgPaint);

    // Border
    final borderPaint = Paint()
      ..color = isRolling
          ? const Color(0xFFFFE600)
          : const Color(0xFF00F0FF).withValues(alpha: 0.6)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    canvas.drawRRect(rrect, borderPaint);

    // Glow when rolling
    if (isRolling) {
      final glowPaint = Paint()
        ..color = const Color(0xFFFFE600).withValues(alpha: 0.2)
        ..maskFilter = const MaskFilter.blur(BlurStyle.outer, 8);
      canvas.drawRRect(rrect, glowPaint);
    }

    // Draw dots
    _drawDots(canvas, value);
  }

  void _drawDots(Canvas canvas, int val) {
    final dotPaint = Paint()..color = Colors.white;
    const r = 4.5;
    final cx = diceSize / 2;
    final cy = diceSize / 2;
    const offset = 14.0;

    final positions = <Offset>[];

    switch (val) {
      case 1:
        positions.add(Offset(cx, cy));
        break;
      case 2:
        positions.add(Offset(cx - offset, cy - offset));
        positions.add(Offset(cx + offset, cy + offset));
        break;
      case 3:
        positions.add(Offset(cx - offset, cy - offset));
        positions.add(Offset(cx, cy));
        positions.add(Offset(cx + offset, cy + offset));
        break;
      case 4:
        positions.add(Offset(cx - offset, cy - offset));
        positions.add(Offset(cx + offset, cy - offset));
        positions.add(Offset(cx - offset, cy + offset));
        positions.add(Offset(cx + offset, cy + offset));
        break;
      case 5:
        positions.add(Offset(cx - offset, cy - offset));
        positions.add(Offset(cx + offset, cy - offset));
        positions.add(Offset(cx, cy));
        positions.add(Offset(cx - offset, cy + offset));
        positions.add(Offset(cx + offset, cy + offset));
        break;
      case 6:
        positions.add(Offset(cx - offset, cy - offset));
        positions.add(Offset(cx + offset, cy - offset));
        positions.add(Offset(cx - offset, cy));
        positions.add(Offset(cx + offset, cy));
        positions.add(Offset(cx - offset, cy + offset));
        positions.add(Offset(cx + offset, cy + offset));
        break;
    }

    for (final p in positions) {
      canvas.drawCircle(p, r, dotPaint);
    }
  }
}
