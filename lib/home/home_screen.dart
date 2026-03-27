import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../core/responsive/responsive_layout.dart';
import '../shared/app_theme.dart';
import '../shared/score_service.dart';
import 'widgets/game_card_mobile.dart';
import 'widgets/game_card_web.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() async {
      await ref.read(scoreServiceProvider).loadInto(ref);
    });
  }

  @override
  Widget build(BuildContext context) {
    final snakeHigh = ref.watch(snakeHighScoreProvider);
    final bubbleHigh = ref.watch(bubbleHighScoreProvider);
    final cardHigh = ref.watch(cardHighScoreProvider);
    final ludoWins = ref.watch(ludoWinsProvider);
    final themeMode = ref.watch(themeModeProvider);

    final games = [
      _GameInfo(
        title: 'Snake',
        subtitle: 'Classic snake — eat & grow!',
        icon: Icons.pest_control,
        accent: AppTheme.neonGreen,
        score: 'High Score: $snakeHigh',
        route: '/snake',
      ),
      _GameInfo(
        title: 'Bubble Shooter',
        subtitle: 'Pop matching bubbles!',
        icon: Icons.bubble_chart,
        accent: AppTheme.neonPink,
        score: 'High Score: $bubbleHigh',
        route: '/bubble',
      ),
      _GameInfo(
        title: 'Card Match',
        subtitle: 'Find all matching pairs!',
        icon: Icons.style,
        accent: AppTheme.neonYellow,
        score: cardHigh > 0 ? 'Best: $cardHigh moves' : 'No record yet',
        route: '/cards',
      ),
      _GameInfo(
        title: 'Ludo',
        subtitle: '2–15 players, classic & extended!',
        icon: Icons.casino,
        accent: AppTheme.neonOrange,
        score: ludoWins > 0 ? 'Wins: $ludoWins' : 'No wins yet',
        route: '/ludo',
      ),
    ];

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          child: Column(
            children: [
              // Header
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Spacer(),
                  Text(
                    '🎮 GAMING HUB',
                    style:
                        Theme.of(context).textTheme.headlineLarge?.copyWith(
                              color: AppTheme.neonBlue,
                              letterSpacing: 3,
                            ),
                  )
                      .animate()
                      .fadeIn(duration: 600.ms)
                      .shimmer(duration: 1200.ms, color: AppTheme.neonPurple),
                  const Spacer(),
                  IconButton(
                    icon: Icon(
                      themeMode == ThemeMode.dark
                          ? Icons.light_mode
                          : Icons.dark_mode,
                      color: AppTheme.neonBlue,
                    ),
                    onPressed: () {
                      ref.read(themeModeProvider.notifier).state =
                          themeMode == ThemeMode.dark
                              ? ThemeMode.light
                              : ThemeMode.dark;
                    },
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                'Choose a game to play',
                style: Theme.of(context).textTheme.bodyMedium,
              ).animate().fadeIn(delay: 300.ms),
              const SizedBox(height: 32),
              // Content
              Expanded(
                child: ResponsiveLayout(
                  mobile: _buildMobileList(games),
                  tablet: _buildGrid(games, crossAxisCount: 2),
                  desktop: _buildGrid(games, crossAxisCount: 4),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMobileList(List<_GameInfo> games) {
    return ListView.separated(
      itemCount: games.length,
      separatorBuilder: (_, __) => const SizedBox(height: 16),
      itemBuilder: (context, i) {
        final g = games[i];
        return GameCardMobile(
          title: g.title,
          subtitle: g.subtitle,
          icon: g.icon,
          accentColor: g.accent,
          highScore: g.score,
          onTap: () => context.go(g.route),
          delay: i * 100,
        );
      },
    );
  }

  Widget _buildGrid(List<_GameInfo> games, {required int crossAxisCount}) {
    return GridView.builder(
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: crossAxisCount,
        mainAxisSpacing: 20,
        crossAxisSpacing: 20,
        childAspectRatio: 0.9,
      ),
      itemCount: games.length,
      itemBuilder: (context, i) {
        final g = games[i];
        return GameCardWeb(
          title: g.title,
          subtitle: g.subtitle,
          icon: g.icon,
          accentColor: g.accent,
          highScore: g.score,
          onTap: () => context.go(g.route),
          delay: i * 80,
        );
      },
    );
  }
}

class _GameInfo {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color accent;
  final String score;
  final String route;

  const _GameInfo({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.accent,
    required this.score,
    required this.route,
  });
}
