import 'package:flutter/material.dart';

enum SwipeDirection { up, down, left, right }

/// Handles touch/swipe input for mobile platforms.
class TouchInput {
  final void Function(SwipeDirection direction)? onSwipe;
  final void Function(Offset position)? onTap;
  static const double minSwipeDistance = 30;

  Offset? _panStart;

  TouchInput({this.onSwipe, this.onTap});

  void onPanStart(DragStartDetails details) {
    _panStart = details.localPosition;
  }

  void onPanEnd(DragEndDetails details) {
    if (_panStart == null || onSwipe == null) return;
    final vel = details.velocity.pixelsPerSecond;
    if (vel.distance < minSwipeDistance) return;

    if (vel.dx.abs() > vel.dy.abs()) {
      onSwipe!(vel.dx > 0 ? SwipeDirection.right : SwipeDirection.left);
    } else {
      onSwipe!(vel.dy > 0 ? SwipeDirection.down : SwipeDirection.up);
    }
    _panStart = null;
  }

  void onTapUp(TapUpDetails details) {
    onTap?.call(details.localPosition);
  }
}
