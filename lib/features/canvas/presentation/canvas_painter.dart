import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../shared/models/canvas_models.dart';
import '../../brush_engine/presentation/brush_renderer.dart';
import '../../coloring_book/data/coloring_catalog.dart';
import '../../coloring_book/presentation/coloring_illustration_painter.dart';
import '../../drawing_studio/presentation/shape_renderer.dart';
import '../../stickers/data/sticker_catalog.dart';
import '../../tutorials/data/tutorial_catalog.dart';
import '../application/canvas_controller.dart';

/// Multi-layer high-performance CustomPainter for the Little Artist canvas.
///
/// Reads live in-progress strokes, interactively stretched shapes, live-dragged
/// items, and decoded flood-fill images directly from [controller] on repaint
/// ticks so 120 FPS touch interactions never rebuild the Flutter widget tree.
class LittleArtistCanvasPainter extends CustomPainter {
  LittleArtistCanvasPainter({
    required this.controller,
    required this.document,
    this.selectedStickerId,
    this.selectedShapeId,
    this.selectedTextId,
    this.guideType = CanvasGuideType.none,
    this.tutorialOverlayId,
    this.tutorialStepIndex = 0,
    this.fillRevision = 0,
    super.repaint,
  });

  final CanvasController controller;
  final CanvasDocument document;
  final String? selectedStickerId;
  final String? selectedShapeId;
  final String? selectedTextId;
  final CanvasGuideType guideType;
  final String? tutorialOverlayId;
  final int tutorialStepIndex;
  final int fillRevision;

  @override
  void paint(Canvas canvas, Size size) {
    final sx = size.width / document.width;
    final sy = size.height / document.height;
    final liveStroke = controller.liveStrokeNotifier.value;
    final fillImg = controller.fillLayerImage;
    final creatingShape = controller.liveCreatingShape;
    final dragShape = controller.liveDragShape;
    final dragSticker = controller.liveDragSticker;
    final dragText = controller.liveDragText;

    canvas.save();
    canvas.clipRect(Offset.zero & size);

    // 1. Background
    final bg = document.backgroundColor;
    if (bg.a == 0) {
      _drawTransparencyGrid(canvas, size);
    } else {
      canvas.drawRect(Offset.zero & size, Paint()..color = bg);
    }

    // 2. Flood-fill raster layer
    if (fillImg != null) {
      canvas.drawImageRect(
        fillImg,
        Rect.fromLTWH(0, 0, fillImg.width.toDouble(), fillImg.height.toDouble()),
        Offset.zero & size,
        Paint()..filterQuality = FilterQuality.medium,
      );
    }

    // Transform into logical canvas coordinates (default 1024x1024)
    canvas.save();
    canvas.scale(sx, sy);

    // 3. Vector strokes (isolated layer so BlendMode.clear eraser works cleanly)
    if (document.strokes.isNotEmpty || liveStroke != null) {
      final hasEraser = (liveStroke?.isEraser ?? false) ||
          document.strokes.any((s) => s.isEraser);
      if (hasEraser) {
        canvas.saveLayer(
          Rect.fromLTWH(0, 0, document.width, document.height),
          Paint(),
        );
      }
      for (final stroke in document.strokes) {
        BrushRenderer.drawStroke(canvas, stroke);
      }
      if (liveStroke != null) {
        BrushRenderer.drawStroke(canvas, liveStroke);
      }
      if (hasEraser) {
        canvas.restore();
      }
    }

    // 4. Shapes (with live 120 FPS drag override + live interactive creation preview)
    for (final shape in document.shapes) {
      final effective =
          (dragShape != null && dragShape.id == shape.id) ? dragShape : shape;
      ShapeRenderer.drawShape(
        canvas,
        effective,
        selected: effective.id == selectedShapeId,
      );
    }
    if (creatingShape != null) {
      ShapeRenderer.drawShape(canvas, creatingShape, selected: true);
    }

    // 5. Stickers (with live 120 FPS drag override)
    for (final st in document.stickers) {
      final effective =
          (dragSticker != null && dragSticker.id == st.id) ? dragSticker : st;
      _drawSticker(canvas, effective,
          selected: effective.id == selectedStickerId);
    }

    // 6. Text items (with live 120 FPS drag override)
    for (final txt in document.texts) {
      final effective =
          (dragText != null && dragText.id == txt.id) ? dragText : txt;
      _drawText(canvas, effective, selected: effective.id == selectedTextId);
    }

    canvas.restore();

    // 7. Coloring book crisp black outline layer (stroke-only so fills show through!)
    if (document.coloringPageId != null) {
      final page = ColoringCatalog.findPageById(document.coloringPageId);
      if (page != null) {
        ColoringIllustrationPainter(
          motif: page.motif,
          fillWhiteBackground: false,
        ).paint(canvas, size);
      }
    }

    // 8. Tutorial step guide
    if (tutorialOverlayId != null) {
      final tutorial = TutorialCatalog.findById(tutorialOverlayId!);
      if (tutorial != null) {
        _drawTutorialGuide(canvas, size, tutorial.id, tutorialStepIndex);
      }
    }

    // 9. Optional grid / dots / symmetry guides
    if (guideType != CanvasGuideType.none) {
      _drawGuides(canvas, size, guideType);
    }

    canvas.restore();
  }

