import 'dart:async';
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:uuid/uuid.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/services/export_service.dart';
import '../../../shared/models/artwork_model.dart';
import '../../../shared/models/canvas_models.dart';
import '../../../shared/providers/app_providers.dart';
import '../../brush_engine/presentation/brush_renderer.dart';
import '../../coloring_book/data/coloring_catalog.dart';
import '../../coloring_book/presentation/coloring_illustration_painter.dart';
import '../../drawing_studio/presentation/shape_renderer.dart';
import '../../flood_fill/data/flood_fill_engine.dart';
import '../../flood_fill/domain/flood_fill_models.dart';
import '../../stickers/data/sticker_catalog.dart';

const _uuid = Uuid();

class GalleryController extends Notifier<List<ArtworkMetadata>> {
  @override
  List<ArtworkMetadata> build() {
    return ref.watch(artworkRepositoryProvider).listAll();
  }

  void refresh() {
    state = ref.read(artworkRepositoryProvider).listAll();
  }

  Future<void> rename(String id, String newTitle) async {
    await ref.read(artworkRepositoryProvider).rename(id, newTitle);
    refresh();
  }

  Future<void> duplicate(String id) async {
    await ref.read(artworkRepositoryProvider).duplicate(id, _uuid.v4());
    refresh();
  }

  Future<void> delete(String id) async {
    await ref.read(artworkRepositoryProvider).delete(id);
    refresh();
  }

  /// Loads high-resolution PNG bytes for exporting/saving an artwork item,
  /// rendering full 1024x1024 offscreen from the saved vector/fill document
  /// so exported images are always crisp HD even if only a small thumbnail exists.
  Future<Uint8List?> loadExportPngBytes(ArtworkMetadata meta) async {
    final doc = await ref.read(artworkRepositoryProvider).loadDocument(meta.id);
    if (doc != null) {
      final rendered = await _renderDocumentToHdPng(doc);
      if (rendered != null) return rendered;
    }

    final path = meta.previewPath ?? meta.thumbnailPath;
    if (path == null) return null;
    final file = File(path);
    if (!await file.exists()) return null;
    return file.readAsBytes();
  }

