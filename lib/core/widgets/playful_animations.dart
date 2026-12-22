import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../app/theme/app_colors.dart';

/// Bouncy, playful page transition used across Little Artist screens.
Route<T> bouncyRoute<T>(Widget page) {
  return PageRouteBuilder<T>(
    transitionDuration: const Duration(milliseconds: 420),
    reverseTransitionDuration: const Duration(milliseconds: 300),
    pageBuilder: (_, _, _) => page,
    transitionsBuilder: (_, animation, secondaryAnimation, child) {
      final curved = CurvedAnimation(
        parent: animation,
        curve: Curves.easeOutBack,
        reverseCurve: Curves.easeInCubic,
      );
      final fade = CurvedAnimation(
        parent: animation,
        curve: const Interval(0.0, 0.55, curve: Curves.easeOut),
      );
      return FadeTransition(
        opacity: fade,
        child: ScaleTransition(
          scale: Tween<double>(begin: 0.90, end: 1.0).animate(curved),
          child: SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0, 0.06),
              end: Offset.zero,
            ).animate(curved),
            child: child,
          ),
        ),
      );
    },
  );
}

/// Staggered springy entrance animation for cards, headers, and list items.
class EntranceStagger extends StatefulWidget {
  const EntranceStagger({
    super.key,
    required this.child,
    this.delay = Duration.zero,
    this.duration = const Duration(milliseconds: 520),
    this.offsetY = 26,
    this.beginScale = 0.88,
  });

  final Widget child;
  final Duration delay;
  final Duration duration;
  final double offsetY;
  final double beginScale;

  @override
  State<EntranceStagger> createState() => _EntranceStaggerState();
}

class _EntranceStaggerState extends State<EntranceStagger>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: widget.duration,
  );
  late final Animation<double> _opacity = CurvedAnimation(
    parent: _controller,
    curve: const Interval(0.0, 0.65, curve: Curves.easeOut),
  );
  late final Animation<double> _spring = CurvedAnimation(
    parent: _controller,
    curve: Curves.easeOutBack,
  );

  @override
  void initState() {
    super.initState();
    if (widget.delay == Duration.zero) {
      _controller.forward();
    } else {
      Future<void>.delayed(widget.delay, () {
        if (mounted) _controller.forward();
      });
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (_, child) {
        final t = _spring.value;
        return Opacity(
          opacity: _opacity.value.clamp(0.0, 1.0),
          child: Transform.translate(
            offset: Offset(0, widget.offsetY * (1 - t)),
            child: Transform.scale(
              scale: widget.beginScale + (1 - widget.beginScale) * t,
              child: child,
            ),
          ),
        );
      },
      child: widget.child,
    );
  }
}

/// Gently pulsing wrapper that gives hero buttons a lively heartbeat feel.
class PulseFloat extends StatefulWidget {
  const PulseFloat({
    super.key,
    required this.child,
    this.duration = const Duration(milliseconds: 2200),
    this.floatOffset = 4.0,
    this.pulseScale = 0.025,
    this.phase = 0.0,
  });

  final Widget child;
  final Duration duration;
  final double floatOffset;
  final double pulseScale;
  final double phase;

  @override
  State<PulseFloat> createState() => _PulseFloatState();
}

class _PulseFloatState extends State<PulseFloat>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: widget.duration,
  )..repeat();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (_, child) {
        final angle = (_controller.value * 2 * math.pi) + widget.phase;
        final dy = math.sin(angle) * widget.floatOffset;
        final scale = 1.0 + math.sin(angle * 2) * widget.pulseScale;
        return Transform.translate(
          offset: Offset(0, dy),
          child: Transform.scale(
            scale: scale,
            child: child,
          ),
        );
      },
      child: widget.child,
    );
  }
}

/// Animated pastel background with drifting clouds, stars, and soft bubbles.
class FloatingBackgroundBlobs extends StatefulWidget {
  const FloatingBackgroundBlobs({
    super.key,
    this.colors = const [
      AppColors.accent,
      AppColors.secondary,
      AppColors.bubblegum,
      AppColors.lavender,
      AppColors.sky,
    ],
    this.intensity = 1.0,
  });

  final List<Color> colors;
  final double intensity;

  @override
  State<FloatingBackgroundBlobs> createState() =>
      _FloatingBackgroundBlobsState();
}

class _FloatingBackgroundBlobsState extends State<FloatingBackgroundBlobs>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 18),
  )..repeat();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: AnimatedBuilder(
        animation: _controller,
        builder: (_, _) => CustomPaint(
          painter: _FloatingBlobsPainter(
            progress: _controller.value,
            colors: widget.colors,
            intensity: widget.intensity,
          ),
          size: Size.infinite,
        ),
      ),
    );
  }
}

