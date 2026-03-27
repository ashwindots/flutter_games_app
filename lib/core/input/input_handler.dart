import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../utils/platform_helper.dart';
import 'keyboard_input.dart';
import 'mouse_input.dart';
import 'touch_input.dart';

/// Unified input router that delegates to the appropriate platform handler.
class InputHandler {
  final KeyboardInput? keyboard;
  final TouchInput? touch;
  final MouseInput? mouse;

  InputHandler({this.keyboard, this.touch, this.mouse});

  /// Create an InputHandler configured for the current platform.
  factory InputHandler.forPlatform({
    void Function(LogicalKeyboardKey key)? onKeyDown,
    void Function(SwipeDirection direction)? onSwipe,
    void Function(Offset position)? onTap,
    void Function(Offset position)? onMouseMove,
    void Function(Offset position)? onClick,
  }) {
    return InputHandler(
      keyboard: PlatformHelper.hasKeyboard
          ? KeyboardInput(onKeyDown: onKeyDown)
          : null,
      touch: TouchInput(onSwipe: onSwipe, onTap: onTap),
      mouse: PlatformHelper.isWeb
          ? MouseInput(onMouseMove: onMouseMove, onClick: onClick)
          : null,
    );
  }

  /// Wrap a child widget with appropriate gesture/pointer detectors.
  Widget wrapWidget({required Widget child}) {
    Widget result = child;

    if (touch != null) {
      result = GestureDetector(
        onPanStart: touch!.onPanStart,
        onPanEnd: touch!.onPanEnd,
        onTapUp: touch!.onTapUp,
        child: result,
      );
    }

    if (mouse != null) {
      result = MouseRegion(
        onHover: mouse!.onPointerHover,
        onExit: (_) => mouse!.handleHoverExit(),
        child: Listener(
          onPointerDown: mouse!.onPointerDown,
          child: result,
        ),
      );
    }

    return result;
  }

  /// Handle a Flame keyboard event.
  KeyEventResult handleKeyEvent(KeyEvent event, Set<LogicalKeyboardKey> keysPressed) {
    return keyboard?.handleKeyEvent(event, keysPressed) ?? KeyEventResult.ignored;
  }
}
