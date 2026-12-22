import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

/// Draws clean, bold, fully-enclosed black-and-white coloring book illustrations.
///
/// Every shape uses thick round-joined black ink strokes over white so that the
/// scanline flood-fill engine detects crisp closed regions with zero leaks.
class ColoringIllustrationPainter extends CustomPainter {
  const ColoringIllustrationPainter({
    required this.motif,
    this.fillWhiteBackground = true,
    this.strokeScale = 1.0,
  });

  final String motif;
  final bool fillWhiteBackground;
  final double strokeScale;

  @override
  void paint(Canvas canvas, Size size) {
    if (fillWhiteBackground) {
      canvas.drawRect(
        Offset.zero & size,
        Paint()..color = Colors.white,
      );
    }

    final s = math.min(size.width, size.height);
    final ox = (size.width - s) * 0.5;
    final oy = (size.height - s) * 0.5;
    canvas.save();
    canvas.translate(ox, oy);

    final strokeW = math.max(2.2, s * 0.014 * strokeScale);
    final ink = Paint()
      ..color = Colors.black
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeW
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..isAntiAlias = true;

    final solidWhite = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;

    void outlineOval(Rect r) {
      if (fillWhiteBackground) canvas.drawOval(r, solidWhite);
      canvas.drawOval(r, ink);
    }

    void outlineCircle(Offset c, double r) {
      if (fillWhiteBackground) canvas.drawCircle(c, r, solidWhite);
      canvas.drawCircle(c, r, ink);
    }

    void outlineRect(Rect r, [double radius = 0]) {
      if (radius > 0) {
        final rr = RRect.fromRectAndRadius(r, Radius.circular(radius));
        if (fillWhiteBackground) canvas.drawRRect(rr, solidWhite);
        canvas.drawRRect(rr, ink);
      } else {
        if (fillWhiteBackground) canvas.drawRect(r, solidWhite);
        canvas.drawRect(r, ink);
      }
    }

    void outlinePath(Path p) {
      if (fillWhiteBackground) canvas.drawPath(p, solidWhite);
      canvas.drawPath(p, ink);
    }

    switch (motif) {
      case 'cat':
        // Ears
        outlinePath(Path()
          ..moveTo(s * 0.25, s * 0.36)
          ..lineTo(s * 0.24, s * 0.14)
          ..lineTo(s * 0.42, s * 0.26)
          ..close());
        outlinePath(Path()
          ..moveTo(s * 0.75, s * 0.36)
          ..lineTo(s * 0.76, s * 0.14)
          ..lineTo(s * 0.58, s * 0.26)
          ..close());
        // Body & tail
        outlinePath(Path()
          ..moveTo(s * 0.68, s * 0.76)
          ..cubicTo(s * 0.90, s * 0.78, s * 0.92, s * 0.54, s * 0.80, s * 0.52)
          ..cubicTo(s * 0.76, s * 0.52, s * 0.76, s * 0.66, s * 0.66, s * 0.68)
          ..close());
        outlineOval(Rect.fromCenter(
            center: Offset(s * 0.5, s * 0.72), width: s * 0.44, height: s * 0.36));
        outlineOval(Rect.fromCenter(
            center: Offset(s * 0.5, s * 0.74), width: s * 0.24, height: s * 0.22));
        // Head
        outlineOval(Rect.fromCenter(
            center: Offset(s * 0.5, s * 0.40), width: s * 0.52, height: s * 0.42));
        // Eyes
        outlineCircle(Offset(s * 0.40, s * 0.38), s * 0.055);
        outlineCircle(Offset(s * 0.60, s * 0.38), s * 0.055);
        canvas.drawCircle(Offset(s * 0.40, s * 0.38), s * 0.025, Paint()..color = Colors.black);
        canvas.drawCircle(Offset(s * 0.60, s * 0.38), s * 0.025, Paint()..color = Colors.black);
        // Nose & mouth
        outlinePath(Path()
          ..moveTo(s * 0.47, s * 0.45)
          ..lineTo(s * 0.53, s * 0.45)
          ..lineTo(s * 0.50, s * 0.49)
          ..close());
        canvas.drawPath(
          Path()
            ..moveTo(s * 0.50, s * 0.49)
            ..quadraticBezierTo(s * 0.45, s * 0.55, s * 0.40, s * 0.51)
            ..moveTo(s * 0.50, s * 0.49)
            ..quadraticBezierTo(s * 0.55, s * 0.55, s * 0.60, s * 0.51),
          ink,
        );
        // Whiskers
        canvas.drawLine(Offset(s * 0.16, s * 0.44), Offset(s * 0.31, s * 0.46), ink);
        canvas.drawLine(Offset(s * 0.16, s * 0.51), Offset(s * 0.31, s * 0.49), ink);
        canvas.drawLine(Offset(s * 0.84, s * 0.44), Offset(s * 0.69, s * 0.46), ink);
        canvas.drawLine(Offset(s * 0.84, s * 0.51), Offset(s * 0.69, s * 0.49), ink);

      case 'dog':
        // Floppy ears
        outlineOval(Rect.fromCenter(
            center: Offset(s * 0.24, s * 0.46), width: s * 0.18, height: s * 0.34));
        outlineOval(Rect.fromCenter(
            center: Offset(s * 0.76, s * 0.46), width: s * 0.18, height: s * 0.34));
        // Body
        outlineOval(Rect.fromCenter(
            center: Offset(s * 0.5, s * 0.74), width: s * 0.42, height: s * 0.34));
        // Collar
        outlineRect(
          Rect.fromCenter(center: Offset(s * 0.5, s * 0.58), width: s * 0.32, height: s * 0.06),
          s * 0.02,
        );
        // Head
        outlineCircle(Offset(s * 0.5, s * 0.39), s * 0.23);
        outlineCircle(Offset(s * 0.41, s * 0.35), s * 0.045);
        outlineCircle(Offset(s * 0.59, s * 0.35), s * 0.045);
        canvas.drawCircle(Offset(s * 0.41, s * 0.35), s * 0.022, Paint()..color = Colors.black);
        canvas.drawCircle(Offset(s * 0.59, s * 0.35), s * 0.022, Paint()..color = Colors.black);
        outlineOval(Rect.fromCenter(
            center: Offset(s * 0.5, s * 0.46), width: s * 0.22, height: s * 0.14));
        canvas.drawOval(
          Rect.fromCenter(center: Offset(s * 0.5, s * 0.43), width: s * 0.09, height: s * 0.06),
          Paint()..color = Colors.black,
        );

      case 'bear':
        outlineCircle(Offset(s * 0.30, s * 0.23), s * 0.10);
        outlineCircle(Offset(s * 0.70, s * 0.23), s * 0.10);
        outlineCircle(Offset(s * 0.30, s * 0.23), s * 0.05);
        outlineCircle(Offset(s * 0.70, s * 0.23), s * 0.05);
        outlineOval(Rect.fromCenter(
            center: Offset(s * 0.27, s * 0.66), width: s * 0.18, height: s * 0.28));
        outlineOval(Rect.fromCenter(
            center: Offset(s * 0.73, s * 0.66), width: s * 0.18, height: s * 0.28));
        outlineOval(Rect.fromCenter(
            center: Offset(s * 0.5, s * 0.72), width: s * 0.44, height: s * 0.38));
        outlineOval(Rect.fromCenter(
            center: Offset(s * 0.5, s * 0.73), width: s * 0.24, height: s * 0.22));
        outlineCircle(Offset(s * 0.5, s * 0.40), s * 0.22);
        outlineOval(Rect.fromCenter(
            center: Offset(s * 0.5, s * 0.47), width: s * 0.18, height: s * 0.13));
        canvas.drawCircle(Offset(s * 0.42, s * 0.36), s * 0.025, Paint()..color = Colors.black);
        canvas.drawCircle(Offset(s * 0.58, s * 0.36), s * 0.025, Paint()..color = Colors.black);
        canvas.drawOval(
          Rect.fromCenter(center: Offset(s * 0.5, s * 0.44), width: s * 0.07, height: s * 0.05),
          Paint()..color = Colors.black,
        );

      case 'bunny':
        outlineOval(Rect.fromCenter(
            center: Offset(s * 0.38, s * 0.23), width: s * 0.13, height: s * 0.32));
        outlineOval(Rect.fromCenter(
            center: Offset(s * 0.62, s * 0.23), width: s * 0.13, height: s * 0.32));
        outlineOval(Rect.fromCenter(
            center: Offset(s * 0.5, s * 0.74), width: s * 0.42, height: s * 0.34));
        outlineCircle(Offset(s * 0.5, s * 0.46), s * 0.21);
        outlineOval(Rect.fromCenter(
            center: Offset(s * 0.5, s * 0.75), width: s * 0.22, height: s * 0.20));
        canvas.drawCircle(Offset(s * 0.42, s * 0.42), s * 0.026, Paint()..color = Colors.black);
        canvas.drawCircle(Offset(s * 0.58, s * 0.42), s * 0.026, Paint()..color = Colors.black);
        outlineCircle(Offset(s * 0.5, s * 0.49), s * 0.032);

      case 'butterfly':
        // Four big enclosed wings
        outlineOval(Rect.fromCenter(
            center: Offset(s * 0.29, s * 0.36), width: s * 0.34, height: s * 0.30));
        outlineOval(Rect.fromCenter(
            center: Offset(s * 0.71, s * 0.36), width: s * 0.34, height: s * 0.30));
        outlineOval(Rect.fromCenter(
            center: Offset(s * 0.33, s * 0.64), width: s * 0.26, height: s * 0.26));
        outlineOval(Rect.fromCenter(
            center: Offset(s * 0.67, s * 0.64), width: s * 0.26, height: s * 0.26));
        // Decorative wing circles
        outlineCircle(Offset(s * 0.27, s * 0.36), s * 0.075);
        outlineCircle(Offset(s * 0.73, s * 0.36), s * 0.075);
        outlineCircle(Offset(s * 0.33, s * 0.64), s * 0.055);
        outlineCircle(Offset(s * 0.67, s * 0.64), s * 0.055);
        // Body
        outlineOval(Rect.fromCenter(
            center: Offset(s * 0.5, s * 0.52), width: s * 0.12, height: s * 0.48));
        outlineCircle(Offset(s * 0.5, s * 0.25), s * 0.07);
        // Antennae
        canvas.drawPath(
          Path()
            ..moveTo(s * 0.46, s * 0.20)
            ..quadraticBezierTo(s * 0.38, s * 0.08, s * 0.32, s * 0.12)
            ..moveTo(s * 0.54, s * 0.20)
            ..quadraticBezierTo(s * 0.62, s * 0.08, s * 0.68, s * 0.12),
          ink,
        );

      case 'flower':
        // Stem & leaves
        outlineRect(Rect.fromLTWH(s * 0.47, s * 0.54, s * 0.06, s * 0.34), s * 0.02);
        outlineOval(Rect.fromCenter(
            center: Offset(s * 0.34, s * 0.72), width: s * 0.24, height: s * 0.12));
        outlineOval(Rect.fromCenter(
            center: Offset(s * 0.66, s * 0.68), width: s * 0.24, height: s * 0.12));
        // 8 petals around center
        for (int i = 0; i < 8; i++) {
          final a = i * math.pi / 4;
          final px = s * 0.5 + math.cos(a) * s * 0.20;
          final py = s * 0.38 + math.sin(a) * s * 0.20;
          outlineCircle(Offset(px, py), s * 0.105);
        }
        outlineCircle(Offset(s * 0.5, s * 0.38), s * 0.125);

      case 'car':
        // Roof
        outlinePath(Path()
          ..moveTo(s * 0.24, s * 0.48)
          ..lineTo(s * 0.34, s * 0.28)
          ..lineTo(s * 0.66, s * 0.28)
          ..lineTo(s * 0.76, s * 0.48)
          ..close());
        // Body
        outlineRect(Rect.fromLTWH(s * 0.12, s * 0.48, s * 0.76, s * 0.22), s * 0.06);
        // Windows
        outlineRect(Rect.fromLTWH(s * 0.33, s * 0.32, s * 0.15, s * 0.14), s * 0.02);
        outlineRect(Rect.fromLTWH(s * 0.52, s * 0.32, s * 0.15, s * 0.14), s * 0.02);
        // Wheels
        outlineCircle(Offset(s * 0.29, s * 0.70), s * 0.11);
        outlineCircle(Offset(s * 0.29, s * 0.70), s * 0.05);
        outlineCircle(Offset(s * 0.71, s * 0.70), s * 0.11);
        outlineCircle(Offset(s * 0.71, s * 0.70), s * 0.05);

      case 'rocket':
        // Fins
        outlinePath(Path()
          ..moveTo(s * 0.36, s * 0.58)
          ..lineTo(s * 0.18, s * 0.78)
          ..lineTo(s * 0.38, s * 0.74)
          ..close());
        outlinePath(Path()
          ..moveTo(s * 0.64, s * 0.58)
          ..lineTo(s * 0.82, s * 0.78)
          ..lineTo(s * 0.62, s * 0.74)
          ..close());
        // Flame
        outlinePath(Path()
          ..moveTo(s * 0.40, s * 0.74)
          ..lineTo(s * 0.50, s * 0.92)
          ..lineTo(s * 0.60, s * 0.74)
          ..close());
        // Body
        outlineOval(Rect.fromCenter(
            center: Offset(s * 0.5, s * 0.48), width: s * 0.30, height: s * 0.60));
        // Nose stripe
        outlinePath(Path()
          ..moveTo(s * 0.38, s * 0.28)
          ..lineTo(s * 0.50, s * 0.10)
          ..lineTo(s * 0.62, s * 0.28)
          ..close());
        // Window
        outlineCircle(Offset(s * 0.5, s * 0.45), s * 0.085);
        outlineCircle(Offset(s * 0.5, s * 0.45), s * 0.05);

      case 'house':
        // Chimney
        outlineRect(Rect.fromLTWH(s * 0.64, s * 0.20, s * 0.10, s * 0.22));
        // Walls
        outlineRect(Rect.fromLTWH(s * 0.20, s * 0.46, s * 0.60, s * 0.40), s * 0.02);
        // Roof
        outlinePath(Path()
          ..moveTo(s * 0.12, s * 0.48)
          ..lineTo(s * 0.50, s * 0.18)
          ..lineTo(s * 0.88, s * 0.48)
          ..close());
        // Door
        outlineRect(Rect.fromLTWH(s * 0.43, s * 0.62, s * 0.14, s * 0.24), s * 0.02);
        // Windows
        outlineRect(Rect.fromLTWH(s * 0.26, s * 0.56, s * 0.12, s * 0.12), s * 0.02);
        outlineRect(Rect.fromLTWH(s * 0.62, s * 0.56, s * 0.12, s * 0.12), s * 0.02);
        // Doorknob
        outlineCircle(Offset(s * 0.54, s * 0.74), s * 0.015);

      case 'fish':
        // Tail
        outlinePath(Path()
          ..moveTo(s * 0.70, s * 0.50)
          ..lineTo(s * 0.90, s * 0.30)
          ..lineTo(s * 0.90, s * 0.70)
          ..close());
        // Top fin
        outlinePath(Path()
          ..moveTo(s * 0.36, s * 0.32)
          ..quadraticBezierTo(s * 0.50, s * 0.12, s * 0.60, s * 0.34)
          ..close());
        // Body
        outlineOval(Rect.fromCenter(
            center: Offset(s * 0.45, s * 0.50), width: s * 0.58, height: s * 0.38));
        // Stripes
        canvas.drawPath(
          Path()
            ..moveTo(s * 0.44, s * 0.31)
            ..quadraticBezierTo(s * 0.40, s * 0.50, s * 0.44, s * 0.69)
            ..moveTo(s * 0.58, s * 0.33)
            ..quadraticBezierTo(s * 0.54, s * 0.50, s * 0.58, s * 0.67),
          ink,
        );
        outlineCircle(Offset(s * 0.29, s * 0.45), s * 0.05);
        canvas.drawCircle(Offset(s * 0.28, s * 0.45), s * 0.022, Paint()..color = Colors.black);
        // Bubbles
        outlineCircle(Offset(s * 0.14, s * 0.32), s * 0.035);
        outlineCircle(Offset(s * 0.19, s * 0.22), s * 0.025);

      case 'rainbow':
        for (int i = 0; i < 6; i++) {
          final r = s * (0.42 - i * 0.055);
          final path = Path()
            ..arcTo(
              Rect.fromCircle(center: Offset(s * 0.5, s * 0.72), radius: r),
              math.pi,
              math.pi,
              false,
            )
            ..close();
          outlinePath(path);
        }
        // Clouds
        outlineOval(Rect.fromCenter(center: Offset(s * 0.18, s * 0.72), width: s * 0.24, height: s * 0.16));
        outlineOval(Rect.fromCenter(center: Offset(s * 0.82, s * 0.72), width: s * 0.24, height: s * 0.16));

      case 'sun':
        for (int i = 0; i < 12; i++) {
          final a = i * math.pi / 6;
          final p1 = Offset(s * 0.5 + math.cos(a - 0.14) * s * 0.24, s * 0.5 + math.sin(a - 0.14) * s * 0.24);
          final p2 = Offset(s * 0.5 + math.cos(a) * s * 0.44, s * 0.5 + math.sin(a) * s * 0.44);
          final p3 = Offset(s * 0.5 + math.cos(a + 0.14) * s * 0.24, s * 0.5 + math.sin(a + 0.14) * s * 0.24);
          outlinePath(Path()
            ..moveTo(p1.dx, p1.dy)
            ..lineTo(p2.dx, p2.dy)
            ..lineTo(p3.dx, p3.dy)
            ..close());
        }
        outlineCircle(Offset(s * 0.5, s * 0.5), s * 0.23);
        canvas.drawCircle(Offset(s * 0.42, s * 0.46), s * 0.025, Paint()..color = Colors.black);
        canvas.drawCircle(Offset(s * 0.58, s * 0.46), s * 0.025, Paint()..color = Colors.black);
        canvas.drawPath(
          Path()
            ..moveTo(s * 0.42, s * 0.56)
            ..quadraticBezierTo(s * 0.50, s * 0.65, s * 0.58, s * 0.56),
          ink,
        );

      case 'castle':
        outlineRect(Rect.fromLTWH(s * 0.16, s * 0.36, s * 0.16, s * 0.50));
        outlineRect(Rect.fromLTWH(s * 0.68, s * 0.36, s * 0.16, s * 0.50));
        outlineRect(Rect.fromLTWH(s * 0.32, s * 0.46, s * 0.36, s * 0.40));
        outlinePath(Path()
          ..moveTo(s * 0.12, s * 0.36)
          ..lineTo(s * 0.24, s * 0.16)
          ..lineTo(s * 0.36, s * 0.36)
          ..close());
        outlinePath(Path()
          ..moveTo(s * 0.64, s * 0.36)
          ..lineTo(s * 0.76, s * 0.16)
          ..lineTo(s * 0.88, s * 0.36)
          ..close());
        outlinePath(Path()
          ..moveTo(s * 0.38, s * 0.46)
          ..lineTo(s * 0.50, s * 0.22)
          ..lineTo(s * 0.62, s * 0.46)
          ..close());
        // Gate
        outlineRect(Rect.fromLTWH(s * 0.42, s * 0.64, s * 0.16, s * 0.22), s * 0.08);
        outlineCircle(Offset(s * 0.24, s * 0.52), s * 0.04);
        outlineCircle(Offset(s * 0.76, s * 0.52), s * 0.04);

      case 'crown':
        outlinePath(Path()
          ..moveTo(s * 0.14, s * 0.72)
          ..lineTo(s * 0.12, s * 0.30)
          ..lineTo(s * 0.34, s * 0.48)
          ..lineTo(s * 0.50, s * 0.20)
          ..lineTo(s * 0.66, s * 0.48)
          ..lineTo(s * 0.88, s * 0.30)
          ..lineTo(s * 0.86, s * 0.72)
          ..close());
        outlineRect(Rect.fromLTWH(s * 0.14, s * 0.66, s * 0.72, s * 0.12), s * 0.03);
        outlineCircle(Offset(s * 0.12, s * 0.26), s * 0.045);
        outlineCircle(Offset(s * 0.50, s * 0.17), s * 0.055);
        outlineCircle(Offset(s * 0.88, s * 0.26), s * 0.045);
        outlineCircle(Offset(s * 0.32, s * 0.72), s * 0.035);
        outlineCircle(Offset(s * 0.50, s * 0.72), s * 0.035);
        outlineCircle(Offset(s * 0.68, s * 0.72), s * 0.035);

      case 'cupcake':
        outlinePath(Path()
          ..moveTo(s * 0.24, s * 0.56)
          ..lineTo(s * 0.32, s * 0.86)
          ..lineTo(s * 0.68, s * 0.86)
          ..lineTo(s * 0.76, s * 0.56)
          ..close());
        outlineOval(Rect.fromCenter(center: Offset(s * 0.5, s * 0.48), width: s * 0.58, height: s * 0.28));
        outlineOval(Rect.fromCenter(center: Offset(s * 0.5, s * 0.36), width: s * 0.42, height: s * 0.22));
        outlineCircle(Offset(s * 0.5, s * 0.22), s * 0.075);
        // Stripes
        canvas.drawLine(Offset(s * 0.40, s * 0.56), Offset(s * 0.42, s * 0.86), ink);
        canvas.drawLine(Offset(s * 0.50, s * 0.56), Offset(s * 0.50, s * 0.86), ink);
        canvas.drawLine(Offset(s * 0.60, s * 0.56), Offset(s * 0.58, s * 0.86), ink);

      case 'ice_cream':
        outlinePath(Path()
          ..moveTo(s * 0.34, s * 0.50)
          ..lineTo(s * 0.50, s * 0.90)
          ..lineTo(s * 0.66, s * 0.50)
          ..close());
        outlineCircle(Offset(s * 0.42, s * 0.42), s * 0.14);
        outlineCircle(Offset(s * 0.58, s * 0.42), s * 0.14);
        outlineCircle(Offset(s * 0.50, s * 0.28), s * 0.14);
        outlineCircle(Offset(s * 0.50, s * 0.12), s * 0.05);

      case 'apple':
        outlinePath(Path()
          ..moveTo(s * 0.50, s * 0.28)
          ..quadraticBezierTo(s * 0.54, s * 0.12, s * 0.64, s * 0.16)
          ..quadraticBezierTo(s * 0.56, s * 0.24, s * 0.50, s * 0.28));
        outlineOval(Rect.fromCenter(center: Offset(s * 0.62, s * 0.22), width: s * 0.18, height: s * 0.09));
        outlineOval(Rect.fromCenter(center: Offset(s * 0.40, s * 0.54), width: s * 0.36, height: s * 0.52));
        outlineOval(Rect.fromCenter(center: Offset(s * 0.60, s * 0.54), width: s * 0.36, height: s * 0.52));

      case 'robot':
        // Antenna
        outlineRect(Rect.fromLTWH(s * 0.48, s * 0.12, s * 0.04, s * 0.12));
        outlineCircle(Offset(s * 0.5, s * 0.10), s * 0.05);
        // Head
        outlineRect(Rect.fromLTWH(s * 0.28, s * 0.24, s * 0.44, s * 0.26), s * 0.05);
        outlineCircle(Offset(s * 0.40, s * 0.35), s * 0.05);
        outlineCircle(Offset(s * 0.60, s * 0.35), s * 0.05);
        outlineRect(Rect.fromLTWH(s * 0.40, s * 0.43, s * 0.20, s * 0.04), s * 0.02);
        // Body
        outlineRect(Rect.fromLTWH(s * 0.26, s * 0.52, s * 0.48, s * 0.30), s * 0.04);
        outlineRect(Rect.fromLTWH(s * 0.36, s * 0.60, s * 0.28, s * 0.14), s * 0.02);
        // Arms & legs
        outlineRect(Rect.fromLTWH(s * 0.14, s * 0.56, s * 0.10, s * 0.22), s * 0.03);
        outlineRect(Rect.fromLTWH(s * 0.76, s * 0.56, s * 0.10, s * 0.22), s * 0.03);
        outlineRect(Rect.fromLTWH(s * 0.34, s * 0.82, s * 0.10, s * 0.12), s * 0.02);
        outlineRect(Rect.fromLTWH(s * 0.56, s * 0.82, s * 0.10, s * 0.12), s * 0.02);

      case 'planet':
        outlineOval(Rect.fromCenter(center: Offset(s * 0.5, s * 0.52), width: s * 0.82, height: s * 0.22));
        outlineCircle(Offset(s * 0.5, s * 0.5), s * 0.24);
        outlineCircle(Offset(s * 0.40, s * 0.42), s * 0.04);
        outlineCircle(Offset(s * 0.60, s * 0.56), s * 0.055);
        outlineCircle(Offset(s * 0.54, s * 0.36), s * 0.025);

      case 'boat':
        outlinePath(Path()
          ..moveTo(s * 0.16, s * 0.64)
          ..lineTo(s * 0.84, s * 0.64)
          ..lineTo(s * 0.72, s * 0.82)
          ..lineTo(s * 0.28, s * 0.82)
          ..close());
        outlineRect(Rect.fromLTWH(s * 0.48, s * 0.22, s * 0.04, s * 0.42));
        outlinePath(Path()
          ..moveTo(s * 0.52, s * 0.24)
          ..lineTo(s * 0.80, s * 0.58)
          ..lineTo(s * 0.52, s * 0.58)
          ..close());
        outlinePath(Path()
          ..moveTo(s * 0.48, s * 0.30)
          ..lineTo(s * 0.22, s * 0.58)
          ..lineTo(s * 0.48, s * 0.58)
          ..close());

      case 'tree':
        outlineRect(Rect.fromLTWH(s * 0.43, s * 0.54, s * 0.14, s * 0.34), s * 0.02);
        outlineCircle(Offset(s * 0.35, s * 0.46), s * 0.17);
        outlineCircle(Offset(s * 0.65, s * 0.46), s * 0.17);
        outlineCircle(Offset(s * 0.50, s * 0.32), s * 0.19);
        outlineCircle(Offset(s * 0.40, s * 0.36), s * 0.035);
        outlineCircle(Offset(s * 0.60, s * 0.40), s * 0.035);
        outlineCircle(Offset(s * 0.50, s * 0.48), s * 0.035);

      case 'balloons':
        canvas.drawLine(Offset(s * 0.30, s * 0.60), Offset(s * 0.50, s * 0.88), ink);
        canvas.drawLine(Offset(s * 0.52, s * 0.54), Offset(s * 0.50, s * 0.88), ink);
        canvas.drawLine(Offset(s * 0.72, s * 0.60), Offset(s * 0.50, s * 0.88), ink);
        outlineOval(Rect.fromCenter(center: Offset(s * 0.30, s * 0.42), width: s * 0.24, height: s * 0.32));
        outlineOval(Rect.fromCenter(center: Offset(s * 0.52, s * 0.34), width: s * 0.26, height: s * 0.34));
        outlineOval(Rect.fromCenter(center: Offset(s * 0.72, s * 0.44), width: s * 0.24, height: s * 0.30));

      case 'dino':
        // Spikes
        for (int i = 0; i < 4; i++) {
          final x = s * (0.28 + i * 0.08);
          final y = s * (0.58 - i * 0.06);
          outlinePath(Path()
            ..moveTo(x - s * 0.04, y)
            ..lineTo(x, y - s * 0.09)
            ..lineTo(x + s * 0.04, y)
            ..close());
        }
        outlineOval(Rect.fromCenter(center: Offset(s * 0.48, s * 0.64), width: s * 0.44, height: s * 0.30));
        outlineOval(Rect.fromCenter(center: Offset(s * 0.68, s * 0.34), width: s * 0.26, height: s * 0.20));
        outlineRect(Rect.fromLTWH(s * 0.32, s * 0.74, s * 0.10, s * 0.14), s * 0.03);
        outlineRect(Rect.fromLTWH(s * 0.54, s * 0.74, s * 0.10, s * 0.14), s * 0.03);
        canvas.drawCircle(Offset(s * 0.72, s * 0.31), s * 0.024, Paint()..color = Colors.black);

      case 'dino_egg':
        outlineOval(Rect.fromCenter(center: Offset(s * 0.5, s * 0.54), width: s * 0.50, height: s * 0.66));
        canvas.drawPath(
          Path()
            ..moveTo(s * 0.25, s * 0.52)
            ..lineTo(s * 0.36, s * 0.44)
            ..lineTo(s * 0.46, s * 0.56)
            ..lineTo(s * 0.58, s * 0.44)
            ..lineTo(s * 0.75, s * 0.54),
          ink,
        );
        outlineCircle(Offset(s * 0.40, s * 0.68), s * 0.06);
        outlineCircle(Offset(s * 0.62, s * 0.72), s * 0.05);

      case 'bird':
        outlineOval(Rect.fromCenter(center: Offset(s * 0.50, s * 0.56), width: s * 0.46, height: s * 0.34));
        outlinePath(Path()
          ..moveTo(s * 0.28, s * 0.52)
          ..lineTo(s * 0.14, s * 0.42)
          ..lineTo(s * 0.18, s * 0.62)
          ..close());
        outlineCircle(Offset(s * 0.64, s * 0.36), s * 0.15);
        outlinePath(Path()
          ..moveTo(s * 0.78, s * 0.33)
          ..lineTo(s * 0.90, s * 0.37)
          ..lineTo(s * 0.78, s * 0.41)
          ..close());
        outlineOval(Rect.fromCenter(center: Offset(s * 0.46, s * 0.58), width: s * 0.24, height: s * 0.15));
        canvas.drawCircle(Offset(s * 0.68, s * 0.33), s * 0.025, Paint()..color = Colors.black);

      case 'shield':
        outlinePath(Path()
          ..moveTo(s * 0.50, s * 0.14)
          ..lineTo(s * 0.82, s * 0.28)
          ..lineTo(s * 0.74, s * 0.64)
          ..lineTo(s * 0.50, s * 0.88)
          ..lineTo(s * 0.26, s * 0.64)
          ..lineTo(s * 0.18, s * 0.28)
          ..close());
        outlinePath(_starPath(Offset(s * 0.5, s * 0.49), s * 0.18, s * 0.08, 5));

      case 'star_burst':
      default:
        outlinePath(_starPath(Offset(s * 0.5, s * 0.5), s * 0.38, s * 0.17, 5));
        outlineCircle(Offset(s * 0.5, s * 0.5), s * 0.11);
        outlineCircle(Offset(s * 0.22, s * 0.24), s * 0.055);
        outlineCircle(Offset(s * 0.78, s * 0.24), s * 0.055);
        outlineCircle(Offset(s * 0.22, s * 0.76), s * 0.055);
        outlineCircle(Offset(s * 0.78, s * 0.76), s * 0.055);
    }

    canvas.restore();
  }

  static Path _starPath(Offset c, double outerR, double innerR, int points) {
    final path = Path();
    for (int i = 0; i < points * 2; i++) {
      final r = i.isEven ? outerR : innerR;
      final a = -math.pi / 2 + i * math.pi / points;
      final x = c.dx + math.cos(a) * r;
      final y = c.dy + math.sin(a) * r;
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }
    path.close();
    return path;
  }

  @override
  bool shouldRepaint(covariant ColoringIllustrationPainter oldDelegate) {
    return oldDelegate.motif != motif ||
        oldDelegate.fillWhiteBackground != fillWhiteBackground ||
        oldDelegate.strokeScale != strokeScale;
  }
}