  void _drawTransparencyGrid(Canvas canvas, Size size) {
    const cell = 18.0;
    final light = Paint()..color = const Color(0xFFFFFFFF);
    final gray = Paint()..color = const Color(0xFFEAECEF);
    for (double y = 0; y < size.height; y += cell) {
      for (double x = 0; x < size.width; x += cell) {
        final even = ((x ~/ cell) + (y ~/ cell)) % 2 == 0;
        canvas.drawRect(Rect.fromLTWH(x, y, cell, cell), even ? light : gray);
      }
    }
  }

  void _drawSticker(Canvas canvas, CanvasStickerItem item,
      {required bool selected}) {
    final def = StickerCatalog.findById(item.stickerId);
    if (def == null) return;

    canvas.save();
    canvas.translate(item.cx, item.cy);
    if (item.rotation != 0) canvas.rotate(item.rotation);
    final sx = item.flipX ? -item.scale : item.scale;
    final sy = item.flipY ? -item.scale : item.scale;
    canvas.scale(sx, sy);

    final painter = TextPainter(
      text: TextSpan(
        text: def.glyph,
        style: const TextStyle(fontSize: 120),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    painter.paint(canvas, Offset(-painter.width / 2, -painter.height / 2));

    if (selected) {
      final rect = Rect.fromCenter(
        center: Offset.zero,
        width: painter.width + 20,
        height: painter.height + 20,
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(rect, const Radius.circular(18)),
        Paint()
          ..color = const Color(0xFF4ECDC4)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 4 / math.max(0.5, item.scale),
      );
    }

    canvas.restore();
  }

  void _drawText(Canvas canvas, CanvasTextItem item, {required bool selected}) {
    canvas.save();
    canvas.translate(item.cx, item.cy);
    if (item.rotation != 0) canvas.rotate(item.rotation);

    final style = TextStyle(
      color: item.color,
      fontSize: item.fontSize,
      fontWeight: item.isBold ? FontWeight.w900 : FontWeight.w500,
      fontStyle: item.isItalic ? FontStyle.italic : FontStyle.normal,
      letterSpacing: item.fontFamily == 'Playful' ? 1.5 : 0.2,
    );

    final painter = TextPainter(
      text: TextSpan(text: item.text, style: style),
      textAlign: TextAlign.center,
      textDirection: TextDirection.ltr,
    )..layout();

    painter.paint(canvas, Offset(-painter.width / 2, -painter.height / 2));

    if (selected) {
      final rect = Rect.fromCenter(
        center: Offset.zero,
        width: painter.width + 28,
        height: painter.height + 20,
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(rect, const Radius.circular(16)),
        Paint()
          ..color = const Color(0xFF9B87F5)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 4,
      );
    }

    canvas.restore();
  }

  void _drawGuides(Canvas canvas, Size size, CanvasGuideType type) {
    final paint = Paint()
      ..color = const Color(0xFF9B87F5).withValues(alpha: 0.22)
      ..strokeWidth = 1.2;

    switch (type) {
      case CanvasGuideType.none:
        return;
      case CanvasGuideType.grid:
        const step = 42.0;
        for (double x = step; x < size.width; x += step) {
          canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
        }
        for (double y = step; y < size.height; y += step) {
          canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
        }
      case CanvasGuideType.dots:
        final dotPaint = Paint()
          ..color = const Color(0xFF9B87F5).withValues(alpha: 0.35);
        const step = 38.0;
        for (double y = step; y < size.height; y += step) {
          for (double x = step; x < size.width; x += step) {
            canvas.drawCircle(Offset(x, y), 2.0, dotPaint);
          }
        }
      case CanvasGuideType.symmetryVertical:
        final mid = size.width * 0.5;
        final symPaint = Paint()
          ..color = const Color(0xFFFF6B6B).withValues(alpha: 0.5)
          ..strokeWidth = 2.0;
        for (double y = 0; y < size.height; y += 18) {
          canvas.drawLine(
              Offset(mid, y), Offset(mid, math.min(y + 10, size.height)), symPaint);
        }
    }
  }

  void _drawTutorialGuide(
      Canvas canvas, Size size, String tutorialId, int stepIndex) {
    final s = math.min(size.width, size.height);
    final ox = (size.width - s) * 0.5;
    final oy = (size.height - s) * 0.5;
    canvas.save();
    canvas.translate(ox, oy);

    final guide = Paint()
      ..color = const Color(0xFF9B87F5).withValues(alpha: 0.45)
      ..style = PaintingStyle.stroke
      ..strokeWidth = math.max(3, s * 0.012)
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    if (tutorialId == 'tut_cat') {
      if (stepIndex >= 0) {
        canvas.drawCircle(Offset(s * 0.5, s * 0.42), s * 0.22, guide);
      }
      if (stepIndex >= 1) {
        canvas.drawPath(
          Path()
            ..moveTo(s * 0.32, s * 0.29)
            ..lineTo(s * 0.28, s * 0.14)
            ..lineTo(s * 0.43, s * 0.22),
          guide,
        );
        canvas.drawPath(
          Path()
            ..moveTo(s * 0.68, s * 0.29)
            ..lineTo(s * 0.72, s * 0.14)
            ..lineTo(s * 0.57, s * 0.22),
          guide,
        );
      }
      if (stepIndex >= 2) {
        canvas.drawCircle(Offset(s * 0.42, s * 0.40), s * 0.032, guide);
        canvas.drawCircle(Offset(s * 0.58, s * 0.40), s * 0.032, guide);
      }
      if (stepIndex >= 3) {
        canvas.drawCircle(Offset(s * 0.50, s * 0.48), s * 0.022, guide);
        canvas.drawPath(
          Path()
            ..moveTo(s * 0.50, s * 0.50)
            ..quadraticBezierTo(s * 0.45, s * 0.55, s * 0.41, s * 0.52)
            ..moveTo(s * 0.50, s * 0.50)
            ..quadraticBezierTo(s * 0.55, s * 0.55, s * 0.59, s * 0.52),
          guide,
        );
      }
      if (stepIndex >= 4) {
        canvas.drawOval(
          Rect.fromCenter(
              center: Offset(s * 0.50, s * 0.74),
              width: s * 0.36,
              height: s * 0.30),
          guide,
        );
      }
    } else if (tutorialId == 'tut_flower') {
      if (stepIndex >= 0) {
        canvas.drawCircle(Offset(s * 0.5, s * 0.38), s * 0.11, guide);
      }
      if (stepIndex >= 1) {
        for (int i = 0; i < 6; i++) {
          final a = i * math.pi / 3;
          canvas.drawCircle(
            Offset(s * 0.5 + math.cos(a) * s * 0.18,
                s * 0.38 + math.sin(a) * s * 0.18),
            s * 0.09,
            guide,
          );
        }
      }
      if (stepIndex >= 2) {
        canvas.drawLine(Offset(s * 0.5, s * 0.50), Offset(s * 0.5, s * 0.86), guide);
      }
      if (stepIndex >= 3) {
        canvas.drawOval(
          Rect.fromCenter(
              center: Offset(s * 0.36, s * 0.70),
              width: s * 0.22,
              height: s * 0.10),
          guide,
        );
        canvas.drawOval(
          Rect.fromCenter(
              center: Offset(s * 0.64, s * 0.68),
              width: s * 0.22,
              height: s * 0.10),
          guide,
        );
      }
    } else if (tutorialId == 'tut_house') {
      if (stepIndex >= 0) {
        canvas.drawRect(
            Rect.fromLTWH(s * 0.25, s * 0.48, s * 0.50, s * 0.36), guide);
      }
      if (stepIndex >= 1) {
        canvas.drawPath(
          Path()
            ..moveTo(s * 0.18, s * 0.48)
            ..lineTo(s * 0.50, s * 0.20)
            ..lineTo(s * 0.82, s * 0.48)
            ..close(),
          guide,
        );
      }
      if (stepIndex >= 2) {
        canvas.drawRect(
            Rect.fromLTWH(s * 0.43, s * 0.64, s * 0.14, s * 0.20), guide);
      }
      if (stepIndex >= 3) {
        canvas.drawRect(
            Rect.fromLTWH(s * 0.30, s * 0.56, s * 0.10, s * 0.10), guide);
        canvas.drawRect(
            Rect.fromLTWH(s * 0.60, s * 0.56, s * 0.10, s * 0.10), guide);
      }
    }

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant LittleArtistCanvasPainter oldDelegate) {
    return oldDelegate.document != document ||
        oldDelegate.fillRevision != fillRevision ||
        oldDelegate.selectedStickerId != selectedStickerId ||
        oldDelegate.selectedShapeId != selectedShapeId ||
        oldDelegate.selectedTextId != selectedTextId ||
        oldDelegate.guideType != guideType ||
        oldDelegate.tutorialOverlayId != tutorialOverlayId ||
        oldDelegate.tutorialStepIndex != tutorialStepIndex;
  }
}
