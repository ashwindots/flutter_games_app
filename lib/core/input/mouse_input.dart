import 'package:flutter/gestures.dart';

/// Handles mouse input for web platforms (aim, hover, click).
class MouseInput {
  final void Function(Offset position)? onMouseMove;
  final void Function(Offset position)? onClick;
  final void Function(Offset position)? onHoverStart;
  final void Function()? onHoverEnd;

  MouseInput({this.onMouseMove, this.onClick, this.onHoverStart, this.onHoverEnd});

  void onPointerHover(PointerHoverEvent event) {
    onMouseMove?.call(event.localPosition);
    onHoverStart?.call(event.localPosition);
  }

  void onPointerDown(PointerDownEvent event) {
    onClick?.call(event.localPosition);
  }

  void handleHoverExit() {
    onHoverEnd?.call();
  }
}
