import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_colors.dart';
import '../../../core/widgets/bouncy_button.dart';
import '../../../core/widgets/playful_animations.dart';
import '../application/games_progress_controller.dart';

class _BubbleTarget {
  const _BubbleTarget(this.name, this.color, this.emoji);
  final String name;
  final Color color;
  final String emoji;
}

class _BubbleEntity {
  _BubbleEntity({
    required this.id,
    required this.targetIndex,
    required this.xFrac,
    required this.yFrac,
    required this.radius,
    required this.speed,
    required this.wobblePhase,
    required this.wobbleAmp,
  });

  final int id;
  final int targetIndex;
  final double xFrac;
  double yFrac;
  final double radius;
  final double speed;
  final double wobblePhase;
  final double wobbleAmp;
  bool popped = false;
}

class _PopBurst {
  _PopBurst({
    required this.x,
    required this.y,
    required this.color,
    required this.label,
    required this.age,
  });

  final double x;
  final double y;
  final Color color;
  final String label;
  double age; // 0..1
}

/// Fast, joyful bubble-popping game that teaches colors with juicy animations.
class ColorPopGameScreen extends ConsumerStatefulWidget {
  const ColorPopGameScreen({super.key});

  @override
  ConsumerState<ColorPopGameScreen> createState() => _ColorPopGameScreenState();
}

