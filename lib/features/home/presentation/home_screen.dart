import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_colors.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/widgets/bouncy_button.dart';
import '../../../core/widgets/mascot_widget.dart';
import '../../../core/widgets/parent_gate_dialog.dart';
import '../../../core/widgets/playful_animations.dart';
import '../../../shared/models/artwork_model.dart';
import '../../../shared/models/canvas_models.dart';
import '../../../shared/providers/app_providers.dart';
import '../../activities/data/activity_catalog.dart';
import '../../activities/presentation/activities_screen.dart';
import '../../canvas/application/canvas_controller.dart';
import '../../coloring_book/data/coloring_catalog.dart';
import '../../coloring_book/presentation/coloring_book_screen.dart';
import '../../coloring_book/presentation/coloring_category_screen.dart';
import '../../drawing_studio/application/studio_ui_controller.dart';
import '../../drawing_studio/presentation/drawing_studio_screen.dart';
import '../../gallery/application/gallery_controller.dart';
import '../../gallery/presentation/gallery_screen.dart';
import '../../games/application/games_progress_controller.dart';
import '../../games/presentation/games_arcade_screen.dart';
import '../../settings/presentation/settings_screen.dart';
import '../../tutorials/presentation/tutorials_screen.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final artworks = ref.watch(galleryControllerProvider);
    final totalStars =
        ref.watch(gamesProgressProvider.select((s) => s.totalStars));
    final recent = artworks.take(6).toList();
    final dayIdx = DateTime.now().day % ActivityCatalog.all.length;
    final dailyChallenge = ActivityCatalog.all[dayIdx];

    Future<void> openFreeDraw() async {
      ref.read(studioUiProvider.notifier).setTool(StudioTool.brush);
      ref.read(canvasControllerProvider.notifier).newBlankCanvas(
            title: 'Free Drawing',
          );
      await Navigator.of(context).push(
        bouncyRoute(const DrawingStudioScreen()),
      );
      ref.read(galleryControllerProvider.notifier).refresh();
    }

    Future<void> continueArtwork(ArtworkMetadata meta) async {
      final doc =
          await ref.read(artworkRepositoryProvider).loadDocument(meta.id);
      if (doc == null) return;
      await ref.read(canvasControllerProvider.notifier).loadSavedDocument(doc);
      if (context.mounted) {
        await Navigator.of(context).push(
          bouncyRoute(const DrawingStudioScreen()),
        );
        ref.read(galleryControllerProvider.notifier).refresh();
      }
    }

    return Scaffold(
      body: Stack(
        children: [
          const FloatingBackgroundBlobs(intensity: 0.95),
          SafeArea(
            child: CustomScrollView(
              slivers: [
                // Header with live mascot, welcome text, and parent-gated settings button
                SliverToBoxAdapter(
                  child: EntranceStagger(
                    duration: const Duration(milliseconds: 480),
                    offsetY: 18,
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 14, 16, 10),
                      child: Row(
                        children: [
                          const MascotWidget(size: 66),
                          const SizedBox(width: 14),
                          const Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  AppConstants.appName,
                                  style: TextStyle(
                                    fontSize: 26,
                                    fontWeight: FontWeight.w900,
                                    color: AppColors.textPrimary,
                                    letterSpacing: -0.3,
                                  ),
                                ),
                                Text(
                                  'Ready to create magic today? ✨',
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          IconButton.filledTonal(
                            tooltip: 'Parent Settings',
                            icon: const Icon(Icons.settings_rounded),
                            onPressed: () async {
                              final unlocked =
                                  await showParentGateDialog(context);
                              if (unlocked && context.mounted) {
                                Navigator.of(context).push(
                                  bouncyRoute(const SettingsScreen()),
                                );
                              }
                            },
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

                // Hero Primary Actions: Coloring Books & Free Drawing
                SliverToBoxAdapter(
                  child: EntranceStagger(
                    delay: const Duration(milliseconds: 80),
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                      child: Row(
                        children: [
                          Expanded(
                            child: PulseFloat(
                              floatOffset: 3.0,
                              pulseScale: 0.012,
                              phase: 0.0,
                              child: _HeroActionCard(
                                title: 'Coloring\nBooks',
                                subtitle: '16 Fun Worlds',
                                icon: Icons.auto_stories_rounded,
                                gradient: const LinearGradient(
                                  colors: [
                                    Color(0xFFFF8A80),
                                    Color(0xFFFF5252),
                                  ],
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                ),
                                onTap: () async {
                                  await Navigator.of(context).push(
                                    bouncyRoute(const ColoringBookScreen()),
                                  );
                                  ref
                                      .read(galleryControllerProvider.notifier)
                                      .refresh();
                                },
                              ),
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: PulseFloat(
                              floatOffset: 3.0,
                              pulseScale: 0.012,
                              phase: 1.6,
                              child: _HeroActionCard(
                                title: 'Free\nDrawing',
                                subtitle: '12 Magic Brushes',
                                icon: Icons.brush_rounded,
                                gradient: const LinearGradient(
                                  colors: [
                                    Color(0xFF64DFDF),
                                    Color(0xFF26A69A),
                                  ],
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                ),
                                onTap: openFreeDraw,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

                // Animated Kids Mini-Games Arcade Banner
                SliverToBoxAdapter(
                  child: EntranceStagger(
                    delay: const Duration(milliseconds: 140),
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 2, 16, 14),
                      child: BouncyButton(
                        onTap: () => Navigator.of(context).push(
                          bouncyRoute(const GamesArcadeScreen()),
                        ),
                        child: ShimmerRibbon(
                          child: Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                colors: [
                                  Color(0xFF9B87F5),
                                  Color(0xFFFF7EB6),
                                ],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ),
                              borderRadius: BorderRadius.circular(24),
                              boxShadow: [
                                BoxShadow(
                                  color: const Color(0xFFFF7EB6)
                                      .withValues(alpha: 0.34),
                                  blurRadius: 16,
                                  offset: const Offset(0, 7),
                                ),
                              ],
                            ),
                            child: Row(
                              children: [
                                PulseFloat(
                                  floatOffset: 2.8,
                                  pulseScale: 0.05,
                                  child: Container(
                                    width: 56,
                                    height: 56,
                                    decoration: BoxDecoration(
                                      color:
                                          Colors.white.withValues(alpha: 0.28),
                                      borderRadius: BorderRadius.circular(18),
                                    ),
                                    child: const Center(
                                      child: Text(
                                        '🎮',
                                        style: TextStyle(fontSize: 30),
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      const Text(
                                        'MINI-GAMES ARCADE',
                                        style: TextStyle(
                                          fontSize: 10,
                                          fontWeight: FontWeight.w900,
                                          letterSpacing: 1.0,
                                          color: Colors.white,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      const Text(
                                        'Play 4 Fun Kids Games!',
                                        style: TextStyle(
                                          fontSize: 18,
                                          fontWeight: FontWeight.w900,
                                          color: Colors.white,
                                        ),
                                      ),
                                      Text(
                                        'Pop Bubbles • Memory • Color Lab • Catch Stars',
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w700,
                                          color: Colors.white
                                              .withValues(alpha: 0.92),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 6,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.white.withValues(alpha: 0.9),
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      const Text(
                                        '⭐',
                                        style: TextStyle(fontSize: 14),
                                      ),
                                      const SizedBox(width: 3),
                                      Text(
                                        '$totalStars',
                                        style: const TextStyle(
                                          fontSize: 13,
                                          fontWeight: FontWeight.w900,
                                          color: AppColors.textPrimary,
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
                  ),
                ),

                // Secondary Quick Cards: My Artwork, Activities, Tutorials
                SliverToBoxAdapter(
                  child: EntranceStagger(
                    delay: const Duration(milliseconds: 190),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Row(
                        children: [
                          Expanded(
                            child: _MiniHubTile(
                              title: 'My Artwork',
                              emoji: '🖼️',
                              color: AppColors.lavender,
                              onTap: () async {
                                ref
                                    .read(galleryControllerProvider.notifier)
                                    .refresh();
                                await Navigator.of(context).push(
                                  bouncyRoute(const GalleryScreen()),
                                );
                              },
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: _MiniHubTile(
                              title: 'Activities',
                              emoji: '🎯',
                              color: AppColors.tangerine,
                              onTap: () => Navigator.of(context).push(
                                bouncyRoute(const ActivitiesScreen()),
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: _MiniHubTile(
                              title: 'Tutorials',
                              emoji: '📖',
                              color: AppColors.sky,
                              onTap: () => Navigator.of(context).push(
                                bouncyRoute(const TutorialsScreen()),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

                // Daily Creative Challenge Card
                SliverToBoxAdapter(
                  child: EntranceStagger(
                    delay: const Duration(milliseconds: 240),
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 18, 16, 6),
                      child: BouncyButton(
                        onTap: () => Navigator.of(context).push(
                          bouncyRoute(const ActivitiesScreen()),
                        ),
                        child: ShimmerRibbon(
                          child: Container(
                            padding: const EdgeInsets.all(18),
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                colors: [Color(0xFFFFE066), Color(0xFFFFB703)],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ),
                              borderRadius: BorderRadius.circular(24),
                              boxShadow: [
                                BoxShadow(
                                  color: const Color(0xFFFFB703)
                                      .withValues(alpha: 0.3),
                                  blurRadius: 12,
                                  offset: const Offset(0, 5),
                                ),
                              ],
                            ),
                            child: Row(
                              children: [
                                Container(
                                  width: 58,
                                  height: 58,
                                  decoration: BoxDecoration(
                                    color: Colors.white.withValues(alpha: 0.85),
                                    borderRadius: BorderRadius.circular(18),
                                  ),
                                  child: Center(
                                    child: Text(
                                      dailyChallenge.emoji,
                                      style: const TextStyle(fontSize: 30),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      const Text(
                                        'DAILY CREATIVE CHALLENGE',
                                        style: TextStyle(
                                          fontSize: 10,
                                          fontWeight: FontWeight.w900,
                                          letterSpacing: 1.0,
                                          color: Color(0xFF6B4C00),
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        dailyChallenge.title,
                                        style: const TextStyle(
                                          fontSize: 18,
                                          fontWeight: FontWeight.w900,
                                          color: AppColors.textPrimary,
                                        ),
                                      ),
                                      Text(
                                        dailyChallenge.subtitle,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w600,
                                          color: Color(0xFF5D4600),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const Icon(
                                  Icons.arrow_forward_rounded,
                                  color: AppColors.textPrimary,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),

            // Continue Drawing / Recently Opened
            if (recent.isNotEmpty) ...[
              const SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.fromLTRB(20, 18, 20, 8),
                  child: Text(
                    'Continue Drawing',
                    style: TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.w800,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: SizedBox(
                  height: 148,
                  child: ListView.separated(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    scrollDirection: Axis.horizontal,
                    itemCount: recent.length,
                    separatorBuilder: (_, _) => const SizedBox(width: 12),
                    itemBuilder: (_, i) {
                      final meta = recent[i];
                      final thumbPath = meta.thumbnailPath ?? meta.previewPath;
                      final hasThumb =
                          thumbPath != null && File(thumbPath).existsSync();
                      return BouncyButton(
                        onTap: () => continueArtwork(meta),
                        child: Container(
                          width: 124,
                          decoration: BoxDecoration(
                            color: AppColors.surface,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: AppColors.outline, width: 2),
                          ),
                          clipBehavior: Clip.antiAlias,
                          child: Column(
                            children: [
                              Expanded(
                                child: hasThumb
                                    ? Image.file(
                                        File(thumbPath),
                                        width: double.infinity,
                                        fit: BoxFit.cover,
                                      )
                                    : Container(
                                        color: AppColors.surfaceSoft,
                                        width: double.infinity,
                                        child: const Icon(
                                          Icons.brush_rounded,
                                          color: AppColors.lavender,
                                        ),
                                      ),
                              ),
                              Padding(
                                padding: const EdgeInsets.all(8),
                                child: Text(
                                  meta.title,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
            ],

            // Featured Coloring Categories
            const SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.fromLTRB(20, 18, 20, 10),
                child: Text(
                  'Featured Coloring Worlds',
                  style: TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 28),
              sliver: SliverGrid(
                delegate: SliverChildBuilderDelegate(
                  (ctx, i) {
                    final cat = ColoringCatalog.categories[i];
                    return BouncyButton(
                      onTap: () async {
                        await Navigator.of(ctx).push(
                          MaterialPageRoute(
                            builder: (_) =>
                                ColoringCategoryScreen(category: cat),
                          ),
                        );
                        ref.read(galleryControllerProvider.notifier).refresh();
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          color: cat.color.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(22),
                          border: Border.all(
                            color: cat.color.withValues(alpha: 0.4),
                            width: 1.8,
                          ),
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 44,
                              height: 44,
                              decoration: BoxDecoration(
                                color: cat.color,
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: Icon(
                                cat.icon,
                                color: Colors.white,
                                size: 24,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Flexible(
                                    child: Text(
                                      cat.title,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        fontSize: 13,
                                        height: 1.2,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    '${cat.pages.length} pages',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontSize: 11,
                                      height: 1.1,
                                      color: AppColors.textSecondary,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                  childCount: 8,
                ),
                gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                  maxCrossAxisExtent: 240,
                  mainAxisExtent: 92,
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                ),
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

class _HeroActionCard extends StatelessWidget {
  const _HeroActionCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.gradient,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final LinearGradient gradient;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return BouncyButton(
      onTap: onTap,
      child: Container(
        constraints: const BoxConstraints(minHeight: 160),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          gradient: gradient,
          borderRadius: BorderRadius.circular(26),
          boxShadow: [
            BoxShadow(
              color: gradient.colors.last.withValues(alpha: 0.35),
              blurRadius: 14,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.25),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Icon(icon, color: Colors.white, size: 28),
            ),
            const SizedBox(height: 18),
            Text(
              title,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.w900,
                height: 1.12,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              subtitle,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.9),
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MiniHubTile extends StatelessWidget {
  const _MiniHubTile({
    required this.title,
    required this.emoji,
    required this.color,
    required this.onTap,
  });

  final String title;
  final String emoji;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return BouncyButton(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.14),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: color.withValues(alpha: 0.4),
            width: 1.8,
          ),
        ),
        child: Column(
          children: [
            Text(emoji, style: const TextStyle(fontSize: 28)),
            const SizedBox(height: 4),
            Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w800,
                color: AppColors.textPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
