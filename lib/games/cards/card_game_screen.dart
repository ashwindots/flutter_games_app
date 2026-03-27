import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../shared/app_theme.dart';
import '../../shared/score_service.dart';
import 'card_board.dart';
import 'card_game.dart';

class CardGameScreen extends ConsumerStatefulWidget {
  const CardGameScreen({super.key});

  @override
  ConsumerState<CardGameScreen> createState() => _CardGameScreenState();
}

class _CardGameScreenState extends ConsumerState<CardGameScreen> {
  late CardGameLogic _logic;
  bool _paused = false;

  @override
  void initState() {
    super.initState();
    _logic = CardGameLogic()
      ..onStateChanged = () {
        if (mounted) setState(() {});
      }
      ..onGameComplete = _handleWin;
    _logic.init();
  }

  @override
  void dispose() {
    _logic.dispose();
    super.dispose();
  }

  Future<void> _handleWin() async {
    final service = ref.read(scoreServiceProvider);
    await service.setCardHighScore(_logic.moves);
    ref.read(cardHighScoreProvider.notifier).state =
        await service.getCardHighScore();
    setState(() {});
  }

  void _restart() {
    _logic.init();
    _paused = false;
    setState(() {});
  }

  void _togglePause() {
    setState(() {
      _paused = !_paused;
      if (_paused) {
        _logic.stopwatch.stop();
      } else {
        _logic.stopwatch.start();
      }
    });
  }

  String _formatDuration(Duration d) {
    final min = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    final sec = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$min:$sec';
  }

  @override
  Widget build(BuildContext context) {
    final highScore = ref.watch(cardHighScoreProvider);

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            // HUD
            Padding(
              padding:
                  const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back,
                        color: AppTheme.neonBlue),
                    onPressed: () => context.go('/'),
                  ),
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'Moves: ${_logic.moves}  |  ${_formatDuration(_logic.elapsed)}',
                        style: const TextStyle(
                          color: AppTheme.neonYellow,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        highScore > 0
                            ? 'Best: $highScore moves'
                            : 'No record yet',
                        style: TextStyle(
                          color: AppTheme.neonYellow.withValues(alpha: 0.6),
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: Icon(
                          _paused ? Icons.play_arrow : Icons.pause,
                          color: AppTheme.neonBlue,
                        ),
                        onPressed: _togglePause,
                      ),
                      IconButton(
                        icon: const Icon(Icons.refresh,
                            color: AppTheme.neonBlue),
                        onPressed: _restart,
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            // Board
            Expanded(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 400),
                  child: _paused
                      ? const Center(
                          child: Text(
                            'PAUSED',
                            style: TextStyle(
                              color: AppTheme.neonBlue,
                              fontSize: 32,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        )
                      : Stack(
                          children: [
                            CardBoard(
                              emojis: _logic.emojis,
                              faceUp: _logic.faceUp,
                              matched: _logic.matched,
                              onCardTap: _logic.flipCard,
                            ),
                            if (_logic.isComplete) _buildWinOverlay(),
                          ],
                        ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildWinOverlay() {
    final highScore = ref.read(cardHighScoreProvider);
    return Container(
      color: Colors.black54,
      child: Center(
        child: Container(
          padding: const EdgeInsets.all(32),
          decoration: AppTheme.neonCardDecoration,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('🎉 YOU WIN!',
                  style: TextStyle(
                      color: AppTheme.neonGreen,
                      fontSize: 28,
                      fontWeight: FontWeight.bold)),
              const SizedBox(height: 12),
              Text('Moves: ${_logic.moves}',
                  style: const TextStyle(
                      color: AppTheme.neonYellow, fontSize: 20)),
              Text('Time: ${_formatDuration(_logic.elapsed)}',
                  style: const TextStyle(
                      color: AppTheme.neonYellow, fontSize: 16)),
              if (highScore > 0)
                Text('Best: $highScore moves',
                    style: const TextStyle(
                        color: AppTheme.textSecondary, fontSize: 14)),
              const SizedBox(height: 24),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ElevatedButton(
                    onPressed: _restart,
                    child: const Text('PLAY AGAIN'),
                  ),
                  const SizedBox(width: 12),
                  OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: AppTheme.neonBlue),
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
    );
  }
}
