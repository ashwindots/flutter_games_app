import 'dart:async';

import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../shared/app_theme.dart';
import 'ludo_controller.dart';
import 'ludo_game.dart';
import 'ludo_player.dart';

class LudoGameScreen extends StatefulWidget {
  final List<LudoPlayer> players;

  const LudoGameScreen({super.key, required this.players});

  @override
  State<LudoGameScreen> createState() => _LudoGameScreenState();
}

class _LudoGameScreenState extends State<LudoGameScreen> {
  late LudoController _controller;
  late LudoGame _game;
  Timer? _cpuTimer;
  Timer? _turnTimer;

  @override
  void initState() {
    super.initState();
    _controller = LudoController(players: widget.players, timerEnabled: true);
    _game = LudoGame(controller: _controller);
    _game.onStateChanged = () => setState(() {});
    _controller.addListener(_onControllerChanged);
    _startTurnTimer();
  }

  void _onControllerChanged() {
    setState(() {});
    _scheduleCpuRoll();
  }

  void _scheduleCpuRoll() {
    _cpuTimer?.cancel();
    if (_controller.phase == LudoPhase.waitingForRoll &&
        _controller.currentPlayer.type == PlayerType.cpu &&
        !_controller.isGameOver) {
      _cpuTimer = Timer(const Duration(milliseconds: 800), () {
        if (mounted) _game.cpuRoll();
      });
    }
  }

