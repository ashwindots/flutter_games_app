import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../shared/app_theme.dart';
import 'ludo_player.dart';

class LudoSetupScreen extends StatefulWidget {
  const LudoSetupScreen({super.key});

  @override
  State<LudoSetupScreen> createState() => _LudoSetupScreenState();
}

class _LudoSetupScreenState extends State<LudoSetupScreen> {
  int playerCount = 4;
  late List<PlayerType> playerTypes;
  late List<String> playerNames;
  late List<int> colorIndices;
  BotDifficulty botDifficulty = BotDifficulty.easy;

  @override
  void initState() {
    super.initState();
    _initPlayers();
  }

  void _initPlayers() {
    playerTypes = List.generate(playerCount, (i) => PlayerType.human);
    playerNames = List.generate(playerCount, (i) => 'Player ${i + 1}');
    colorIndices = List.generate(playerCount, (i) => i);
  }

  void _updatePlayerCount(int count) {
    setState(() {
      playerCount = count;
      _initPlayers();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back, color: AppTheme.neonBlue),
                    onPressed: () => context.go('/'),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    '🎲 LUDO SETUP',
                    style: TextStyle(
                      color: AppTheme.neonOrange,
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 2,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // Player count
              Text('Number of Players',
                  style: TextStyle(color: AppTheme.textPrimary, fontSize: 16, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                decoration: BoxDecoration(
                  color: AppTheme.cardColor,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppTheme.neonOrange.withValues(alpha: 0.3)),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Slider(
                        value: playerCount.toDouble(),
                        min: 2,
                        max: 15,
                        divisions: 13,
                        activeColor: AppTheme.neonOrange,
                        label: '$playerCount',
                        onChanged: (v) => _updatePlayerCount(v.round()),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: AppTheme.neonOrange.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        '$playerCount',
                        style: TextStyle(
                          color: AppTheme.neonOrange,
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              Text(
                playerCount <= 4 ? 'Classic Board (15×15 grid)' : 'Extended Board (circular layout)',
                style: TextStyle(color: AppTheme.textSecondary, fontSize: 12),
              ),
              const SizedBox(height: 20),

              // Bot difficulty
              Text('AI Difficulty',
                  style: TextStyle(color: AppTheme.textPrimary, fontSize: 16, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              Row(
                children: [
                  _DifficultyChip(
                    label: 'Easy',
                    selected: botDifficulty == BotDifficulty.easy,
                    onTap: () => setState(() => botDifficulty = BotDifficulty.easy),
                  ),
                  const SizedBox(width: 12),
                  _DifficultyChip(
                    label: 'Medium',
                    selected: botDifficulty == BotDifficulty.medium,
                    onTap: () => setState(() => botDifficulty = BotDifficulty.medium),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // Player list
              Text('Players',
                  style: TextStyle(color: AppTheme.textPrimary, fontSize: 16, fontWeight: FontWeight.bold)),
              const SizedBox(height: 12),
              ...List.generate(playerCount, (i) => _buildPlayerRow(i)),

              const SizedBox(height: 32),

              // Start button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.neonOrange,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                  onPressed: _startGame,
                  child: const Text('START GAME', style: TextStyle(fontSize: 18)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPlayerRow(int index) {
    final color = ludoPlayerColors[colorIndices[index]];
    final colorName = ludoColorNames[colorIndices[index]];
    final isCpu = playerTypes[index] == PlayerType.cpu;

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: AppTheme.cardColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.4)),
      ),
      child: Row(
        children: [
          // Color indicator
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white24),
            ),
            child: Center(
              child: Text(
                '${index + 1}',
                style: TextStyle(
                  color: color.computeLuminance() > 0.5 ? Colors.black87 : Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          // Name
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  playerNames[index],
                  style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 14),
                ),
                Text(colorName, style: TextStyle(color: AppTheme.textSecondary, fontSize: 11)),
              ],
            ),
          ),
          // Human/CPU toggle
          GestureDetector(
            onTap: () {
              setState(() {
                playerTypes[index] =
                    isCpu ? PlayerType.human : PlayerType.cpu;
                playerNames[index] = isCpu ? 'Player ${index + 1}' : 'CPU ${index + 1}';
              });
            },
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: isCpu
                    ? AppTheme.neonPurple.withValues(alpha: 0.2)
                    : AppTheme.neonBlue.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: isCpu
                      ? AppTheme.neonPurple.withValues(alpha: 0.4)
                      : AppTheme.neonBlue.withValues(alpha: 0.3),
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    isCpu ? Icons.smart_toy : Icons.person,
                    size: 16,
                    color: isCpu ? AppTheme.neonPurple : AppTheme.neonBlue,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    isCpu ? 'CPU' : 'Human',
                    style: TextStyle(
                      color: isCpu ? AppTheme.neonPurple : AppTheme.neonBlue,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _startGame() {
    final players = List.generate(playerCount, (i) {
      return LudoPlayer(
        index: i,
        name: playerNames[i],
        color: ludoPlayerColors[colorIndices[i]],
        type: playerTypes[i],
        botDifficulty: botDifficulty,
      );
    });

    context.go('/ludo/play', extra: players);
  }
}

class _DifficultyChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _DifficultyChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: selected
              ? AppTheme.neonOrange.withValues(alpha: 0.2)
              : AppTheme.cardColor,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: selected
                ? AppTheme.neonOrange
                : AppTheme.neonOrange.withValues(alpha: 0.2),
            width: selected ? 1.5 : 1,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: selected ? AppTheme.neonOrange : AppTheme.textSecondary,
            fontWeight: selected ? FontWeight.bold : FontWeight.normal,
          ),
        ),
      ),
    );
  }
}
