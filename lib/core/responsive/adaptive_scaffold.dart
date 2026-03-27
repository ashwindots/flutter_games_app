import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../shared/app_theme.dart';
import 'responsive_layout.dart';

/// Provides a sidebar on web/tablet and nothing on mobile (mobile uses its own nav).
class AdaptiveScaffold extends StatelessWidget {
  final Widget child;
  final int selectedIndex;

  const AdaptiveScaffold({
    super.key,
    required this.child,
    this.selectedIndex = 0,
  });

  static const _destinations = [
    _NavItem(icon: Icons.home, label: 'Home', path: '/'),
    _NavItem(icon: Icons.pest_control, label: 'Snake', path: '/snake'),
    _NavItem(icon: Icons.bubble_chart, label: 'Bubble', path: '/bubble'),
    _NavItem(icon: Icons.style, label: 'Cards', path: '/cards'),
    _NavItem(icon: Icons.casino, label: 'Ludo', path: '/ludo'),
  ];

  @override
  Widget build(BuildContext context) {
    final screenType = ResponsiveLayout.of(context);
    if (screenType == ScreenType.mobile) return child;

    return Row(
      children: [
        NavigationRail(
          backgroundColor: AppTheme.surface,
          selectedIndex: selectedIndex,
          onDestinationSelected: (index) {
            context.go(_destinations[index].path);
          },
          labelType: screenType == ScreenType.desktop
              ? NavigationRailLabelType.all
              : NavigationRailLabelType.selected,
          leading: Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Text(
              '🎮',
              style: const TextStyle(fontSize: 28),
            ),
          ),
          destinations: [
            for (final d in _destinations)
              NavigationRailDestination(
                icon: Icon(d.icon),
                label: Text(d.label),
              ),
          ],
        ),
        const VerticalDivider(thickness: 1, width: 1, color: AppTheme.cardColor),
        Expanded(child: child),
      ],
    );
  }
}

class _NavItem {
  final IconData icon;
  final String label;
  final String path;
  const _NavItem({required this.icon, required this.label, required this.path});
}
