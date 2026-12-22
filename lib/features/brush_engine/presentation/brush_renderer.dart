import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../shared/models/canvas_models.dart';

/// Stateless, high-performance renderer for all 12 brush types + eraser.
///
/// Uses smooth quadratic bezier path interpolation and deterministic seeded
/// pseudo-random offsets for textured brushes (crayon, spray, glitter) so
/// strokes never flicker across repaints.
abstract final class BrushRenderer {
  static void drawStroke(Canvas canvas, DrawingStroke stroke) {
    if (stroke.points.isEmpty) return;

    if (stroke.isEraser) {
      _drawEraser(canvas, stroke);
      return;
    }

    switch (stroke.brushType) {
      case BrushType.normalPencil:
        _drawPencil(canvas, stroke, soft: false);
      case BrushType.softPencil:
        _drawPencil(canvas, stroke, soft: true);
      case BrushType.crayon:
        _drawCrayon(canvas, stroke);
      case BrushType.marker:
        _drawMarker(canvas, stroke);
      case BrushType.paintbrush:
        _drawPaintbrush(canvas, stroke);
      case BrushType.watercolor:
        _drawWatercolor(canvas, stroke);
      case BrushType.calligraphy:
        _drawCalligraphy(canvas, stroke);
      case BrushType.neon:
        _drawNeon(canvas, stroke);
      case BrushType.spray:
        _drawSpray(canvas, stroke);
      case BrushType.rainbow:
        _drawRainbow(canvas, stroke);
      case BrushType.glitter:
        _drawGlitter(canvas, stroke);
      case BrushType.pixel:
        _drawPixel(canvas, stroke);
    }
  }

  static Path buildSmoothPath(List<StrokePoint> pts) {
    final path = Path();
    if (pts.isEmpty) return path;
    path.moveTo(pts.first.x, pts.first.y);
    if (pts.length == 1) {
      path.lineTo(pts.first.x + 0.1, pts.first.y + 0.1);
      return path;
    }
    for (int i = 1; i < pts.length - 1; i++) {
      final p0 = pts[i];
      final p1 = pts[i + 1];
      final midX = (p0.x + p1.x) * 0.5;
      final midY = (p0.y + p1.y) * 0.5;
      path.quadraticBezierTo(p0.x, p0.y, midX, midY);
    }
    path.lineTo(pts.last.x, pts.last.y);
    return path;
  }

  static void _drawEraser(Canvas canvas, DrawingStroke stroke) {
    final paint = Paint()
      ..blendMode = BlendMode.clear
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke.size * 1.4
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    canvas.drawPath(buildSmoothPath(stroke.points), paint);
  }

  static void _drawPencil(Canvas canvas, DrawingStroke stroke,
      {required bool soft}) {
    final baseColor = stroke.color
        .withValues(alpha: (stroke.opacity * (soft ? 0.45 : 0.9)).clamp(0.05, 1.0));
    final paint = Paint()
      ..color = baseColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = soft ? stroke.size * 1.2 : stroke.size
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..isAntiAlias = true;
    if (soft) {
      paint.maskFilter = MaskFilter.blur(BlurStyle.normal, stroke.size * 0.3);
    }
    canvas.drawPath(buildSmoothPath(stroke.points), paint);
  }

  static void _drawPaintbrush(Canvas canvas, DrawingStroke stroke) {
    final pts = stroke.points;
    if (pts.length < 2) {
      final p = pts.first;
      canvas.drawCircle(
        p.toOffset(),
        stroke.size * 0.5 * p.pressure,
        Paint()..color = stroke.color.withValues(alpha: stroke.opacity),
      );
      return;
    }
    final paint = Paint()
      ..color = stroke.color.withValues(alpha: stroke.opacity)
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..isAntiAlias = true;
    for (int i = 0; i < pts.length - 1; i++) {
      final a = pts[i];
      final b = pts[i + 1];
      final avgP = ((a.pressure + b.pressure) * 0.5).clamp(0.35, 1.3);
      paint.strokeWidth = stroke.size * avgP;
      canvas.drawLine(a.toOffset(), b.toOffset(), paint);
    }
  }

