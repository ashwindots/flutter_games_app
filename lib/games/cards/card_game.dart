import 'dart:async';

import 'package:flutter/material.dart';

/// Game logic for the card match game, separate from UI.
class CardGameLogic {
  static const List<String> _allEmojis = [
    '🐶', '🐱', '🐼', '🦊', '🐸', '🐵', '🐷', '🐔',
    '🦄', '🐙', '🐢', '🐬', '🦋', '🌸', '🍄', '🎃',
  ];

  late List<String> emojis;
  late List<bool> faceUp;
  late List<bool> matched;
  int moves = 0;
  int matchesFound = 0;
  int? firstFlipped;
  bool _locked = false;
  bool isComplete = false;

  final Stopwatch stopwatch = Stopwatch();
  Timer? _timer;
  VoidCallback? onStateChanged;
  VoidCallback? onGameComplete;

  int get pairs => 8;
  int get totalCards => pairs * 2;
  Duration get elapsed => stopwatch.elapsed;

  void init() {
    final selected = List<String>.from(_allEmojis)..shuffle();
    final pairEmojis = selected.sublist(0, pairs);
    emojis = [...pairEmojis, ...pairEmojis]..shuffle();
    faceUp = List.filled(totalCards, false);
    matched = List.filled(totalCards, false);
    moves = 0;
    matchesFound = 0;
    firstFlipped = null;
    _locked = false;
    isComplete = false;
    stopwatch.reset();
    stopwatch.start();
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      onStateChanged?.call();
    });
  }

  void flipCard(int index) {
    if (_locked || faceUp[index] || matched[index]) return;

    faceUp[index] = true;
    onStateChanged?.call();

    if (firstFlipped == null) {
      firstFlipped = index;
    } else {
      moves++;
      _locked = true;
      final first = firstFlipped!;
      firstFlipped = null;

      if (emojis[first] == emojis[index]) {
        // Match!
        matched[first] = true;
        matched[index] = true;
        matchesFound++;
        _locked = false;
        onStateChanged?.call();

        if (matchesFound == pairs) {
          stopwatch.stop();
          _timer?.cancel();
          isComplete = true;
          onGameComplete?.call();
        }
      } else {
        // Mismatch — flip back after delay
        Future.delayed(const Duration(milliseconds: 800), () {
          faceUp[first] = false;
          faceUp[index] = false;
          _locked = false;
          onStateChanged?.call();
        });
      }
    }
  }

  void dispose() {
    _timer?.cancel();
    stopwatch.stop();
  }
}
