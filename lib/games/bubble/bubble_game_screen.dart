import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../shared/app_theme.dart';
import '../../shared/score_service.dart';
import 'bubble_game.dart';

class BubbleGameScreen extends ConsumerStatefulWidget {
  const BubbleGameScreen({super.key});

  @override
  ConsumerState<BubbleGameScreen> createState() => _BubbleGameScreenState();
}

class _BubbleGameScreenState extends ConsumerState<BubbleGameScreen> {
  late BubbleGame _game;
  int _score = 0;
  bool _isGameOver = false;

  @override
  void initState() {
    super.initState();
    _game = BubbleGame();
    _game.onScoreChanged = () => setState(() => _score = _game.score);
    _game.onGameOver = _handleGameOver;
  }

  Future<void> _handleGameOver() async {
    final service = ref.read(scoreServiceProvider);
    await service.setBubbleHighScore(_game.score);
    ref.read(bubbleHighScoreProvider.notifier).state =
        await service.getBubbleHighScore();
    setState(() => _isGameOver = true);
  }

  @override
  Widget build(BuildContext context) {
    final highScore = ref.watch(bubbleHighScoreProvider);

    return Scaffold(
      body: Stack(
        children: [
          GameWidget(game: _game),
          // HUD
          SafeArea(
            child: Padding(
              padding:
                  const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back, color: AppTheme.neonBlue),
                    onPressed: () => context.go('/'),
                  ),
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text('Score: $_score',
                          style: const TextStyle(
                              color: AppTheme.neonPink,
                              fontSize: 18,
                              fontWeight: FontWeight.bold)),
                      Text('Best: $highScore',
                          style: TextStyle(
                              color: AppTheme.neonPink.withValues(alpha: 0.6),
                              fontSize: 12)),
                    ],
                  ),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: Icon(
                          _game.state == BubbleGameState.paused
                              ? Icons.play_arrow
                              : Icons.pause,
                          color: AppTheme.neonBlue,
                        ),
                        onPressed: () {
                          _game.togglePause();
                          setState(() {});
                        },
                      ),
                      IconButton(
                        icon: const Icon(Icons.refresh,
                            color: AppTheme.neonBlue),
                        onPressed: () {
                          _game.restart();
                          setState(() {
                            _score = 0;
                            _isGameOver = false;
                          });
                        },
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          // Game Over overlay
          if (_isGameOver)
            Container(
              color: Colors.black54,
              child: Center(
                child: Container(
                  padding: const EdgeInsets.all(32),
                  decoration: AppTheme.neonCardDecoration,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text('GAME OVER',
                          style: TextStyle(
                              color: AppTheme.neonPink,
                              fontSize: 28,
                              fontWeight: FontWeight.bold)),
                      const SizedBox(height: 12),
                      Text('Score: $_score',
                          style: const TextStyle(
                              color: AppTheme.neonGreen, fontSize: 20)),
                      Text('Best: $highScore',
                          style: const TextStyle(
                              color: AppTheme.textSecondary, fontSize: 14)),
                      const SizedBox(height: 24),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          ElevatedButton(
                            onPressed: () {
                              _game.restart();
                              setState(() {
                                _score = 0;
                                _isGameOver = false;
                              });
                            },
                            child: const Text('RETRY'),
                          ),
                          const SizedBox(width: 12),
                          OutlinedButton(
                            style: OutlinedButton.styleFrom(
                              side:
                                  const BorderSide(color: AppTheme.neonBlue),
                              foregroundColor: AppTheme.neonBlue,
                            ),
                            onPressed: () => context.go('/'),
                            child: const Text('HOME'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
