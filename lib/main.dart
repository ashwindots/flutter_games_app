import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'core/responsive/adaptive_scaffold.dart';
import 'games/bubble/bubble_game_screen.dart';
import 'games/cards/card_game_screen.dart';
import 'games/ludo/ludo_game_screen.dart';
import 'games/ludo/ludo_player.dart';
import 'games/ludo/ludo_setup_screen.dart';
import 'games/snake/snake_game_screen.dart';
import 'home/home_screen.dart';
import 'shared/app_theme.dart';
import 'shared/score_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final scoreService = await ScoreService.create();

  runApp(
    ProviderScope(
      overrides: [
        scoreServiceProvider.overrideWithValue(scoreService),
      ],
      child: const GamingHubApp(),
    ),
  );
}

int _navIndex(String location) {
  if (location.startsWith('/snake')) return 1;
  if (location.startsWith('/bubble')) return 2;
  if (location.startsWith('/cards')) return 3;
  if (location.startsWith('/ludo')) return 4;
  return 0;
}

final _router = GoRouter(
  initialLocation: '/',
  routes: [
    ShellRoute(
      builder: (context, state, child) {
        return AdaptiveScaffold(
          selectedIndex: _navIndex(state.uri.path),
          child: child,
        );
      },
      routes: [
        GoRoute(path: '/', builder: (_, __) => const HomeScreen()),
        GoRoute(
            path: '/snake', builder: (_, __) => const SnakeGameScreen()),
        GoRoute(
            path: '/bubble', builder: (_, __) => const BubbleGameScreen()),
        GoRoute(
            path: '/cards', builder: (_, __) => const CardGameScreen()),
        GoRoute(
            path: '/ludo', builder: (_, __) => const LudoSetupScreen()),
        GoRoute(
          path: '/ludo/play',
          builder: (_, state) {
            final players = state.extra as List<LudoPlayer>;
            return LudoGameScreen(players: players);
          },
        ),
      ],
    ),
  ],
);

class GamingHubApp extends ConsumerWidget {
  const GamingHubApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeModeProvider);

    return MaterialApp.router(
      title: 'Gaming Hub',
      debugShowCheckedModeBanner: false,
      themeMode: themeMode,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      routerConfig: _router,
    );
  }
}
