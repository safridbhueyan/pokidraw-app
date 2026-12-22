import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../shared/models/canvas_models.dart';

/// Stateless vector renderer for all 11 supported geometric shapes.
abstract final class ShapeRenderer {
  static void drawShape(Canvas canvas, CanvasShapeItem item, {bool selected = false}) {
    canvas.save();
    canvas.translate(item.cx, item.cy);
    if (item.rotation != 0) canvas.rotate(item.rotation);

    final rect = Rect.fromCenter(
      center: Offset.zero,
      width: item.width,
      height: item.height,
    );

    final fillPaint = Paint()
      ..color = item.color
      ..style = PaintingStyle.fill
      ..isAntiAlias = true;

    final strokePaint = Paint()
      ..color = item.color
      ..style = PaintingStyle.stroke
      ..strokeWidth = item.strokeWidth
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..isAntiAlias = true;

    switch (item.type) {
      case ShapeType.circle:
        final r = math.min(item.width, item.height) * 0.5;
        canvas.drawCircle(Offset.zero, r, item.filled ? fillPaint : strokePaint);

      case ShapeType.oval:
        canvas.drawOval(rect, item.filled ? fillPaint : strokePaint);

      case ShapeType.rectangle:
        final rr = RRect.fromRectAndRadius(rect, const Radius.circular(12));
        canvas.drawRRect(rr, item.filled ? fillPaint : strokePaint);

      case ShapeType.square:
        final side = math.min(item.width, item.height);
        final sq = Rect.fromCenter(center: Offset.zero, width: side, height: side);
        final rr = RRect.fromRectAndRadius(sq, const Radius.circular(10));
        canvas.drawRRect(rr, item.filled ? fillPaint : strokePaint);

      case ShapeType.triangle:
        final p = Path()
          ..moveTo(0, -item.height * 0.5)
          ..lineTo(item.width * 0.5, item.height * 0.5)
          ..lineTo(-item.width * 0.5, item.height * 0.5)
          ..close();
        canvas.drawPath(p, item.filled ? fillPaint : strokePaint);

      case ShapeType.star:
        final p = _starPath(item.width * 0.5, item.width * 0.22, 5);
        canvas.drawPath(p, item.filled ? fillPaint : strokePaint);

      case ShapeType.heart:
        final p = _heartPath(item.width, item.height);
        canvas.drawPath(p, item.filled ? fillPaint : strokePaint);

      case ShapeType.polygon:
        final p = _polygonPath(math.min(item.width, item.height) * 0.5, 6);
        canvas.drawPath(p, item.filled ? fillPaint : strokePaint);

      case ShapeType.line:
        canvas.drawLine(
          Offset(-item.width * 0.5, 0),
          Offset(item.width * 0.5, 0),
          strokePaint..strokeWidth = math.max(6, item.strokeWidth),
        );

      case ShapeType.dottedLine:
        final dashPaint = strokePaint..strokeWidth = math.max(6, item.strokeWidth);
        final startX = -item.width * 0.5;
        final endX = item.width * 0.5;
        const dash = 14.0;
        const gap = 12.0;
        double x = startX;
        while (x < endX) {
          canvas.drawLine(
            Offset(x, 0),
            Offset(math.min(x + dash, endX), 0),
            dashPaint,
          );
          x += dash + gap;
        }

      case ShapeType.arrow:
        final w = item.width * 0.5;
        final h = item.height * 0.28;
        final p = Path()
          ..moveTo(-w, -h * 0.45)
          ..lineTo(w * 0.25, -h * 0.45)
          ..lineTo(w * 0.25, -h)
          ..lineTo(w, 0)
          ..lineTo(w * 0.25, h)
          ..lineTo(w * 0.25, h * 0.45)
          ..lineTo(-w, h * 0.45)
          ..close();
        canvas.drawPath(p, item.filled ? fillPaint : strokePaint);
    }

    if (selected) {
      final selPaint = Paint()
        ..color = const Color(0xFF4ECDC4)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.5;
      canvas.drawRRect(
        RRect.fromRectAndRadius(rect.inflate(10), const Radius.circular(14)),
        selPaint,
      );
    }

    canvas.restore();
  }

  static Path _starPath(double outerR, double innerR, int points) {
    final path = Path();
    for (int i = 0; i < points * 2; i++) {
      final r = i.isEven ? outerR : innerR;
      final a = -math.pi / 2 + i * math.pi / points;
      final x = math.cos(a) * r;
      final y = math.sin(a) * r;
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }
    path.close();
    return path;
  }

  static Path _polygonPath(double r, int sides) {
    final path = Path();
    for (int i = 0; i < sides; i++) {
      final a = -math.pi / 2 + (i * 2 * math.pi / sides);
      final x = math.cos(a) * r;
      final y = math.sin(a) * r;
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }
    path.close();
    return path;
  }

  static Path _heartPath(double w, double h) {
    final p = Path();
    p.moveTo(0, h * 0.42);
    p.cubicTo(-w * 0.62, h * 0.04, -w * 0.56, -h * 0.52, 0, -h * 0.16);
    p.cubicTo(w * 0.56, -h * 0.52, w * 0.62, h * 0.04, 0, h * 0.42);
    p.close();
    return p;
  }

  static String labelFor(ShapeType type) => switch (type) {
        ShapeType.circle => 'Circle',
        ShapeType.rectangle => 'Rect',
        ShapeType.square => 'Square',
        ShapeType.triangle => 'Triangle',
        ShapeType.star => 'Star',
        ShapeType.heart => 'Heart',
        ShapeType.oval => 'Oval',
        ShapeType.polygon => 'Hexagon',
        ShapeType.line => 'Line',
        ShapeType.dottedLine => 'Dotted',
        ShapeType.arrow => 'Arrow',
      };
}
