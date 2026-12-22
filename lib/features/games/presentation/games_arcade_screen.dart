import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_colors.dart';
import '../../../core/widgets/bouncy_button.dart';
import '../../../core/widgets/mascot_widget.dart';
import '../../../core/widgets/playful_animations.dart';
import '../application/games_progress_controller.dart';
import 'color_mixer_game_screen.dart';
import 'color_pop_game_screen.dart';
import 'memory_match_game_screen.dart';
import 'star_catcher_game_screen.dart';

class GamesArcadeScreen extends ConsumerWidget {
  const GamesArcadeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final progress = ref.watch(gamesProgressProvider);

    final games = [
      _GameCardData(
        title: 'Color Pop!',
        subtitle: 'Pop matching bubbles for combos!',
        emoji: '🫧',
        badge: progress.colorPopBest > 0
            ? 'Best: ${progress.colorPopBest}'
            : 'NEW',
        gradient: const LinearGradient(
          colors: [Color(0xFFFF7EB6), Color(0xFFFF477E)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        page: const ColorPopGameScreen(),
      ),
      _GameCardData(
        title: 'Memory Match',
        subtitle: 'Flip cards & find cute pairs!',
        emoji: '🃏',
        badge: progress.memoryBestMoves > 0
            ? 'Best: ${progress.memoryBestMoves} moves'
            : '3D FLIP',
        gradient: const LinearGradient(
          colors: [Color(0xFF9B87F5), Color(0xFF6C5CE7)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        page: const MemoryMatchGameScreen(),
      ),
      _GameCardData(
        title: 'Color Mixer Lab',
        subtitle: 'Mix magic paints & discover colors!',
        emoji: '🧪',
        badge: '${progress.discoveredRecipes.length}/9 Found',
        gradient: const LinearGradient(
          colors: [Color(0xFF4ECDC4), Color(0xFF00B894)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        page: const ColorMixerGameScreen(),
      ),
      _GameCardData(
        title: 'Star Catcher',
        subtitle: 'Slide Pip to catch falling stars!',
        emoji: '⭐',
        badge: progress.starCatcherBest > 0
            ? 'Best: ${progress.starCatcherBest}'
            : 'ACTION',
        gradient: const LinearGradient(
          colors: [Color(0xFFFFD93D), Color(0xFFFF922B)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        page: const StarCatcherGameScreen(),
      ),
    ];

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          const FloatingBackgroundBlobs(intensity: 1.15),
          SafeArea(
            child: CustomScrollView(
              slivers: [
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(12, 10, 16, 4),
                    child: Row(
                      children: [
                        IconButton.filledTonal(
                          icon: const Icon(Icons.arrow_back_rounded),
                          onPressed: () => Navigator.of(context).pop(),
                        ),
                        const SizedBox(width: 8),
                        const Expanded(
                          child: Text(
                            'Play Arcade',
                            style: TextStyle(
                              fontSize: 26,
                              fontWeight: FontWeight.w900,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ),
                        PulseFloat(
                          floatOffset: 2.0,
                          pulseScale: 0.03,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                colors: [Color(0xFFFFE066), Color(0xFFFFB703)],
                              ),
                              borderRadius: BorderRadius.circular(20),
                              boxShadow: [
                                BoxShadow(
                                  color: const Color(0xFFFFB703)
                                      .withValues(alpha: 0.35),
                                  blurRadius: 10,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Text('⭐', style: TextStyle(fontSize: 18)),
                                const SizedBox(width: 6),
                                Text(
                                  '${progress.totalStars}',
                                  style: const TextStyle(
                                    fontSize: 17,
                                    fontWeight: FontWeight.w900,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                // Mascot welcome banner
                SliverToBoxAdapter(
                  child: EntranceStagger(
                    delay: const Duration(milliseconds: 60),
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 10, 16, 14),
                      child: Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.9),
                          borderRadius: BorderRadius.circular(24),
                          border: Border.all(
                            color: AppColors.outline,
                            width: 2,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.lavender.withValues(alpha: 0.14),
                              blurRadius: 16,
                              offset: const Offset(0, 6),
                            ),
                          ],
                        ),
                        child: const Row(
                          children: [
                            MascotWidget(size: 64),
                            SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Pick a mini-game!',
                                    style: TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.w900,
                                      color: AppColors.textPrimary,
                                    ),
                                  ),
                                  SizedBox(height: 2),
                                  Text(
                                    'Earn shiny stars & unlock every color recipe! ✨',
                                    style: TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),

                // Animated Game Cards
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 28),
                  sliver: SliverList.separated(
                    itemCount: games.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 14),
                    itemBuilder: (ctx, i) {
                      final g = games[i];
                      return EntranceStagger(
                        delay: Duration(milliseconds: 120 + i * 75),
                        offsetY: 30,
                        child: BouncyButton(
                          onTap: () => Navigator.of(ctx).push(
                            bouncyRoute(g.page),
                          ),
                          child: ShimmerRibbon(
                            child: Container(
                              padding: const EdgeInsets.all(18),
                              decoration: BoxDecoration(
                                gradient: g.gradient,
                                borderRadius: BorderRadius.circular(26),
                                boxShadow: [
                                  BoxShadow(
                                    color: g.gradient.colors.last
                                        .withValues(alpha: 0.34),
                                    blurRadius: 16,
                                    offset: const Offset(0, 8),
                                  ),
                                ],
                              ),
                              child: Row(
                                children: [
                                  PulseFloat(
                                    phase: i * 1.1,
                                    floatOffset: 3.5,
                                    pulseScale: 0.04,
                                    child: Container(
                                      width: 68,
                                      height: 68,
                                      decoration: BoxDecoration(
                                        color:
                                            Colors.white.withValues(alpha: 0.28),
                                        borderRadius: BorderRadius.circular(22),
                                      ),
                                      child: Center(
                                        child: Text(
                                          g.emoji,
                                          style: const TextStyle(fontSize: 36),
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 16),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 10,
                                            vertical: 3,
                                          ),
                                          decoration: BoxDecoration(
                                            color: Colors.white
                                                .withValues(alpha: 0.26),
                                            borderRadius:
                                                BorderRadius.circular(12),
                                          ),
                                          child: Text(
                                            g.badge,
                                            style: const TextStyle(
                                              fontSize: 10,
                                              fontWeight: FontWeight.w900,
                                              letterSpacing: 0.7,
                                              color: Colors.white,
                                            ),
                                          ),
                                        ),
                                        const SizedBox(height: 6),
                                        Text(
                                          g.title,
                                          style: const TextStyle(
                                            fontSize: 21,
                                            fontWeight: FontWeight.w900,
                                            color: Colors.white,
                                          ),
                                        ),
                                        Text(
                                          g.subtitle,
                                          style: TextStyle(
                                            fontSize: 13,
                                            fontWeight: FontWeight.w600,
                                            color: Colors.white
                                                .withValues(alpha: 0.92),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Container(
                                    width: 44,
                                    height: 44,
                                    decoration: BoxDecoration(
                                      color: Colors.white.withValues(alpha: 0.9),
                                      shape: BoxShape.circle,
                                    ),
                                    child: Icon(
                                      Icons.play_arrow_rounded,
                                      color: g.gradient.colors.last,
                                      size: 28,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _GameCardData {
  const _GameCardData({
    required this.title,
    required this.subtitle,
    required this.emoji,
    required this.badge,
    required this.gradient,
    required this.page,
  });

  final String title;
  final String subtitle;
  final String emoji;
  final String badge;
  final LinearGradient gradient;
  final Widget page;
}