  static void _drawMarker(Canvas canvas, DrawingStroke stroke) {
    final paint = Paint()
      ..color = stroke.color.withValues(alpha: (stroke.opacity * 0.72).clamp(0.1, 0.95))
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke.size * 1.3
      ..strokeCap = StrokeCap.square
      ..strokeJoin = StrokeJoin.bevel
      ..isAntiAlias = true;
    canvas.drawPath(buildSmoothPath(stroke.points), paint);
  }

  static void _drawWatercolor(Canvas canvas, DrawingStroke stroke) {
    final path = buildSmoothPath(stroke.points);
    final outer = Paint()
      ..color = stroke.color.withValues(alpha: (stroke.opacity * 0.28).clamp(0.05, 0.45))
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke.size * 1.6
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..maskFilter = MaskFilter.blur(BlurStyle.normal, stroke.size * 0.45);
    final inner = Paint()
      ..color = stroke.color.withValues(alpha: (stroke.opacity * 0.42).clamp(0.08, 0.6))
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke.size * 0.95
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    canvas.drawPath(path, outer);
    canvas.drawPath(path, inner);
  }

  static void _drawCalligraphy(Canvas canvas, DrawingStroke stroke) {
    final pts = stroke.points;
    final paint = Paint()
      ..color = stroke.color.withValues(alpha: stroke.opacity)
      ..style = PaintingStyle.fill
      ..isAntiAlias = true;
    final half = stroke.size * 0.55;
    const dx = 0.707;
    const dy = -0.707;
    for (int i = 0; i < pts.length; i++) {
      final p = pts[i];
      if (i == pts.length - 1) {
        canvas.drawLine(
          Offset(p.x - half * dx, p.y - half * dy),
          Offset(p.x + half * dx, p.y + half * dy),
          Paint()
            ..color = paint.color
            ..strokeWidth = 3
            ..strokeCap = StrokeCap.round,
        );
      } else {
        final next = pts[i + 1];
        final quad = Path()
          ..moveTo(p.x - half * dx, p.y - half * dy)
          ..lineTo(p.x + half * dx, p.y + half * dy)
          ..lineTo(next.x + half * dx, next.y + half * dy)
          ..lineTo(next.x - half * dx, next.y - half * dy)
          ..close();
        canvas.drawPath(quad, paint);
      }
    }
  }

  static void _drawNeon(Canvas canvas, DrawingStroke stroke) {
    final path = buildSmoothPath(stroke.points);
    final glow = Paint()
      ..color = stroke.color.withValues(alpha: 0.65)
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke.size * 1.9
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..maskFilter = MaskFilter.blur(BlurStyle.normal, stroke.size * 0.6);
    final mid = Paint()
      ..color = stroke.color
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke.size * 1.0
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final core = Paint()
      ..color = Colors.white.withValues(alpha: 0.92)
      ..style = PaintingStyle.stroke
      ..strokeWidth = math.max(2.0, stroke.size * 0.36)
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    canvas.drawPath(path, glow);
    canvas.drawPath(path, mid);
    canvas.drawPath(path, core);
  }

  static void _drawCrayon(Canvas canvas, DrawingStroke stroke) {
    final rng = math.Random(stroke.id.hashCode);
    final basePaint = Paint()
      ..color = stroke.color.withValues(alpha: (stroke.opacity * 0.45).clamp(0.1, 0.8))
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke.size
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    canvas.drawPath(buildSmoothPath(stroke.points), basePaint);

    final grainPaint = Paint()
      ..color = stroke.color.withValues(alpha: (stroke.opacity * 0.85).clamp(0.2, 1.0));
    final radius = stroke.size * 0.52;
    for (final pt in stroke.points) {
      for (int k = 0; k < 5; k++) {
        final angle = rng.nextDouble() * math.pi * 2;
        final dist = rng.nextDouble() * radius;
        final dotR = 1.0 + rng.nextDouble() * (stroke.size * 0.14);
        canvas.drawCircle(
          Offset(pt.x + math.cos(angle) * dist, pt.y + math.sin(angle) * dist),
          dotR,
          grainPaint,
        );
      }
    }
  }

