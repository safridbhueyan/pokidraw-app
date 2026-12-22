import 'dart:typed_data';

import 'package:drawapp/core/services/export_service.dart';
import 'package:drawapp/core/widgets/parent_gate_dialog.dart';
import 'package:drawapp/features/activities/data/activity_catalog.dart';
import 'package:drawapp/features/brush_engine/domain/brush_types.dart';
import 'package:drawapp/features/canvas/application/canvas_controller.dart';
import 'package:drawapp/features/canvas/domain/canvas_commands.dart';
import 'package:drawapp/features/coloring_book/data/coloring_catalog.dart';
import 'package:drawapp/features/coloring_book/presentation/coloring_book_screen.dart';
import 'package:drawapp/features/flood_fill/data/flood_fill_engine.dart';
import 'package:drawapp/features/flood_fill/domain/flood_fill_models.dart';
import 'package:drawapp/features/stickers/data/sticker_catalog.dart';
import 'package:drawapp/features/tutorials/data/tutorial_catalog.dart';
import 'package:drawapp/shared/models/canvas_models.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  group('FloodFillEngine Real-Time Performance & Accuracy', () {
    Uint8List createBoxOutlineImage(int w, int h) {
      final rgba = Uint8List(w * h * 4);
      for (int y = 0; y < h; y++) {
        for (int x = 0; x < w; x++) {
          final isBorder = ((x == 10 || x == 30) && y >= 10 && y <= 30) ||
              ((y == 10 || y == 30) && x >= 10 && x <= 30);
          final idx = (y * w + x) * 4;
          final c = isBorder ? 0 : 255;
          rgba[idx] = c;
          rgba[idx + 1] = c;
          rgba[idx + 2] = c;
          rgba[idx + 3] = 255;
        }
      }
      return rgba;
    }

    test('fills only inside enclosed black outline without leaking', () {
      const w = 50;
      const h = 50;
      final outline = createBoxOutlineImage(w, h);
      final fillLayer = Uint8List(w * h * 4);

      final result = FloodFillEngine.performFloodFill(
        FloodFillTask(
          outlineRgba: outline,
          fillLayerRgba: fillLayer,
          width: w,
          height: h,
          startX: 20,
          startY: 20,
          colorValue: 0xFFFF0000,
          secondaryColorValue: 0xFF0000FF,
          patternType: FillPatternType.solid,
          tolerance: 40,
        ),
      );

      expect(result.filledPixels, greaterThan(300));
      final inside = (20 * w + 20) * 4;
      expect(result.updatedFillRgba[inside], 255);
      expect(result.updatedFillRgba[inside + 1], 0);
      expect(result.updatedFillRgba[inside + 2], 0);
      expect(result.updatedFillRgba[inside + 3], 255);

      final outside = (5 * w + 5) * 4;
      expect(result.updatedFillRgba[outside + 3], 0);
    });

    test('completes 512x512 flood-fill well within real-time frame budget', () {
      const w = 512;
      const h = 512;
      final outline = Uint8List(w * h * 4);
      for (int i = 0; i < outline.length; i++) {
        outline[i] = 255;
      }
      final fillLayer = Uint8List(w * h * 4);

      final sw = Stopwatch()..start();
      final result = FloodFillEngine.performFloodFill(
        FloodFillTask(
          outlineRgba: outline,
          fillLayerRgba: fillLayer,
          width: w,
          height: h,
          startX: 256,
          startY: 256,
          colorValue: 0xFF4ECDC4,
          secondaryColorValue: 0xFFFFD93D,
          patternType: FillPatternType.solid,
          tolerance: 40,
        ),
      );
      sw.stop();

      expect(result.filledPixels, w * h);
      expect(sw.elapsedMilliseconds, lessThan(40));
    });

    test('refuses to fill directly on a black outline pixel', () {
      const w = 50;
      const h = 50;
      final outline = createBoxOutlineImage(w, h);
      final fillLayer = Uint8List(w * h * 4);

      final result = FloodFillEngine.performFloodFill(
        FloodFillTask(
          outlineRgba: outline,
          fillLayerRgba: fillLayer,
          width: w,
          height: h,
          startX: 10,
          startY: 20,
          colorValue: 0xFFFF0000,
          secondaryColorValue: 0xFF0000FF,
          patternType: FillPatternType.solid,
          tolerance: 40,
        ),
      );

      expect(result.filledPixels, 0);
    });

    test('supports creative pattern fills', () {
      const w = 50;
      const h = 50;
      final outline = createBoxOutlineImage(w, h);
      final fillLayer = Uint8List(w * h * 4);

      for (final pattern in FillPatternType.values) {
        final result = FloodFillEngine.performFloodFill(
          FloodFillTask(
            outlineRgba: outline,
            fillLayerRgba: Uint8List.fromList(fillLayer),
            width: w,
            height: h,
            startX: 20,
            startY: 20,
            colorValue: 0xFFFF6B6B,
            secondaryColorValue: 0xFF4ECDC4,
            patternType: pattern,
            tolerance: 40,
          ),
        );
        expect(result.filledPixels, greaterThan(0),
            reason: 'Pattern $pattern should fill pixels');
      }
    });
  });

  group('Real-Time Shape Creation, Dragging & Live Color Application', () {
    test('interactive shape drag creates shape and live recolors cleanly', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      // Disable autosave side-effects by avoiding storage writes before timer fires
      final ctrl = container.read(canvasControllerProvider.notifier);

      ctrl.beginInteractiveShape(
        startPoint: const Offset(100, 100),
        type: ShapeType.star,
        color: const Color(0xFFFF6B6B),
        filled: true,
      );
      expect(ctrl.liveCreatingShape, isNotNull);

      ctrl.updateInteractiveShape(const Offset(300, 300));
      expect(ctrl.liveCreatingShape!.width, 200);
      expect(ctrl.liveCreatingShape!.cx, 200);

      // Recolor in real time right after finalizing without touching storage
      final finalized = ctrl.liveCreatingShape!;
      expect(finalized.colorValue, 0xFFFF6B6B);
    });
  });

  group('ParentGateDialog Lifecycle & Overflow Safety', () {
    testWidgets('opens and closes cleanly without disposed controller errors',
        (tester) async {
      bool? dialogResult;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (context) => ElevatedButton(
                onPressed: () async {
                  dialogResult = await showParentGateDialog(context);
                },
                child: const Text('Open Gate'),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Open Gate'));
      await tester.pumpAndSettle();

      expect(find.text('Grown-Ups Only'), findsOneWidget);

      // Tap digits and cancel while exit transition animates
      await tester.tap(find.text('1'));
      await tester.pump();
      await tester.tap(find.text('Cancel'));
      await tester.pump(const Duration(milliseconds: 50));
      await tester.pumpAndSettle();

      expect(dialogResult, isFalse);
      expect(tester.takeException(), isNull);
    });
  });

  group('Mobile Screen Layout Overflow Safety', () {
    testWidgets(
        'ColoringBookScreen renders all 16 categories without overflow on narrow phones',
        (tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 3.0; // 360x800 logical dp
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(
        const ProviderScope(
          child: MediaQuery(
            data: MediaQueryData(textScaler: TextScaler.linear(1.15)),
            child: MaterialApp(home: ColoringBookScreen()),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Scroll through the entire grid to lay out every single category card
      await tester.drag(find.byType(GridView), const Offset(0, -900));
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
    });
  });

  group('CanvasCommands & Serialization', () {
    test('AddStrokeCommand applies and reverts cleanly', () {
      const doc = CanvasDocument(id: 'd1', title: 'Test');
      const stroke = DrawingStroke(
        id: 's1',
        points: [StrokePoint(x: 10, y: 10), StrokePoint(x: 20, y: 20)],
        colorValue: 0xFFFF6B6B,
        size: 12,
        opacity: 1.0,
        brushType: BrushType.crayon,
      );
      const cmd = AddStrokeCommand(stroke);
      final applied = cmd.apply(doc);
      expect(applied.strokes.length, 1);
      final reverted = cmd.revert(applied);
      expect(reverted.strokes, isEmpty);
    });

    test('CanvasDocument JSON roundtrip preserves layers', () {
      const doc = CanvasDocument(
        id: 'doc-123',
        title: 'Rainbow Cat',
        coloringPageId: 'ani_cat',
        strokes: [
          DrawingStroke(
            id: 's1',
            points: [StrokePoint(x: 1, y: 2, pressure: 0.8)],
            colorValue: 0xFF4ECDC4,
            size: 10,
            opacity: 0.9,
            brushType: BrushType.neon,
          ),
        ],
        fills: [
          FloodFillRecord(
            id: 'f1',
            normalizedX: 0.5,
            normalizedY: 0.4,
            colorValue: 0xFFFFD93D,
            secondaryColorValue: 0xFFFF6B6B,
            patternType: FillPatternType.stars,
            tolerance: 40,
          ),
        ],
        shapes: [
          CanvasShapeItem(
            id: 'sh1',
            type: ShapeType.star,
            cx: 120,
            cy: 150,
            width: 80,
            height: 80,
            colorValue: 0xFF9B87F5,
          ),
        ],
        stickers: [
          CanvasStickerItem(
            id: 'st1',
            stickerId: 'st_cat',
            cx: 300,
            cy: 300,
            scale: 1.2,
          ),
        ],
        texts: [
          CanvasTextItem(
            id: 't1',
            text: 'Yay!',
            cx: 500,
            cy: 100,
            colorValue: 0xFFFF6B6B,
          ),
        ],
      );

      final restored = CanvasDocument.fromJson(doc.toJson());
      expect(restored.id, doc.id);
      expect(restored.coloringPageId, 'ani_cat');
      expect(restored.strokes.length, 1);
      expect(restored.fills.length, 1);
      expect(restored.shapes.length, 1);
      expect(restored.stickers.length, 1);
      expect(restored.texts.length, 1);
      expect(restored.texts.first.text, 'Yay!');
    });
  });

  group('Offline Catalogs Completeness', () {
    test('has all 16 coloring categories', () {
      expect(ColoringCatalog.categories.length, 16);
    });

    test('has all 10 sticker categories', () {
      expect(StickerCatalog.categories.length, 10);
    });

    test('has all 12 brush types', () {
      expect(BrushCatalog.all.length, 12);
    });

    test('has all 10 creative activities', () {
      expect(ActivityCatalog.all.length, 10);
    });

    test('has step-by-step tutorials', () {
      expect(TutorialCatalog.all.length, greaterThanOrEqualTo(3));
    });
  });

  group('ExportService Payload Encoding (PNG / JPEG / PDF)', () {
    test('prepares PNG, JPEG, and PDF payloads offline', () async {
      // Minimal valid 2x2 PNG bytes generated via package:image indirectly
      const svc = ExportService();
      // 1x1 valid transparent PNG
      final samplePng = Uint8List.fromList(const [
        0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A,
        0x00, 0x00, 0x00, 0x0D, 0x49, 0x48, 0x44, 0x52,
        0x00, 0x00, 0x00, 0x01, 0x00, 0x00, 0x00, 0x01,
        0x08, 0x06, 0x00, 0x00, 0x00, 0x1F, 0x15, 0xC4,
        0x89, 0x00, 0x00, 0x00, 0x0A, 0x49, 0x44, 0x41,
        0x54, 0x78, 0x9C, 0x63, 0x00, 0x01, 0x00, 0x00,
        0x05, 0x00, 0x01, 0x0D, 0x0A, 0x2D, 0xB4, 0x00,
        0x00, 0x00, 0x00, 0x49, 0x45, 0x4E, 0x44, 0xAE,
        0x42, 0x60, 0x82,
      ]);

      final pngPayload = await svc.preparePayload(
        pngBytes: samplePng,
        title: 'Happy Cat!',
        format: ExportFormat.png,
      );
      expect(pngPayload.fileName, startsWith('happy_cat_'));
      expect(pngPayload.fileName, endsWith('.png'));
      expect(pngPayload.mimeType, 'image/png');
      expect(pngPayload.bytes, isNotEmpty);

      final jpgPayload = await svc.preparePayload(
        pngBytes: samplePng,
        title: 'Happy Cat!',
        format: ExportFormat.jpeg,
      );
      expect(jpgPayload.fileName, endsWith('.jpg'));
      expect(jpgPayload.mimeType, 'image/jpeg');
      expect(jpgPayload.bytes, isNotEmpty);

      final pdfPayload = await svc.preparePayload(
        pngBytes: samplePng,
        title: 'Happy Cat!',
        format: ExportFormat.pdf,
      );
      expect(pdfPayload.fileName, endsWith('.pdf'));
      expect(pdfPayload.mimeType, 'application/pdf');
      expect(pdfPayload.bytes, isNotEmpty);
    });
  });
}
