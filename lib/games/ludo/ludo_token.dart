import 'package:flame/components.dart';
import 'package:flame/effects.dart';
import 'package:flutter/material.dart';

import 'ludo_game.dart';

class LudoToken extends CircleComponent with HasGameReference<LudoGame> {
  final int playerIndex;
  final int tokenIndex;
  final Color color;
  bool highlighted = false;

  LudoToken({
    required this.playerIndex,
    required this.tokenIndex,
    required this.color,
    required Vector2 position,
    required double radius,
  }) : super(
          position: position,
          radius: radius,
          anchor: Anchor.center,
        );

  @override
  void render(Canvas canvas) {
    // Shadow
    canvas.drawCircle(
      Offset(radius, radius + 2),
      radius - 1,
      Paint()..color = Colors.black.withValues(alpha: 0.3),
    );

    // Main circle
    final mainPaint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;
    canvas.drawCircle(Offset(radius, radius), radius - 1, mainPaint);

    // Inner highlight
    final innerPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.3)
      ..style = PaintingStyle.fill;
    canvas.drawCircle(Offset(radius - 2, radius - 2), radius * 0.4, innerPaint);

    // Border
    final borderPaint = Paint()
      ..color = highlighted
          ? Colors.white
          : color.computeLuminance() > 0.5
              ? Colors.black.withValues(alpha: 0.4)
              : Colors.white.withValues(alpha: 0.3)
      ..style = PaintingStyle.stroke
      ..strokeWidth = highlighted ? 2.5 : 1.5;
    canvas.drawCircle(Offset(radius, radius), radius - 1, borderPaint);

    // Highlight glow
    if (highlighted) {
      final glowPaint = Paint()
        ..color = Colors.white.withValues(alpha: 0.2)
        ..maskFilter = const MaskFilter.blur(BlurStyle.outer, 6);
      canvas.drawCircle(Offset(radius, radius), radius + 2, glowPaint);
    }

    // Token number
    final textPainter = TextPainter(
      text: TextSpan(
        text: '${tokenIndex + 1}',
        style: TextStyle(
          color: color.computeLuminance() > 0.5 ? Colors.black87 : Colors.white,
          fontSize: radius * 0.8,
          fontWeight: FontWeight.bold,
        ),
      ),
      textDirection: TextDirection.ltr,
    );
    textPainter.layout();
    textPainter.paint(
      canvas,
      Offset(radius - textPainter.width / 2, radius - textPainter.height / 2),
    );
  }

  /// Animate movement to a new position.
  void animateMoveTo(Vector2 target, {double duration = 0.3}) {
    add(
      MoveEffect.to(
        target,
        EffectController(duration: duration, curve: Curves.easeInOut),
      ),
    );
  }

  /// Animate a bounce (e.g. when captured).
  void animateBounce() {
    add(
      ScaleEffect.by(
        Vector2.all(1.3),
        EffectController(
          duration: 0.15,
          reverseDuration: 0.15,
          curve: Curves.easeInOut,
        ),
      ),
    );
  }
}
