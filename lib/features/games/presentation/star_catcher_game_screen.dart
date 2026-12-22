import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_colors.dart';
import '../../../core/widgets/bouncy_button.dart';
import '../../../core/widgets/mascot_widget.dart';
import '../../../core/widgets/playful_animations.dart';
import '../application/games_progress_controller.dart';

class _FallingItem {
  _FallingItem({
    required this.xFrac,
    required this.yFrac,
    required this.speed,
    required this.emoji,
    required this.points,
    required this.isCloud,
    required this.spinSpeed,
  });

  final double xFrac;
  double yFrac;
  final double speed;
  final String emoji;
  final int points;
  final bool isCloud;
  final double spinSpeed;
  double angle = 0;
  bool caught = false;
}

class _CatchPopup {
  _CatchPopup({
    required this.xFrac,
    required this.yFrac,
    required this.text,
    required this.color,
  });

  final double xFrac;
  final double yFrac;
  final String text;
  final Color color;
  double age = 0;
}

/// Action mini-game: slide Pip the Paint Fox to catch falling stars & hearts!
class StarCatcherGameScreen extends ConsumerStatefulWidget {
  const StarCatcherGameScreen({super.key});

  @override
  ConsumerState<StarCatcherGameScreen> createState() =>
      _StarCatcherGameScreenState();
}

