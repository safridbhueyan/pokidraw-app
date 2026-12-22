import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../app/theme/app_colors.dart';

/// Friendly custom-painted mascot ("Pip the Paint Fox") for Little Artist.
/// Supports gentle idle bobbing, blinking eyes, and a playful wiggle on tap.
class MascotWidget extends StatefulWidget {
  const MascotWidget({
    super.key,
    this.size = 76,
    this.animated = true,
    this.interactive = true,
    this.onTap,
  });

  final double size;
  final bool animated;
  final bool interactive;
  final VoidCallback? onTap;

  @override
  State<MascotWidget> createState() => _MascotWidgetState();
}

class _MascotWidgetState extends State<MascotWidget>
    with TickerProviderStateMixin {
  late final AnimationController _idleCtrl = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 3200),
  );
  late final AnimationController _wiggleCtrl = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 520),
  );

  @override
  void initState() {
    super.initState();
    if (widget.animated) {
      _idleCtrl.repeat();
    }
  }

  @override
  void didUpdateWidget(covariant MascotWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.animated && !_idleCtrl.isAnimating) {
      _idleCtrl.repeat();
    } else if (!widget.animated && _idleCtrl.isAnimating) {
      _idleCtrl.stop();
    }
  }

  @override
  void dispose() {
    _idleCtrl.dispose();
    _wiggleCtrl.dispose();
    super.dispose();
  }

  void _triggerWiggle() {
    _wiggleCtrl.forward(from: 0);
    widget.onTap?.call();
  }

  @override
  Widget build(BuildContext context) {
    final child = AnimatedBuilder(
      animation: Listenable.merge([_idleCtrl, _wiggleCtrl]),
      builder: (_, _) {
        final t = _idleCtrl.value;
        final w = _wiggleCtrl.value;
        final bob = widget.animated ? math.sin(t * 2 * math.pi) * 3.5 : 0.0;
        final tilt = widget.animated
            ? math.sin(t * 2 * math.pi) * 0.045
            : 0.0;
        final wiggle =
            w > 0 ? math.sin(w * 5 * math.pi) * (1 - w) * 0.24 : 0.0;
        final jump = w > 0 ? -math.sin(w * math.pi) * 10.0 : 0.0;
        final scale = w > 0 ? 1.0 + math.sin(w * math.pi) * 0.14 : 1.0;

        // Blink briefly around t = 0.72..0.78
        final blinking = widget.animated && t > 0.72 && t < 0.78;
        final happy = w > 0.05 && w < 0.9;

        return Transform.translate(
          offset: Offset(0, bob + jump),
          child: Transform.rotate(
            angle: tilt + wiggle,
            child: Transform.scale(
              scale: scale,
              child: SizedBox(
                width: widget.size,
                height: widget.size,
                child: CustomPaint(
                  painter: _MascotPainter(
                    blinking: blinking,
                    happy: happy,
                    sparkleProgress: w,
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );

    if (!widget.interactive) return child;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: _triggerWiggle,
      child: child,
    );
  }
}

class _MascotPainter extends CustomPainter {
  const _MascotPainter({
    this.blinking = false,
    this.happy = false,
    this.sparkleProgress = 0.0,
  });

  final bool blinking;
  final bool happy;
  final double sparkleProgress;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width;
    final outline = Paint()
      ..color = AppColors.textPrimary
      ..style = PaintingStyle.stroke
      ..strokeWidth = s * 0.04
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    // Ears
    final leftEar = Path()
      ..moveTo(s * 0.18, s * 0.42)
      ..lineTo(s * 0.24, s * 0.14)
      ..lineTo(s * 0.44, s * 0.28)
      ..close();
    final rightEar = Path()
      ..moveTo(s * 0.82, s * 0.42)
      ..lineTo(s * 0.76, s * 0.14)
      ..lineTo(s * 0.56, s * 0.28)
      ..close();

    final furPaint = Paint()..color = AppColors.tangerine;
    final creamPaint = Paint()..color = const Color(0xFFFFF3E0);
    final innerEarPaint = Paint()..color = AppColors.bubblegum;

    canvas.drawPath(leftEar, furPaint);
    canvas.drawPath(rightEar, furPaint);
    canvas.drawPath(leftEar, outline);
    canvas.drawPath(rightEar, outline);

    final innerLeft = Path()
      ..moveTo(s * 0.24, s * 0.36)
      ..lineTo(s * 0.27, s * 0.21)
      ..lineTo(s * 0.38, s * 0.30)
      ..close();
    final innerRight = Path()
      ..moveTo(s * 0.76, s * 0.36)
      ..lineTo(s * 0.73, s * 0.21)
      ..lineTo(s * 0.62, s * 0.30)
      ..close();
    canvas.drawPath(innerLeft, innerEarPaint);
    canvas.drawPath(innerRight, innerEarPaint);

    // Face circle
    final faceRect = Rect.fromCenter(
      center: Offset(s * 0.5, s * 0.56),
      width: s * 0.72,
      height: s * 0.64,
    );
    canvas.drawOval(faceRect, furPaint);

    // Cheeks cream
    final cheekLeft = Path()
      ..moveTo(s * 0.16, s * 0.58)
      ..quadraticBezierTo(s * 0.34, s * 0.56, s * 0.5, s * 0.86)
      ..quadraticBezierTo(s * 0.22, s * 0.86, s * 0.16, s * 0.58)
      ..close();
    final cheekRight = Path()
      ..moveTo(s * 0.84, s * 0.58)
      ..quadraticBezierTo(s * 0.66, s * 0.56, s * 0.5, s * 0.86)
      ..quadraticBezierTo(s * 0.78, s * 0.86, s * 0.84, s * 0.58)
      ..close();
    canvas.drawPath(cheekLeft, creamPaint);
    canvas.drawPath(cheekRight, creamPaint);
    canvas.drawOval(faceRect, outline);

    // Cute painter beret
    final beret = Path()
      ..moveTo(s * 0.28, s * 0.28)
      ..quadraticBezierTo(s * 0.5, s * 0.04, s * 0.76, s * 0.26)
      ..quadraticBezierTo(s * 0.52, s * 0.32, s * 0.28, s * 0.28)
      ..close();
    canvas.drawPath(beret, Paint()..color = AppColors.lavender);
    canvas.drawPath(beret, outline);
    canvas.drawCircle(
      Offset(s * 0.52, s * 0.11),
      s * 0.045,
      Paint()..color = AppColors.accent,
    );
    canvas.drawCircle(Offset(s * 0.52, s * 0.11), s * 0.045, outline);

    // Eyes (blinking or happy arcs on tap!)
    final eyePaint = Paint()..color = AppColors.textPrimary;
    if (happy) {
      final happyStroke = Paint()
        ..color = AppColors.textPrimary
        ..style = PaintingStyle.stroke
        ..strokeWidth = s * 0.045
        ..strokeCap = StrokeCap.round;
      final leftArc = Path()
        ..moveTo(s * 0.31, s * 0.56)
        ..quadraticBezierTo(s * 0.37, s * 0.48, s * 0.43, s * 0.56);
      final rightArc = Path()
        ..moveTo(s * 0.57, s * 0.56)
        ..quadraticBezierTo(s * 0.63, s * 0.48, s * 0.69, s * 0.56);
      canvas.drawPath(leftArc, happyStroke);
      canvas.drawPath(rightArc, happyStroke);
    } else if (blinking) {
      final blinkStroke = Paint()
        ..color = AppColors.textPrimary
        ..style = PaintingStyle.stroke
        ..strokeWidth = s * 0.042
        ..strokeCap = StrokeCap.round;
      canvas.drawLine(
        Offset(s * 0.32, s * 0.54),
        Offset(s * 0.42, s * 0.54),
        blinkStroke,
      );
      canvas.drawLine(
        Offset(s * 0.58, s * 0.54),
        Offset(s * 0.68, s * 0.54),
        blinkStroke,
      );
    } else {
      canvas.drawCircle(Offset(s * 0.37, s * 0.54), s * 0.055, eyePaint);
      canvas.drawCircle(Offset(s * 0.63, s * 0.54), s * 0.055, eyePaint);
      final shine = Paint()..color = Colors.white;
      canvas.drawCircle(Offset(s * 0.385, s * 0.52), s * 0.02, shine);
      canvas.drawCircle(Offset(s * 0.645, s * 0.52), s * 0.02, shine);
    }

    // Rosy cheeks
    final blush = Paint()..color = AppColors.primary.withValues(alpha: 0.45);
    canvas.drawOval(
      Rect.fromCenter(center: Offset(s * 0.28, s * 0.65), width: s * 0.12, height: s * 0.07),
      blush,
    );
    canvas.drawOval(
      Rect.fromCenter(center: Offset(s * 0.72, s * 0.65), width: s * 0.12, height: s * 0.07),
      blush,
    );

    // Nose
    canvas.drawOval(
      Rect.fromCenter(center: Offset(s * 0.5, s * 0.66), width: s * 0.10, height: s * 0.07),
      eyePaint,
    );

    // Happy smile
    final smile = Path()
      ..moveTo(s * 0.42, s * 0.74)
      ..quadraticBezierTo(s * 0.5, s * (happy ? 0.84 : 0.80), s * 0.58, s * 0.74);
    canvas.drawPath(smile, outline..strokeWidth = s * 0.032);

    // Sparkles burst around Pip when tapped
    if (sparkleProgress > 0.01 && sparkleProgress < 0.99) {
      final fade = (1.0 - sparkleProgress).clamp(0.0, 1.0);
      final dist = s * (0.42 + sparkleProgress * 0.18);
      final r = s * 0.065 * (0.5 + 0.5 * math.sin(sparkleProgress * math.pi));
      final sp = Paint()..color = AppColors.accent.withValues(alpha: fade);
      for (final angle in [-2.3, -0.8, 0.4, 2.7]) {
        final cx = s * 0.5 + math.cos(angle) * dist;
        final cy = s * 0.48 + math.sin(angle) * dist;
        final path = Path()
          ..moveTo(cx, cy - r)
          ..quadraticBezierTo(cx, cy, cx + r, cy)
          ..quadraticBezierTo(cx, cy, cx, cy + r)
          ..quadraticBezierTo(cx, cy, cx - r, cy)
          ..quadraticBezierTo(cx, cy, cx, cy - r)
          ..close();
        canvas.drawPath(path, sp);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _MascotPainter oldDelegate) =>
      oldDelegate.blinking != blinking ||
      oldDelegate.happy != happy ||
      oldDelegate.sparkleProgress != sparkleProgress;
}
