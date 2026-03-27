import 'package:flutter/material.dart';

import 'breakpoints.dart';

enum ScreenType { mobile, tablet, desktop }

/// Builds different layouts based on current screen width.
class ResponsiveLayout extends StatelessWidget {
  final Widget mobile;
  final Widget? tablet;
  final Widget? desktop;

  const ResponsiveLayout({
    super.key,
    required this.mobile,
    this.tablet,
    this.desktop,
  });

  static ScreenType of(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    if (Breakpoints.isDesktop(width)) return ScreenType.desktop;
    if (Breakpoints.isTablet(width)) return ScreenType.tablet;
    return ScreenType.mobile;
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (Breakpoints.isDesktop(constraints.maxWidth)) {
          return desktop ?? tablet ?? mobile;
        }
        if (Breakpoints.isTablet(constraints.maxWidth)) {
          return tablet ?? mobile;
        }
        return mobile;
      },
    );
  }
}