class _FloatingBlobsPainter extends CustomPainter {
  const _FloatingBlobsPainter({
    required this.progress,
    required this.colors,
    required this.intensity,
  });

  final double progress;
  final List<Color> colors;
  final double intensity;

  @override
  void paint(Canvas canvas, Size size) {
    final t = progress * 2 * math.pi;

    // Soft pastel drifting blobs
    final blobs = [
      (
        x: size.width * 0.12 + math.sin(t) * 18,
        y: size.height * 0.14 + math.cos(t * 1.1) * 14,
        r: 90.0,
        c: colors[0 % colors.length].withValues(alpha: 0.13 * intensity),
      ),
      (
        x: size.width * 0.88 + math.cos(t * 0.9) * 20,
        y: size.height * 0.22 + math.sin(t * 1.2) * 16,
        r: 105.0,
        c: colors[1 % colors.length].withValues(alpha: 0.12 * intensity),
      ),
      (
        x: size.width * 0.20 + math.cos(t * 1.3) * 22,
        y: size.height * 0.62 + math.sin(t * 0.8) * 18,
        r: 110.0,
        c: colors[2 % colors.length].withValues(alpha: 0.10 * intensity),
      ),
      (
        x: size.width * 0.82 + math.sin(t * 1.1) * 18,
        y: size.height * 0.78 + math.cos(t) * 20,
        r: 95.0,
        c: colors[3 % colors.length].withValues(alpha: 0.12 * intensity),
      ),
      (
        x: size.width * 0.50 + math.sin(t * 0.7) * 28,
        y: size.height * 0.42 + math.cos(t * 1.4) * 14,
        r: 72.0,
        c: colors[4 % colors.length].withValues(alpha: 0.09 * intensity),
      ),
    ];

    for (final b in blobs) {
      canvas.drawCircle(Offset(b.x, b.y), b.r, Paint()..color = b.c);
    }

    // Twinkling mini stars
    final stars = [
      (0.18, 0.08, 0.0),
      (0.76, 0.10, 1.3),
      (0.92, 0.44, 2.5),
      (0.08, 0.38, 3.7),
      (0.62, 0.68, 4.4),
      (0.30, 0.88, 5.1),
      (0.84, 0.90, 0.8),
    ];
    for (final s in stars) {
      final pulse = 0.5 + 0.5 * math.sin(t * 3 + s.$3);
      final cx = size.width * s.$1;
      final cy = size.height * s.$2 + math.sin(t + s.$3) * 6;
      final r = 4.0 + pulse * 4.5;
      final paint = Paint()
        ..color = AppColors.accent.withValues(alpha: (0.28 + 0.45 * pulse) * intensity)
        ..style = PaintingStyle.fill;
      _drawSparkle(canvas, Offset(cx, cy), r, paint);
    }
  }

  void _drawSparkle(Canvas canvas, Offset center, double r, Paint paint) {
    final path = Path()
      ..moveTo(center.dx, center.dy - r)
      ..quadraticBezierTo(center.dx, center.dy, center.dx + r, center.dy)
      ..quadraticBezierTo(center.dx, center.dy, center.dx, center.dy + r)
      ..quadraticBezierTo(center.dx, center.dy, center.dx - r, center.dy)
      ..quadraticBezierTo(center.dx, center.dy, center.dx, center.dy - r)
      ..close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _FloatingBlobsPainter oldDelegate) =>
      oldDelegate.progress != progress || oldDelegate.intensity != intensity;
}

/// Controller for triggering celebratory confetti bursts on wins and discoveries.
class ConfettiController extends ChangeNotifier {
  int _burstCount = 0;
  int get burstCount => _burstCount;

  void burst() {
    _burstCount++;
    notifyListeners();
  }
}

/// Full-screen celebratory confetti & star burst overlay.
class ConfettiBurstOverlay extends StatefulWidget {
  const ConfettiBurstOverlay({
    super.key,
    required this.controller,
    this.particleCount = 52,
  });

  final ConfettiController controller;
  final int particleCount;

  @override
  State<ConfettiBurstOverlay> createState() => _ConfettiBurstOverlayState();
}