class _ColorPopGameScreenState extends ConsumerState<ColorPopGameScreen>
    with SingleTickerProviderStateMixin {
  static const _targets = [
    _BubbleTarget('Red', Color(0xFFFF4D6D), '🍎'),
    _BubbleTarget('Blue', Color(0xFF4DABF7), '🐳'),
    _BubbleTarget('Yellow', Color(0xFFFFD43B), '🌟'),
    _BubbleTarget('Green', Color(0xFF51CF66), '🐸'),
    _BubbleTarget('Purple', Color(0xFF9775FA), '🍇'),
    _BubbleTarget('Orange', Color(0xFFFF922B), '🍊'),
  ];

  static const double _roundSeconds = 30.0;

  late final AnimationController _ticker = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 1),
  )..addListener(_onTick);

  final math.Random _rng = math.Random();
  final ConfettiController _confetti = ConfettiController();
  final List<_BubbleEntity> _bubbles = [];
  final List<_PopBurst> _bursts = [];

  int _nextId = 0;
  int _targetIdx = 0;
  int _score = 0;
  int _combo = 0;
  int _starsEarned = 0;
  double _timeLeft = _roundSeconds;
  double _spawnAccum = 0;
  double _targetSwapAccum = 0;
  double _shakeAmount = 0;
  bool _playing = false;
  bool _finished = false;
  Duration? _lastElapsed;
  Size _playfieldSize = const Size(360, 560);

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
    _bubbles.clear();
    _bursts.clear();
    _score = 0;
    _combo = 0;
    _starsEarned = 0;
    _timeLeft = _roundSeconds;
    _spawnAccum = 0;
    _targetSwapAccum = 0;
    _shakeAmount = 0;
    _targetIdx = _rng.nextInt(_targets.length);
    _playing = true;
    _finished = false;
    _lastElapsed = null;

    // Seed a lively initial cluster of bubbles
    for (int i = 0; i < 7; i++) {
      _spawnBubble(startY: 0.25 + _rng.nextDouble() * 0.72);
    }
    _ticker.repeat();
    if (mounted) setState(() {});
  }

  void _spawnBubble({double? startY}) {
    // 42% chance to spawn the current target color so kids always have fun hits
    final pickTarget = _rng.nextDouble() < 0.42
        ? _targetIdx
        : _rng.nextInt(_targets.length);
    final radius = 31.0 + _rng.nextDouble() * 14.0;
    _bubbles.add(
      _BubbleEntity(
        id: _nextId++,
        targetIndex: pickTarget,
        xFrac: 0.12 + _rng.nextDouble() * 0.76,
        yFrac: startY ?? 1.12,
        radius: radius,
        speed: 0.14 + _rng.nextDouble() * 0.11,
        wobblePhase: _rng.nextDouble() * math.pi * 2,
        wobbleAmp: 0.025 + _rng.nextDouble() * 0.025,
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
    _targetSwapAccum += dt;
    _shakeAmount = (_shakeAmount - dt * 5).clamp(0.0, 1.0);

    if (_spawnAccum >= 0.62) {
      _spawnAccum = 0;
      if (_bubbles.length < 14) {
        _spawnBubble();
      }
    }

    if (_targetSwapAccum >= 7.5) {
      _targetSwapAccum = 0;
      int next = _rng.nextInt(_targets.length);
      if (next == _targetIdx) next = (next + 1) % _targets.length;
      _targetIdx = next;
    }

    for (final b in _bubbles) {
      b.yFrac -= b.speed * dt;
    }
    _bubbles.removeWhere((b) => b.popped || b.yFrac < -0.18);

    for (final p in _bursts) {
      p.age += dt * 1.9;
    }
    _bursts.removeWhere((p) => p.age >= 1.0);

    if (_timeLeft <= 0) {
      _timeLeft = 0;
      _playing = false;
      _finished = true;
      _ticker.stop();
      _starsEarned = _score >= 180
          ? 3
          : _score >= 90
              ? 2
              : _score > 0
                  ? 1
                  : 0;
      _confetti.burst();
      ref.read(gamesProgressProvider.notifier).recordColorPopScore(
            _score,
            starsEarned: _starsEarned,
          );
    }

    if (mounted) setState(() {});
  }

  void _handleTapDown(TapDownDetails details) {
    if (!_playing) return;
    final local = details.localPosition;
    final w = _playfieldSize.width;
    final h = _playfieldSize.height;
    final tSec = (_roundSeconds - _timeLeft);

    for (int i = _bubbles.length - 1; i >= 0; i--) {
      final b = _bubbles[i];
      final bx = (b.xFrac + math.sin(tSec * 2.2 + b.wobblePhase) * b.wobbleAmp) * w;
      final by = b.yFrac * h;
      final dx = local.dx - bx;
      final dy = local.dy - by;
      if (dx * dx + dy * dy <= (b.radius + 10) * (b.radius + 10)) {
        if (b.targetIndex == _targetIdx) {
          b.popped = true;
          _combo++;
          final bonus = _combo >= 4 ? 20 : (_combo >= 2 ? 15 : 10);
          _score += bonus;
          _bursts.add(
            _PopBurst(
              x: bx,
              y: by,
              color: _targets[b.targetIndex].color,
              label: _combo >= 3 ? '+$bonus 🔥' : '+$bonus',
              age: 0,
            ),
          );
          if (_combo % 5 == 0) {
            _confetti.burst();
          }
        } else {
          // Gentle silly wobble — never punishing for kids
          _combo = 0;
          _shakeAmount = 1.0;
          _bursts.add(
            _PopBurst(
              x: bx,
              y: by,
              color: Colors.grey.shade400,
              label: 'Oops!',
              age: 0,
            ),
          );
        }
        setState(() {});
        break;
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final target = _targets[_targetIdx];
    final progress = (_timeLeft / _roundSeconds).clamp(0.0, 1.0);
    final shakeDx = math.sin(_shakeAmount * math.pi * 6) * _shakeAmount * 8;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          const FloatingBackgroundBlobs(intensity: 0.9),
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
                              'Color Pop!',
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
                                backgroundColor: AppColors.outline,
                                valueColor: AlwaysStoppedAnimation<Color>(
                                  progress < 0.25
                                      ? AppColors.error
                                      : AppColors.secondary,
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
                          border: Border.all(color: AppColors.outline, width: 2),
                        ),
                        child: Text(
                          '$_score',
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w900,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                // Target color banner
                Transform.translate(
                  offset: Offset(shakeDx, 0),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    curve: Curves.easeOutBack,
                    margin: const EdgeInsets.fromLTRB(16, 4, 16, 6),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 18,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: target.color,
                      borderRadius: BorderRadius.circular(22),
                      boxShadow: [
                        BoxShadow(
                          color: target.color.withValues(alpha: 0.4),
                          blurRadius: 12,
                          offset: const Offset(0, 5),
                        ),
                      ],
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          target.emoji,
                          style: const TextStyle(fontSize: 26),
                        ),
                        const SizedBox(width: 10),
                        Text(
                          'Pop ${target.name} bubbles!',
                          style: const TextStyle(
                            fontSize: 19,
                            fontWeight: FontWeight.w900,
                            color: Colors.white,
                          ),
                        ),
                        if (_combo >= 2) ...[
                          const SizedBox(width: 10),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.3),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              'x$_combo',
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w900,
                                fontSize: 13,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),

                // Playfield
                Expanded(
                  child: LayoutBuilder(
                    builder: (_, constraints) {
                      _playfieldSize = Size(
                        constraints.maxWidth,
                        constraints.maxHeight,
                      );
                      return GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTapDown: _handleTapDown,
                        child: CustomPaint(
                          painter: _BubblePlayfieldPainter(
                            bubbles: _bubbles,
                            bursts: _bursts,
                            targets: _targets,
                            timeElapsed: _roundSeconds - _timeLeft,
                          ),
                          size: Size.infinite,
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),

          // Victory Overlay
          if (_finished)
            Container(
              color: Colors.black.withValues(alpha: 0.38),
              child: Center(
                child: EntranceStagger(
                  beginScale: 0.7,
                  child: Container(
                    margin: const EdgeInsets.all(28),
                    padding: const EdgeInsets.all(26),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(32),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.2),
                          blurRadius: 24,
                          offset: const Offset(0, 10),
                        ),
                      ],
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Text('🎉', style: TextStyle(fontSize: 54)),
                        const SizedBox(height: 6),
                        const Text(
                          'Awesome Popping!',
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.w900,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: List.generate(3, (i) {
                            final earned = i < _starsEarned;
                            return Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 4),
                              child: Text(
                                earned ? '⭐' : '☆',
                                style: TextStyle(
                                  fontSize: 38,
                                  color: earned ? null : AppColors.outline,
                                ),
                              ),
                            );
                          }),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          'Score: $_score',
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w900,
                            color: AppColors.primary,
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
                                        color: AppColors.textPrimary,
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
                                        AppColors.primary,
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

class _BubblePlayfieldPainter extends CustomPainter {
  const _BubblePlayfieldPainter({
    required this.bubbles,
    required this.bursts,
    required this.targets,
    required this.timeElapsed,
  });

  final List<_BubbleEntity> bubbles;
  final List<_PopBurst> bursts;
  final List<_BubbleTarget> targets;
  final double timeElapsed;

  @override
  void paint(Canvas canvas, Size size) {
    for (final b in bubbles) {
      final bx =
          (b.xFrac + math.sin(timeElapsed * 2.2 + b.wobblePhase) * b.wobbleAmp) *
              size.width;
      final by = b.yFrac * size.height;
      final center = Offset(bx, by);
      final color = targets[b.targetIndex].color;

      // Soft outer glow
      canvas.drawCircle(
        center,
        b.radius + 4,
        Paint()..color = color.withValues(alpha: 0.18),
      );

      // Glossy radial bubble fill
      final rect = Rect.fromCircle(center: center, radius: b.radius);
      final fill = Paint()
        ..shader = RadialGradient(
          center: const Alignment(-0.35, -0.35),
          radius: 0.95,
          colors: [
            Colors.white.withValues(alpha: 0.88),
            color.withValues(alpha: 0.92),
            color,
          ],
          stops: const [0.0, 0.42, 1.0],
        ).createShader(rect);
      canvas.drawCircle(center, b.radius, fill);

      // Crisp rim
      canvas.drawCircle(
        center,
        b.radius,
        Paint()
          ..color = Colors.white.withValues(alpha: 0.65)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.4,
      );

      // Highlight dot
      canvas.drawCircle(
        Offset(bx - b.radius * 0.32, by - b.radius * 0.32),
        b.radius * 0.16,
        Paint()..color = Colors.white.withValues(alpha: 0.78),
      );

      // Emoji inside bubble
      final tp = TextPainter(
        text: TextSpan(
          text: targets[b.targetIndex].emoji,
          style: TextStyle(fontSize: b.radius * 0.72),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, Offset(bx - tp.width / 2, by - tp.height / 2));
    }

    // Pop bursts & floating score pop-ups
    for (final p in bursts) {
      final alpha = (1.0 - p.age).clamp(0.0, 1.0);
      final ringR = 16 + p.age * 52;
      canvas.drawCircle(
        Offset(p.x, p.y),
        ringR,
        Paint()
          ..color = p.color.withValues(alpha: alpha * 0.85)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 5 * (1 - p.age),
      );

      // Mini burst droplets
      for (int i = 0; i < 6; i++) {
        final a = i * math.pi / 3 + p.age * 0.6;
        final d = 14 + p.age * 46;
        canvas.drawCircle(
          Offset(p.x + math.cos(a) * d, p.y + math.sin(a) * d),
          5 * (1 - p.age),
          Paint()..color = p.color.withValues(alpha: alpha),
        );
      }

      // Floating score text
      final tp = TextPainter(
        text: TextSpan(
          text: p.label,
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w900,
            color: p.color.withValues(alpha: alpha),
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(
        canvas,
        Offset(p.x - tp.width / 2, p.y - 18 - p.age * 48),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _BubblePlayfieldPainter oldDelegate) => true;
}
