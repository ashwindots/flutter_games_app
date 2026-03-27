import 'package:flutter/material.dart';

import '../../shared/app_theme.dart';

class CardComponent extends StatelessWidget {
  final String emoji;
  final bool isFaceUp;
  final bool isMatched;
  final VoidCallback onTap;

  const CardComponent({
    super.key,
    required this.emoji,
    required this.isFaceUp,
    required this.isMatched,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: isMatched ? null : onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeInOut,
        decoration: BoxDecoration(
          color: isMatched
              ? AppTheme.neonGreen.withValues(alpha: 0.15)
              : isFaceUp
                  ? AppTheme.cardColor
                  : AppTheme.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isMatched
                ? AppTheme.neonGreen.withValues(alpha: 0.6)
                : isFaceUp
                    ? AppTheme.neonYellow.withValues(alpha: 0.6)
                    : AppTheme.neonBlue.withValues(alpha: 0.3),
            width: isMatched ? 2 : 1.5,
          ),
          boxShadow: [
            if (isFaceUp || isMatched)
              BoxShadow(
                color: (isMatched ? AppTheme.neonGreen : AppTheme.neonYellow)
                    .withValues(alpha: 0.2),
                blurRadius: 8,
              ),
          ],
        ),
        child: Center(
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 250),
            child: isFaceUp || isMatched
                ? Text(
                    emoji,
                    key: const ValueKey('front'),
                    style: const TextStyle(fontSize: 32),
                  )
                : const Text(
                    '?',
                    key: ValueKey('back'),
                    style: TextStyle(
                      fontSize: 28,
                      color: AppTheme.neonBlue,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
          ),
        ),
      ),
    );
  }
}