class _ConfettiBurstOverlayState extends State<ConfettiBurstOverlay>
    with SingleTickerProviderStateMixin {
  late final AnimationController _anim = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1900),
  );
  List<_ConfettiPiece> _pieces = const [];
  final math.Random _rng = math.Random();
  int _lastBurst = 0;

  @override
  void initState() {
    super.initState();
    _lastBurst = widget.controller.burstCount;
    widget.controller.addListener(_onBurst);
  }

  @override
  void didUpdateWidget(covariant ConfettiBurstOverlay oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      oldWidget.controller.removeListener(_onBurst);
      _lastBurst = widget.controller.burstCount;
      widget.controller.addListener(_onBurst);
    }
  }

  void _onBurst() {
    if (widget.controller.burstCount == _lastBurst) return;
    _lastBurst = widget.controller.burstCount;
    final palette = [
      AppColors.primary,
      AppColors.secondary,
      AppColors.accent,
      AppColors.lavender,
      AppColors.bubblegum,
      AppColors.lime,
      AppColors.sky,
      AppColors.tangerine,
    ];
    _pieces = List.generate(widget.particleCount, (_) {
      final angle = -math.pi / 2 + (_rng.nextDouble() - 0.5) * math.pi * 0.9;
      final speed = 260 + _rng.nextDouble() * 440;
      return _ConfettiPiece(
        color: palette[_rng.nextInt(palette.length)],
        vx: math.cos(angle) * speed,
        vy: math.sin(angle) * speed - 80,
        size: 6 + _rng.nextDouble() * 8,
        rotation: _rng.nextDouble() * math.pi * 2,
        spin: (_rng.nextDouble() - 0.5) * 14,
        isStar: _rng.nextBool(),
        startXOffset: (_rng.nextDouble() - 0.5) * 0.65,
      );
    });
    _anim.forward(from: 0);
  }

  @override
  void dispose() {
    widget.controller.removeListener(_onBurst);
    _anim.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: AnimatedBuilder(
        animation: _anim,
        builder: (_, _) {
          if (!_anim.isAnimating && _anim.value == 0) {
            return const SizedBox.shrink();
          }
          if (_anim.value >= 1.0) {
            return const SizedBox.shrink();
          }
          return CustomPaint(
            painter: _ConfettiPainter(
              pieces: _pieces,
              t: _anim.value,
            ),
            size: Size.infinite,
          );
        },
      ),
    );
  }
}

class _ConfettiPiece {
  const _ConfettiPiece({
    required this.color,
    required this.vx,
    required this.vy,
    required this.size,
    required this.rotation,
    required this.spin,
    required this.isStar,
    required this.startXOffset,
  });

  final Color color;
  final double vx;
  final double vy;
  final double size;
  final double rotation;
  final double spin;
  final bool isStar;
  final double startXOffset;
}

class _ConfettiPainter extends CustomPainter {
  const _ConfettiPainter({required this.pieces, required this.t});

  final List<_ConfettiPiece> pieces;
  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    final seconds = t * 1.9;
    final gravity = 580.0;
    final fade = (1.0 - ((t - 0.65) / 0.35).clamp(0.0, 1.0));

    for (final p in pieces) {
      final startX = size.width * (0.5 + p.startXOffset * 0.5);
      final startY = size.height * 0.36;
      final x = startX + p.vx * seconds;
      final y = startY + p.vy * seconds + 0.5 * gravity * seconds * seconds;

      canvas.save();
      canvas.translate(x, y);
      canvas.rotate(p.rotation + p.spin * seconds);
      final paint = Paint()..color = p.color.withValues(alpha: fade);
      if (p.isStar) {
        final path = Path();
        for (int i = 0; i < 5; i++) {
          final aOuter = i * 2 * math.pi / 5 - math.pi / 2;
          final aInner = aOuter + math.pi / 5;
          final ox = math.cos(aOuter) * p.size;
          final oy = math.sin(aOuter) * p.size;
          final ix = math.cos(aInner) * (p.size * 0.45);
          final iy = math.sin(aInner) * (p.size * 0.45);
          if (i == 0) {
            path.moveTo(ox, oy);
          } else {
            path.lineTo(ox, oy);
          }
          path.lineTo(ix, iy);
        }
        path.close();
        canvas.drawPath(path, paint);
      } else {
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(
              center: Offset.zero,
              width: p.size * 1.35,
              height: p.size * 0.72,
            ),
            const Radius.circular(3),
          ),
          paint,
        );
      }
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant _ConfettiPainter oldDelegate) =>
      oldDelegate.t != t;
}

/// Subtle animated horizontal shimmer for featured kid-friendly banners.
class ShimmerRibbon extends StatefulWidget {
  const ShimmerRibbon({super.key, required this.child});

  final Widget child;

  @override
  State<ShimmerRibbon> createState() => _ShimmerRibbonState();
}

class _ShimmerRibbonState extends State<ShimmerRibbon>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2800),
  )..repeat();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        widget.child,
        Positioned.fill(
          child: IgnorePointer(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(24),
              child: AnimatedBuilder(
                animation: _controller,
                builder: (_, _) {
                  final pos = -1.2 + _controller.value * 3.4;
                  return FractionallySizedBox(
                    alignment: Alignment(pos, 0),
                    widthFactor: 0.35,
                    child: Transform.rotate(
                      angle: 0.35,
                      child: Container(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              Colors.white.withValues(alpha: 0.0),
                              Colors.white.withValues(alpha: 0.24),
                              Colors.white.withValues(alpha: 0.0),
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        ),
      ],
    );
  }
}