  static void _drawSpray(Canvas canvas, DrawingStroke stroke) {
    final rng = math.Random(stroke.id.hashCode);
    final paint = Paint()
      ..color = stroke.color.withValues(alpha: (stroke.opacity * 0.55).clamp(0.1, 0.85));
    final spread = stroke.size * 1.15;
    for (final pt in stroke.points) {
      for (int k = 0; k < 14; k++) {
        final angle = rng.nextDouble() * math.pi * 2;
        final dist = math.sqrt(rng.nextDouble()) * spread;
        final dotSize = 0.8 + rng.nextDouble() * 2.2;
        canvas.drawCircle(
          Offset(pt.x + math.cos(angle) * dist, pt.y + math.sin(angle) * dist),
          dotSize,
          paint,
        );
      }
    }
  }

  static void _drawRainbow(Canvas canvas, DrawingStroke stroke) {
    final pts = stroke.points;
    if (pts.length == 1) {
      canvas.drawCircle(
        pts.first.toOffset(),
        stroke.size * 0.5,
        Paint()..color = HSVColor.fromAHSV(stroke.opacity, 0, 0.9, 1.0).toColor(),
      );
      return;
    }
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke.size
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    for (int i = 0; i < pts.length - 1; i++) {
      final hue = (i * 8.0) % 360.0;
      paint.color = HSVColor.fromAHSV(stroke.opacity, hue, 0.88, 0.98).toColor();
      canvas.drawLine(pts[i].toOffset(), pts[i + 1].toOffset(), paint);
    }
  }

  static void _drawGlitter(Canvas canvas, DrawingStroke stroke) {
    final rng = math.Random(stroke.id.hashCode);
    final basePaint = Paint()
      ..color = stroke.color.withValues(alpha: (stroke.opacity * 0.5).clamp(0.15, 0.85))
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke.size * 0.7
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    canvas.drawPath(buildSmoothPath(stroke.points), basePaint);

    final sparkleWhite = Paint()..color = Colors.white;
    final sparkleGold = Paint()..color = const Color(0xFFFFE57F);
    final spread = stroke.size * 0.95;

    for (int i = 0; i < stroke.points.length; i++) {
      final pt = stroke.points[i];
      for (int k = 0; k < 3; k++) {
        final angle = rng.nextDouble() * math.pi * 2;
        final dist = rng.nextDouble() * spread;
        final sx = pt.x + math.cos(angle) * dist;
        final sy = pt.y + math.sin(angle) * dist;
        final r = 2.0 + rng.nextDouble() * (stroke.size * 0.24);
        final useGold = rng.nextBool();
        _drawSparkle(canvas, Offset(sx, sy), r, useGold ? sparkleGold : sparkleWhite);
      }
    }
  }

  static void _drawSparkle(Canvas canvas, Offset center, double r, Paint paint) {
    final path = Path()
      ..moveTo(center.dx, center.dy - r)
      ..quadraticBezierTo(center.dx, center.dy, center.dx + r, center.dy)
      ..quadraticBezierTo(center.dx, center.dy, center.dx, center.dy + r)
      ..quadraticBezierTo(center.dx, center.dy, center.dx - r, center.dy)
      ..quadraticBezierTo(center.dx, center.dy, center.dx, center.dy - r)
      ..close();
    canvas.drawPath(path, paint);
  }

  static void _drawPixel(Canvas canvas, DrawingStroke stroke) {
    final step = math.max(6.0, stroke.size);
    final paint = Paint()
      ..color = stroke.color.withValues(alpha: stroke.opacity)
      ..style = PaintingStyle.fill;
    for (final pt in stroke.points) {
      final gx = (pt.x / step).floor() * step;
      final gy = (pt.y / step).floor() * step;
      canvas.drawRect(Rect.fromLTWH(gx, gy, step, step), paint);
    }
  }
}
