import 'dart:math';

import 'package:flame/components.dart';
import 'package:flutter/material.dart';

import 'bubble_component.dart';
import 'bubble_game.dart';

class ShooterComponent extends PositionComponent
    with HasGameReference<BubbleGame> {
  double aimAngle = -pi / 2; // pointing up
  int nextColorIndex = 0;
  final Random _random = Random();

  ShooterComponent();

  @override
  Future<void> onLoad() async {
    pickNextColor();
  }

  void pickNextColor() {
    nextColorIndex = _random.nextInt(BubbleComponent.bubbleColors.length);
  }

  void updateAim(Vector2 target) {
    final shooterPos = Vector2(game.size.x / 2, game.size.y - 60);
    final diff = target - shooterPos;
    aimAngle = diff.screenAngle();
    // Clamp so player can't shoot downward
    aimAngle = aimAngle.clamp(-pi + 0.15, -0.15);
  }

  BubbleComponent shoot() {
    final shooterPos = Vector2(game.size.x / 2, game.size.y - 60);
    final bubble = BubbleComponent(
      colorIndex: nextColorIndex,
      gridRow: -1,
      gridCol: -1,
      isProjectile: true,
      position: shooterPos.clone(),
    );
    pickNextColor();
    return bubble;
  }

  @override
  void render(Canvas canvas) {
    final centerX = game.size.x / 2;
    final centerY = game.size.y - 60;

    // Draw aim line
    final aimPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.3)
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;

    const lineLength = 120.0;
    final endX = centerX + lineLength * cos(aimAngle);
    final endY = centerY + lineLength * sin(aimAngle);

    // Draw dashed aim line
    final dashCount = 8;
    for (int i = 0; i < dashCount; i++) {
      final t1 = i / dashCount;
      final t2 = (i + 0.5) / dashCount;
      canvas.drawLine(
        Offset(centerX + (endX - centerX) * t1, centerY + (endY - centerY) * t1),
        Offset(centerX + (endX - centerX) * t2, centerY + (endY - centerY) * t2),
        aimPaint,
      );
    }

    // Draw shooter base
    final basePaint = Paint()
      ..color = const Color(0xFF1A1A2E)
      ..style = PaintingStyle.fill;
    canvas.drawCircle(Offset(centerX, centerY), 24, basePaint);

    // Draw next bubble preview
    final previewPaint = Paint()
      ..color = BubbleComponent.bubbleColors[nextColorIndex];
    canvas.drawCircle(Offset(centerX, centerY), 16, previewPaint);

    // Draw border
    final borderPaint = Paint()
      ..color = const Color(0xFF00F0FF).withValues(alpha: 0.5)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    canvas.drawCircle(Offset(centerX, centerY), 24, borderPaint);
  }
}