  Future<Uint8List?> _renderDocumentToHdPng(CanvasDocument doc) async {
    try {
      final outW = doc.width.round();
      final outH = doc.height.round();

      ui.Image? fillImg;
      if (doc.fills.isNotEmpty) {
        const fw = AppConstants.fillBufferWidth;
        const fh = AppConstants.fillBufferHeight;

        final outlineRecorder = ui.PictureRecorder();
        final outlineCanvas = Canvas(
          outlineRecorder,
          Rect.fromLTWH(0, 0, fw.toDouble(), fh.toDouble()),
        );
        outlineCanvas.drawRect(
          Rect.fromLTWH(0, 0, fw.toDouble(), fh.toDouble()),
          Paint()..color = Colors.white,
        );
        if (doc.strokes.isNotEmpty || doc.shapes.isNotEmpty) {
          outlineCanvas.save();
          outlineCanvas.scale(fw / doc.width, fh / doc.height);
          final p = Paint()
            ..color = Colors.black
            ..style = PaintingStyle.stroke
            ..strokeCap = StrokeCap.round
            ..strokeJoin = StrokeJoin.round;
          for (final s in doc.strokes) {
            if (s.isEraser || s.points.isEmpty) continue;
            p.strokeWidth = s.size;
            outlineCanvas.drawPath(BrushRenderer.buildSmoothPath(s.points), p);
          }
          for (final sh in doc.shapes) {
            ShapeRenderer.drawShape(
                outlineCanvas, sh.copyWith(colorValue: 0xFF000000));
          }
          outlineCanvas.restore();
        }
        if (doc.coloringPageId != null) {
          final page = ColoringCatalog.findPageById(doc.coloringPageId);
          if (page != null) {
            ColoringIllustrationPainter(
              motif: page.motif,
              fillWhiteBackground: false,
            ).paint(outlineCanvas, Size(fw.toDouble(), fh.toDouble()));
          }
        }
        final outlinePic = outlineRecorder.endRecording();
        final outlineImg = await outlinePic.toImage(fw, fh);
        final outlineBytes =
            await outlineImg.toByteData(format: ui.ImageByteFormat.rawRgba);
        outlineImg.dispose();
        outlinePic.dispose();

        final outlineRgba =
            outlineBytes?.buffer.asUint8List() ?? Uint8List(fw * fh * 4);
        var fillBuffer = Uint8List(fw * fh * 4);
        for (final rec in doc.fills) {
          final res = FloodFillEngine.performFloodFill(
            FloodFillTask(
              outlineRgba: outlineRgba,
              fillLayerRgba: fillBuffer,
              width: fw,
              height: fh,
              startX: (rec.normalizedX * (fw - 1)).round(),
              startY: (rec.normalizedY * (fh - 1)).round(),
              colorValue: rec.colorValue,
              secondaryColorValue: rec.secondaryColorValue,
              patternType: rec.patternType,
              tolerance: rec.tolerance,
            ),
          );
          fillBuffer = res.updatedFillRgba;
        }
        final completer = Completer<ui.Image>();
        ui.decodeImageFromPixels(
          fillBuffer,
          fw,
          fh,
          ui.PixelFormat.rgba8888,
          completer.complete,
        );
        fillImg = await completer.future;
      }

      final recorder = ui.PictureRecorder();
      final canvas = Canvas(
        recorder,
        Rect.fromLTWH(0, 0, outW.toDouble(), outH.toDouble()),
      );
      final size = Size(outW.toDouble(), outH.toDouble());

      final bg = doc.backgroundColor;
      if (bg.a > 0) {
        canvas.drawRect(Offset.zero & size, Paint()..color = bg);
      }

      if (fillImg != null) {
        canvas.drawImageRect(
          fillImg,
          Rect.fromLTWH(
              0, 0, fillImg.width.toDouble(), fillImg.height.toDouble()),
          Offset.zero & size,
          Paint()..filterQuality = FilterQuality.medium,
        );
      }

      if (doc.strokes.isNotEmpty) {
        final hasEraser = doc.strokes.any((s) => s.isEraser);
        if (hasEraser) {
          canvas.saveLayer(Offset.zero & size, Paint());
        }
        for (final s in doc.strokes) {
          BrushRenderer.drawStroke(canvas, s);
        }
        if (hasEraser) canvas.restore();
      }

      for (final sh in doc.shapes) {
        ShapeRenderer.drawShape(canvas, sh);
      }

      for (final st in doc.stickers) {
        final def = StickerCatalog.findById(st.stickerId);
        if (def == null) continue;
        canvas.save();
        canvas.translate(st.cx, st.cy);
        if (st.rotation != 0) canvas.rotate(st.rotation);
        canvas.scale(
            st.flipX ? -st.scale : st.scale, st.flipY ? -st.scale : st.scale);
        final tp = TextPainter(
          text: TextSpan(
              text: def.glyph, style: const TextStyle(fontSize: 120)),
          textDirection: TextDirection.ltr,
        )..layout();
        tp.paint(canvas, Offset(-tp.width / 2, -tp.height / 2));
        canvas.restore();
      }

      for (final txt in doc.texts) {
        canvas.save();
        canvas.translate(txt.cx, txt.cy);
        if (txt.rotation != 0) canvas.rotate(txt.rotation);
        final tp = TextPainter(
          text: TextSpan(
            text: txt.text,
            style: TextStyle(
              color: txt.color,
              fontSize: txt.fontSize,
              fontWeight: txt.isBold ? FontWeight.w900 : FontWeight.w500,
              fontStyle: txt.isItalic ? FontStyle.italic : FontStyle.normal,
            ),
          ),
          textAlign: TextAlign.center,
          textDirection: TextDirection.ltr,
        )..layout();
        tp.paint(canvas, Offset(-tp.width / 2, -tp.height / 2));
        canvas.restore();
      }

      if (doc.coloringPageId != null) {
        final page = ColoringCatalog.findPageById(doc.coloringPageId);
        if (page != null) {
          ColoringIllustrationPainter(
            motif: page.motif,
            fillWhiteBackground: false,
          ).paint(canvas, size);
        }
      }

      final pic = recorder.endRecording();
      final outImg = await pic.toImage(outW, outH);
      final pngData = await outImg.toByteData(format: ui.ImageByteFormat.png);
      outImg.dispose();
      pic.dispose();
      fillImg?.dispose();
      return pngData?.buffer.asUint8List();
    } catch (_) {
      return null;
    }
  }

  Future<void> exportAndShare(ArtworkMetadata meta, ExportFormat format) async {
    final bytes = await loadExportPngBytes(meta);
    if (bytes == null) return;
    final exportSvc = ref.read(exportServiceProvider);
    final exported = await exportSvc.exportBytes(
      pngBytes: bytes,
      title: meta.title,
      format: format,
    );
    final mime = switch (format) {
      ExportFormat.png => 'image/png',
      ExportFormat.jpeg => 'image/jpeg',
      ExportFormat.pdf => 'application/pdf',
    };
    await exportSvc.shareFile(
      exported,
      title: meta.title,
      mimeType: mime,
    );
  }
}

final galleryControllerProvider =
    NotifierProvider<GalleryController, List<ArtworkMetadata>>(
  GalleryController.new,
);
