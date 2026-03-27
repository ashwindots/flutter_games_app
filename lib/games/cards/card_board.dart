import 'package:flutter/material.dart';

import 'card_component.dart';

class CardBoard extends StatelessWidget {
  final List<String> emojis;
  final List<bool> faceUp;
  final List<bool> matched;
  final ValueChanged<int> onCardTap;

  const CardBoard({
    super.key,
    required this.emojis,
    required this.faceUp,
    required this.matched,
    required this.onCardTap,
  });

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.all(12),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 4,
        mainAxisSpacing: 10,
        crossAxisSpacing: 10,
        childAspectRatio: 0.85,
      ),
      itemCount: emojis.length,
      itemBuilder: (context, index) {
        return CardComponent(
          emoji: emojis[index],
          isFaceUp: faceUp[index],
          isMatched: matched[index],
          onTap: () => onCardTap(index),
        );
      },
    );
  }
}
