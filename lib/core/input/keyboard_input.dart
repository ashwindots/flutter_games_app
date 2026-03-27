import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

/// Handles keyboard input for web/desktop platforms.
class KeyboardInput {
  final void Function(LogicalKeyboardKey key)? onKeyDown;

  KeyboardInput({this.onKeyDown});

  KeyEventResult handleKeyEvent(KeyEvent event, Set<LogicalKeyboardKey> keysPressed) {
    if (event is KeyDownEvent && onKeyDown != null) {
      onKeyDown!(event.logicalKey);
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }
}