class _StarCatcherGameScreenState extends ConsumerState<StarCatcherGameScreen>
    with SingleTickerProviderStateMixin {
  static const double _roundSeconds = 30.0;

  late final AnimationController _ticker = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 1),
  )..addListener(_onTick);

  final math.Random _rng = math.Random();
  final ConfettiController _confetti = ConfettiController();
  final List<_FallingItem> _items = [];
  final List<_CatchPopup> _popups = [];

  double _playerX = 0.5;
  double _timeLeft = _roundSeconds;
  double _spawnAccum = 0;
  double _squash = 0;
  int _score = 0;
  int _starsEarned = 0;
  bool _playing = false;
  bool _finished = false;
  Duration? _lastElapsed;

  @override
  void initState() {
    super.initState();
    _startRound();
  }

  @override
  void dispose() {
    _ticker.dispose();
    _confetti.dispose();
    super.dispose();
  }

  void _startRound() {
    _items.clear();
    _popups.clear();
    _playerX = 0.5;
    _timeLeft = _roundSeconds;
    _spawnAccum = 0;
    _squash = 0;
    _score = 0;
    _starsEarned = 0;
    _playing = true;
    _finished = false;
    _lastElapsed = null;
    _ticker.repeat();
    if (mounted) setState(() {});
  }

  void _spawnItem() {
    final roll = _rng.nextDouble();
    final isCloud = roll > 0.84;
    final isRainbow = !isCloud && roll > 0.66;
    final isHeart = !isCloud && !isRainbow && roll > 0.44;
    _items.add(
      _FallingItem(
        xFrac: 0.1 + _rng.nextDouble() * 0.8,
        yFrac: -0.08,
        speed: 0.34 + _rng.nextDouble() * 0.22,
        emoji: isCloud
            ? '☁️'
            : (isRainbow ? '🌈' : (isHeart ? '💖' : '⭐')),
        points: isCloud ? -1 : (isRainbow ? 3 : (isHeart ? 2 : 1)),
        isCloud: isCloud,
        spinSpeed: (_rng.nextDouble() - 0.5) * 2.2,
      ),
    );
  }

  void _onTick() {
    if (!_playing) return;
    final now = _ticker.lastElapsedDuration ?? Duration.zero;
    final dt = _lastElapsed == null
        ? 0.016
        : ((now - _lastElapsed!).inMicroseconds / 1e6).clamp(0.0, 0.05);
    _lastElapsed = now;

    _timeLeft -= dt;
    _spawnAccum += dt;
    _squash = (_squash - dt * 4.5).clamp(0.0, 1.0);

    if (_spawnAccum >= 0.52) {
      _spawnAccum = 0;
      _spawnItem();
    }

    for (final item in _items) {
      item.yFrac += item.speed * dt;
      item.angle += item.spinSpeed * dt;

      // Catch detection near Pip's position
      if (!item.caught &&
          item.yFrac >= 0.77 &&
          item.yFrac <= 0.91 &&
          (item.xFrac - _playerX).abs() <= 0.13) {
        item.caught = true;
        if (item.isCloud) {
          _score = math.max(0, _score - 1);
          _popups.add(
            _CatchPopup(
              xFrac: item.xFrac,
              yFrac: 0.78,
              text: 'Poof!',
              color: Colors.blueGrey,
            ),
          );
        } else {
          _score += item.points;
          _squash = 1.0;
          _popups.add(
            _CatchPopup(
              xFrac: item.xFrac,
              yFrac: 0.76,
              text: '+${item.points}',
              color: item.points >= 3 ? AppColors.bubblegum : AppColors.lime,
            ),
          );
        }
      }
    }
    _items.removeWhere((i) => i.caught || i.yFrac > 1.08);

    for (final p in _popups) {
      p.age += dt * 1.6;
    }
    _popups.removeWhere((p) => p.age >= 1.0);

    if (_timeLeft <= 0) {
      _timeLeft = 0;
      _playing = false;
      _finished = true;
      _ticker.stop();
      _starsEarned = _score >= 28
          ? 3
          : _score >= 14
              ? 2
              : _score > 0
                  ? 1
                  : 0;
      _confetti.burst();
      ref.read(gamesProgressProvider.notifier).recordStarCatcherScore(
            _score,
            starsEarned: _starsEarned,
          );
    }

    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final progress = (_timeLeft / _roundSeconds).clamp(0.0, 1.0);

    return Scaffold(
      backgroundColor: const Color(0xFFFFF8E1),
      body: Stack(
        children: [
          const FloatingBackgroundBlobs(
            colors: [
              AppColors.accent,
              AppColors.sky,
              AppColors.bubblegum,
              AppColors.peach,
              AppColors.lavender,
            ],
            intensity: 1.0,
          ),
          SafeArea(
            child: Column(
              children: [
                // Top Bar
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 8, 16, 6),
                  child: Row(
                    children: [
                      IconButton.filledTonal(
                        icon: const Icon(Icons.arrow_back_rounded),
                        onPressed: () => Navigator.of(context).pop(),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Star Catcher',
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.w900,
                                color: AppColors.textPrimary,
                              ),
                            ),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: LinearProgressIndicator(
                                value: progress,
                                minHeight: 9,
                                backgroundColor: Colors.white,
                                valueColor: AlwaysStoppedAnimation<Color>(
                                  progress < 0.25
                                      ? AppColors.error
                                      : AppColors.tangerine,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(
                            color: AppColors.accent,
                            width: 2.5,
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Text('⭐', style: TextStyle(fontSize: 16)),
                            const SizedBox(width: 4),
                            Text(
                              '$_score',
                              style: const TextStyle(
                                fontSize: 18,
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

                const Text(
                  'Drag Pip left & right to catch stars!',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textSecondary,
                  ),
                ),

                // Playfield
                Expanded(
                  child: LayoutBuilder(
                    builder: (_, constraints) {
                      final w = constraints.maxWidth;
                      final h = constraints.maxHeight;
                      return GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onHorizontalDragUpdate: (d) {
                          if (!_playing) return;
                          setState(() {
                            _playerX =
                                (_playerX + d.delta.dx / w).clamp(0.1, 0.9);
                          });
                        },
                        onTapDown: (d) {
                          if (!_playing) return;
                          setState(() {
                            _playerX =
                                (d.localPosition.dx / w).clamp(0.1, 0.9);
                          });
                        },
                        child: Stack(
                          children: [
                            // Falling items
                            for (final item in _items)
                              Positioned(
                                left: item.xFrac * w - 22,
                                top: item.yFrac * h - 22,
                                child: Transform.rotate(
                                  angle: item.angle,
                                  child: Text(
                                    item.emoji,
                                    style: const TextStyle(fontSize: 38),
                                  ),
                                ),
                              ),

                            // Score popups
                            for (final p in _popups)
                              Positioned(
                                left: p.xFrac * w - 24,
                                top: (p.yFrac - p.age * 0.14) * h,
                                child: Opacity(
                                  opacity: (1.0 - p.age).clamp(0.0, 1.0),
                                  child: Text(
                                    p.text,
                                    style: TextStyle(
                                      fontSize: 22,
                                      fontWeight: FontWeight.w900,
                                      color: p.color,
                                    ),
                                  ),
                                ),
                              ),

                            // Player mascot (Pip the Paint Fox!)
                            Positioned(
                              left: _playerX * w - 42,
                              bottom: 24,
                              child: Transform.scale(
                                scaleX: 1.0 + _squash * 0.18,
                                scaleY: 1.0 - _squash * 0.12,
                                child: const MascotWidget(
                                  size: 84,
                                  interactive: false,
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),

          if (_finished)
            Container(
              color: Colors.black.withValues(alpha: 0.36),
              child: Center(
                child: EntranceStagger(
                  beginScale: 0.65,
                  child: Container(
                    margin: const EdgeInsets.all(28),
                    padding: const EdgeInsets.all(26),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(32),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Text('🌟', style: TextStyle(fontSize: 56)),
                        const SizedBox(height: 8),
                        const Text(
                          'Super Catcher!',
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.w900,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: List.generate(
                            3,
                            (i) => Padding(
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 4),
                              child: Text(
                                i < _starsEarned ? '⭐' : '☆',
                                style: const TextStyle(fontSize: 38),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          'Caught $_score points!',
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w900,
                            color: AppColors.tangerine,
                          ),
                        ),
                        const SizedBox(height: 20),
                        Row(
                          children: [
                            Expanded(
                              child: BouncyButton(
                                onTap: () => Navigator.of(context).pop(),
                                child: Container(
                                  padding:
                                      const EdgeInsets.symmetric(vertical: 14),
                                  decoration: BoxDecoration(
                                    color: AppColors.surfaceSoft,
                                    borderRadius: BorderRadius.circular(18),
                                  ),
                                  child: const Center(
                                    child: Text(
                                      'Arcade',
                                      style: TextStyle(
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: BouncyButton(
                                onTap: _startRound,
                                child: Container(
                                  padding:
                                      const EdgeInsets.symmetric(vertical: 14),
                                  decoration: BoxDecoration(
                                    gradient: const LinearGradient(
                                      colors: [
                                        AppColors.accent,
                                        AppColors.tangerine,
                                      ],
                                    ),
                                    borderRadius: BorderRadius.circular(18),
                                  ),
                                  child: const Center(
                                    child: Text(
                                      'Play Again',
                                      style: TextStyle(
                                        fontWeight: FontWeight.w900,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),

          ConfettiBurstOverlay(controller: _confetti),
        ],
      ),
    );
  }
}
