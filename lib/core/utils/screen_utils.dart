import 'dart:math';

import 'package:flutter/material.dart';

import '../responsive/breakpoints.dart';

class ScreenUtils {
  ScreenUtils._();

  /// Get game canvas size that maintains aspect ratio and respects platform constraints.
  static Size gameCanvasSize(BuildContext context, {double maxWidth = 800}) {
    final media = MediaQuery.sizeOf(context);
    final padding = MediaQuery.paddingOf(context);
    final availW = media.width - padding.left - padding.right;
    final availH = media.height - padding.top - padding.bottom;

    if (Breakpoints.isDesktop(media.width)) {
      // Web/desktop: constrain max width, center
      final w = min(availW * 0.85, maxWidth);
      final h = availH * 0.9;
      return Size(w, h);
    } else if (Breakpoints.isTablet(media.width)) {
      final w = min(availW * 0.8, maxWidth);
      final h = availH * 0.85;
      return Size(w, h);
    } else {
      // Mobile: full screen
      return Size(availW, availH);
    }
  }

  /// Scale factor relative to a 375px-wide reference (iPhone SE).
  static double scaleFactor(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    return (width / 375).clamp(0.8, 1.6);
  }

  /// Responsive font size.
  static double fontSize(BuildContext context, double base) {
    return base * scaleFactor(context);
  }

  /// Responsive padding.
  static double padding(BuildContext context, double base) {
    return base * scaleFactor(context);
  }

  /// Responsive icon size.
  static double iconSize(BuildContext context, double base) {
    return base * scaleFactor(context);
  }

  /// Board size for games like Ludo.
  static double boardSize(BuildContext context, {double maxSize = 700}) {
    final media = MediaQuery.sizeOf(context);
    final padding = MediaQuery.paddingOf(context);
    final availW = media.width - padding.left - padding.right;
    final availH = media.height - padding.top - padding.bottom;

    if (Breakpoints.isMobile(media.width)) {
      return min(availW, availH) * 0.9;
    } else {
      return min(min(availW, availH) * 0.85, maxSize);
    }
  }
}