  void _startTurnTimer() {
    _turnTimer?.cancel();
    _turnTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (_controller.timerEnabled && !_game.isPaused) {
        _controller.onTimerTick();
      }
    });
  }

  @override
  void dispose() {
    _cpuTimer?.cancel();
    _turnTimer?.cancel();
    _controller.removeListener(_onControllerChanged);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // Game canvas
          GameWidget(game: _game),

          // HUD overlay
          SafeArea(child: _buildHud()),

          // Bottom panel
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: _buildBottomPanel(),
          ),

          // Game over overlay
          if (_controller.isGameOver) _buildGameOverOverlay(),

          // Pause overlay
          if (_game.isPaused && !_controller.isGameOver) _buildPauseOverlay(),
        ],
      ),
    );
  }

  Widget _buildHud() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          IconButton(
            icon: const Icon(Icons.arrow_back, color: AppTheme.neonBlue, size: 22),
            onPressed: () => context.go('/'),
          ),
          // Current player indicator
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              color: _controller.currentPlayer.color.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: _controller.currentPlayer.color.withValues(alpha: 0.5),
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 14,
                  height: 14,
                  decoration: BoxDecoration(
                    color: _controller.currentPlayer.color,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 6),
                Text(
                  _controller.currentPlayer.name,
                  style: TextStyle(
                    color: _controller.currentPlayer.color,
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                if (_controller.timerEnabled) ...[
                  const SizedBox(width: 8),
                  Text(
                    '${_controller.turnTimeLeft}s',
                    style: TextStyle(
                      color: _controller.turnTimeLeft <= 5
                          ? AppTheme.neonPink
                          : AppTheme.textSecondary,
                      fontSize: 12,
                    ),
                  ),
                ],
              ],
            ),
          ),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconButton(
                icon: Icon(
                  _game.isPaused ? Icons.play_arrow : Icons.pause,
                  color: AppTheme.neonBlue,
                  size: 22,
                ),
                onPressed: () {
                  _game.togglePause();
                  setState(() {});
                },
              ),
              IconButton(
                icon: const Icon(Icons.refresh, color: AppTheme.neonBlue, size: 22),
                onPressed: () {
                  _game.restart();
                  setState(() {});
                  _scheduleCpuRoll();
                },
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildBottomPanel() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: AppTheme.surface.withValues(alpha: 0.95),
        border: Border(top: BorderSide(color: AppTheme.neonBlue.withValues(alpha: 0.2))),
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Dice info
            if (_controller.lastDiceValue != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      'Rolled: ${_controller.lastDiceValue}',
                      style: const TextStyle(
                        color: AppTheme.neonYellow,
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                    if (_controller.phase == LudoPhase.waitingForTokenSelect)
                      const Text(
                        '  — Tap a token to move',
                        style: TextStyle(color: AppTheme.textSecondary, fontSize: 12),
                      ),
                  ],
                ),
              ),
            // Score row
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  for (final player in _controller.players)
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: player.color.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(
                            color: player.color.withValues(alpha: 0.3),
                            width: player.index == _controller.currentPlayerIndex ? 1.5 : 0.5,
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 10,
                              height: 10,
                              decoration: BoxDecoration(
                                color: player.color,
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 4),
                            Text(
                              '${player.tokensAtHome}/4',
                              style: TextStyle(
                                color: player.color,
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            if (player.finishOrder > 0) ...[
                              const SizedBox(width: 3),
                              Text(
                                _getMedal(player.finishOrder),
                                style: const TextStyle(fontSize: 12),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),
            // Roll button
            if (_controller.phase == LudoPhase.waitingForRoll &&
                _controller.currentPlayer.type == PlayerType.human)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: SizedBox(
                  width: 140,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.neonOrange,
                      padding: const EdgeInsets.symmetric(vertical: 10),
                    ),
                    onPressed: () => _game.cpuRoll(),
                    child: const Text('🎲 ROLL', style: TextStyle(fontSize: 15)),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildGameOverOverlay() {
    return Container(
      color: Colors.black54,
      child: Center(
        child: Container(
          margin: const EdgeInsets.all(24),
          padding: const EdgeInsets.all(24),
          decoration: AppTheme.neonCardDecoration,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'GAME OVER',
                style: TextStyle(
                  color: AppTheme.neonOrange,
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'LEADERBOARD',
                style: TextStyle(color: AppTheme.textSecondary, fontSize: 13),
              ),
              const SizedBox(height: 12),
              ...List.generate(_controller.finishOrder.length, (rank) {
                final pIdx = _controller.finishOrder[rank];
                final player = _controller.players[pIdx];
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 3),
                  child: Row(
                    children: [
                      Text(
                        _getMedal(rank + 1),
                        style: const TextStyle(fontSize: 20),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        width: 18,
                        height: 18,
                        decoration: BoxDecoration(
                          color: player.color,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        player.name,
                        style: TextStyle(
                          color: player.color,
                          fontSize: 15,
                          fontWeight: rank == 0 ? FontWeight.bold : FontWeight.normal,
                        ),
                      ),
                    ],
                  ),
                );
              }),
              const SizedBox(height: 20),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(backgroundColor: AppTheme.neonOrange),
                    onPressed: () {
                      _game.restart();
                      setState(() {});
                      _scheduleCpuRoll();
                    },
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

  Widget _buildPauseOverlay() {
    return Container(
      color: Colors.black54,
      child: Center(
        child: Container(
          padding: const EdgeInsets.all(32),
          decoration: AppTheme.neonCardDecoration,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'PAUSED',
                style: TextStyle(
                  color: AppTheme.neonBlue,
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: () {
                  _game.togglePause();
                  setState(() {});
                },
                child: const Text('RESUME'),
              ),
              const SizedBox(height: 12),
              OutlinedButton(
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: AppTheme.neonBlue),
                  foregroundColor: AppTheme.neonBlue,
                ),
                onPressed: () {
                  _game.restart();
                  _game.togglePause();
                  setState(() {});
                  _scheduleCpuRoll();
                },
                child: const Text('RESTART'),
              ),
              const SizedBox(height: 12),
              OutlinedButton(
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: AppTheme.neonPink),
                  foregroundColor: AppTheme.neonPink,
                ),
                onPressed: () => context.go('/'),
                child: const Text('HOME'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _getMedal(int rank) {
    switch (rank) {
      case 1:
        return '🥇';
      case 2:
        return '🥈';
      case 3:
        return '🥉';
      default:
        return '#$rank';
    }
  }
}
