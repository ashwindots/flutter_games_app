import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../../shared/app_theme.dart';

class GameCardWeb extends StatefulWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color accentColor;
  final String highScore;
  final VoidCallback onTap;
  final int delay;

  const GameCardWeb({
    super.key,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.accentColor,
    required this.highScore,
    required this.onTap,
    this.delay = 0,
  });

  @override
  State<GameCardWeb> createState() => _GameCardWebState();
}

class _GameCardWebState extends State<GameCardWeb> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final cardBg = AppTheme.adaptiveCard(context);
    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          transform: _hovered
              ? Matrix4.diagonal3Values(1.03, 1.03, 1.0)
              : Matrix4.identity(),
          transformAlignment: Alignment.center,
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: cardBg,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: _hovered
                  ? widget.accentColor.withValues(alpha: 0.7)
                  : widget.accentColor.withValues(alpha: 0.3),
              width: _hovered ? 2 : 1,
            ),
            boxShadow: [
              BoxShadow(
                color: widget.accentColor
                    .withValues(alpha: _hovered ? 0.3 : 0.12),
                blurRadius: _hovered ? 24 : 12,
                spreadRadius: _hovered ? 2 : 0,
              ),
            ],
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 72,
                height: 72,
                decoration: BoxDecoration(
                  color: widget.accentColor.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(18),
                ),
                child:
                    Icon(widget.icon, color: widget.accentColor, size: 40),
              ),
              const SizedBox(height: 16),
              Text(
                widget.title,
                style: TextStyle(
                  color: widget.accentColor,
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                widget.subtitle,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: AppTheme.adaptiveTextSecondary(context),
                  fontSize: 13,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                widget.highScore,
                style: TextStyle(
                  color: widget.accentColor.withValues(alpha: 0.8),
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    )
        .animate()
        .fadeIn(
            delay: Duration(milliseconds: 300 + widget.delay),
            duration: 500.ms)
        .slideY(begin: 0.08, end: 0, duration: 400.ms);
  }
}
