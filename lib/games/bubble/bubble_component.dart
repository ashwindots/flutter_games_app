import 'package:flame/collisions.dart';
import 'package:flame/components.dart';
import 'package:flutter/material.dart';

import 'bubble_game.dart';

class BubbleComponent extends CircleComponent
    with HasGameReference<BubbleGame>, CollisionCallbacks {
  final int colorIndex;
  int gridRow;
  int gridCol;
  bool isProjectile;
  bool popping = false;
  double _popTimer = 0;

  static const double bubbleRadius = 18.0;
  static const List<Color> bubbleColors = [
    Color(0xFFFF2079), // pink
    Color(0xFF39FF14), // green
    Color(0xFF00F0FF), // blue
    Color(0xFFFFE600), // yellow
    Color(0xFFBF00FF), // purple
    Color(0xFFFF6600), // orange
  ];

  BubbleComponent({
    required this.colorIndex,
    required this.gridRow,
    required this.gridCol,
    this.isProjectile = false,
    super.position,
  }) : super(
          radius: bubbleRadius,
          paint: Paint()..color = bubbleColors[colorIndex],
          anchor: Anchor.center,
        );

  @override
  Future<void> onLoad() async {
    super.onLoad();
    add(CircleHitbox());
  }

  void startPop() {
    popping = true;
    _popTimer = 0;
  }

  @override
  void update(double dt) {
    super.update(dt);
    if (popping) {
      _popTimer += dt;
      final scale = (1.0 - _popTimer * 4).clamp(0.0, 1.0);
      super.radius = bubbleRadius * scale;
      paint.color = paint.color.withValues(alpha: scale);
      if (scale <= 0) {
        removeFromParent();
      }
    }
  }
}
