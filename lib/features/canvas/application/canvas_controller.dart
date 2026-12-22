import 'dart:async';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:uuid/uuid.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/services/export_service.dart';
import '../../../shared/models/canvas_models.dart';
import '../../../shared/providers/app_providers.dart';
import '../../brush_engine/presentation/brush_renderer.dart';
import '../../coloring_book/data/coloring_catalog.dart';
import '../../coloring_book/presentation/coloring_illustration_painter.dart';
import '../../drawing_studio/presentation/shape_renderer.dart';
import '../../flood_fill/data/flood_fill_engine.dart';
import '../../flood_fill/domain/flood_fill_models.dart';
import '../../settings/application/settings_controller.dart';
import '../domain/canvas_commands.dart';

const _uuid = Uuid();

/// Simple ChangeNotifier used exclusively to trigger 120 FPS CustomPainter
/// repaints without rebuilding any surrounding widgets or Riverpod providers.
class CanvasRepaintTicker extends ChangeNotifier {
  void markDirty() => notifyListeners();
}

/// Lightweight immutable snapshot of the canvas controller's state.
class CanvasState {
  const CanvasState({
    required this.document,
    this.canUndo = false,
    this.canRedo = false,
    this.lastSavedAt,
    this.selectedStickerId,
    this.selectedShapeId,
    this.selectedTextId,
    this.fillRevision = 0,
    this.tutorialOverlayId,
    this.tutorialStepIndex = 0,
    this.activityId,
  });

  final CanvasDocument document;
  final bool canUndo;
  final bool canRedo;
  final DateTime? lastSavedAt;
  final String? selectedStickerId;
  final String? selectedShapeId;
  final String? selectedTextId;
  final int fillRevision;
  final String? tutorialOverlayId;
  final int tutorialStepIndex;
  final String? activityId;

  bool get hasSelectedColorable =>
      selectedShapeId != null || selectedTextId != null;

  CanvasState copyWith({
    CanvasDocument? document,
    bool? canUndo,
    bool? canRedo,
    DateTime? lastSavedAt,
    String? selectedStickerId,
    String? selectedShapeId,
    String? selectedTextId,
    int? fillRevision,
    String? tutorialOverlayId,
    int? tutorialStepIndex,
    String? activityId,
    bool clearSelection = false,
  }) {
    return CanvasState(
      document: document ?? this.document,
      canUndo: canUndo ?? this.canUndo,
      canRedo: canRedo ?? this.canRedo,
      lastSavedAt: lastSavedAt ?? this.lastSavedAt,
      selectedStickerId:
          clearSelection ? null : (selectedStickerId ?? this.selectedStickerId),
      selectedShapeId:
          clearSelection ? null : (selectedShapeId ?? this.selectedShapeId),
      selectedTextId:
          clearSelection ? null : (selectedTextId ?? this.selectedTextId),
      fillRevision: fillRevision ?? this.fillRevision,
      tutorialOverlayId: tutorialOverlayId ?? this.tutorialOverlayId,
      tutorialStepIndex: tutorialStepIndex ?? this.tutorialStepIndex,
      activityId: activityId ?? this.activityId,
    );
  }
}

/// Manages the active drawing document, command-based undo/redo history,
/// zero-latency live stroke/shape/drag rendering, instant flood-fill,
/// and silent non-blocking autosave.
class CanvasController extends Notifier<CanvasState> {
  final List<CanvasCommand> _undoStack = [];
  final List<CanvasCommand> _redoStack = [];

  /// Active freehand stroke under the user's finger (repaints canvas only).
  final ValueNotifier<DrawingStroke?> liveStrokeNotifier = ValueNotifier(null);

  /// High-frequency repaint ticker for live shape drawing, item dragging,
  /// live color updates, and instant flood-fill image swaps.
  final CanvasRepaintTicker repaintTicker = CanvasRepaintTicker();

  /// Shape currently being drawn interactively by dragging on the canvas.
  CanvasShapeItem? liveCreatingShape;
  Offset? _shapeCreateOrigin;

  /// Live drag overrides so moving shapes/stickers/text runs at 120 FPS with
  /// zero Riverpod rebuilds and commits a single Undo command on pointer-up.
  CanvasShapeItem? liveDragShape;
  CanvasShapeItem? _dragShapeInitial;
  CanvasStickerItem? liveDragSticker;
  CanvasStickerItem? _dragStickerInitial;
  CanvasTextItem? liveDragText;
  CanvasTextItem? _dragTextInitial;
  Offset? _dragLastPoint;

  /// Current decoded raster fill layer for fast CustomPainter compositing.
  ui.Image? fillLayerImage;
  Uint8List? _fillLayerRgba;
  Uint8List? _outlineRgba;
  String? _cachedBarrierSignature;
  bool _fillBusy = false;
  int _lastGlideFillMs = 0;
  int _lastFillSeedPacked = -1;

  Timer? _autosaveTimer;
  GlobalKey? repaintBoundaryKey;

  @override
  CanvasState build() {
    ref.onDispose(() {
      _autosaveTimer?.cancel();
      liveStrokeNotifier.dispose();
      repaintTicker.dispose();
      fillLayerImage?.dispose();
    });

    return CanvasState(
      document: CanvasDocument(
        id: _uuid.v4(),
        title: 'My Drawing',
        updatedAt: DateTime.now(),
      ),
    );
  }

  /// Opens a brand-new blank drawing canvas.
  void newBlankCanvas({
    String title = 'My Drawing',
    int backgroundColorValue = 0xFFFFFFFF,
    String? tutorialOverlayId,
    int tutorialStepIndex = 0,
    String? activityId,
  }) {
    _clearHistory();
    _resetFillBuffers();
    state = CanvasState(
      document: CanvasDocument(
        id: _uuid.v4(),
        title: title,
        backgroundColorValue: backgroundColorValue,
        updatedAt: DateTime.now(),
      ),
      tutorialOverlayId: tutorialOverlayId,
      tutorialStepIndex: tutorialStepIndex,
      activityId: activityId,
    );
    unawaited(_ensureOutlineBuffer());
  }

  /// Opens a coloring book page instantaneously without blocking navigation.
  void openColoringPage(String pageId) {
    final page = ColoringCatalog.findPageById(pageId);
    _clearHistory();
    _resetFillBuffers();
    state = CanvasState(
      document: CanvasDocument(
        id: _uuid.v4(),
        title: page?.title ?? 'Coloring Page',
        coloringPageId: pageId,
        backgroundColorValue: 0xFFFFFFFF,
        updatedAt: DateTime.now(),
      ),
    );
    // Warm up the 512x512 outline buffer immediately in the background (~4ms).
    unawaited(_ensureOutlineBuffer());
  }

  /// Restores a previously saved document from local persistence.
  Future<void> loadSavedDocument(CanvasDocument doc) async {
    _clearHistory();
    _resetFillBuffers();
    state = CanvasState(
      document: doc,
      lastSavedAt: doc.updatedAt,
    );
    await _ensureOutlineBuffer();
    if (doc.fills.isNotEmpty) {
      await _rebuildFillLayerFromHistory();
    }
  }

  void setTutorialStep(int index) {
    state = state.copyWith(tutorialStepIndex: index);
  }

  void _clearHistory() {
    _undoStack.clear();
    _redoStack.clear();
    liveStrokeNotifier.value = null;
    liveCreatingShape = null;
    liveDragShape = null;
    liveDragSticker = null;
    liveDragText = null;
    _shapeCreateOrigin = null;
    _dragLastPoint = null;
  }

  void _resetFillBuffers() {
    fillLayerImage?.dispose();
    fillLayerImage = null;
    _fillLayerRgba = null;
    _outlineRgba = null;
    _cachedBarrierSignature = null;
    _lastFillSeedPacked = -1;
  }

  void _pushCommand(CanvasCommand command, {bool triggerSave = true}) {
    final updated = command.apply(state.document).copyWith(
          updatedAt: DateTime.now(),
        );
    _undoStack.add(command);
    if (_undoStack.length > AppConstants.maxUndoSteps) {
      _undoStack.removeAt(0);
    }
    _redoStack.clear();
    state = state.copyWith(
      document: updated,
      canUndo: _undoStack.isNotEmpty,
      canRedo: false,
    );
    if (triggerSave) _scheduleSilentAutosave();
  }

  // ---------------------------------------------------------------------------
  // Freehand Stroke Handling (120 FPS via ValueNotifier)
  // ---------------------------------------------------------------------------

  void beginStroke({
    required Offset canvasPoint,
    required Color color,
    required double size,
    required double opacity,
    required BrushType brushType,
    required bool isEraser,
    double pressure = 0.65,
  }) {
    liveStrokeNotifier.value = DrawingStroke(
      id: _uuid.v4(),
      points: [
        StrokePoint(x: canvasPoint.dx, y: canvasPoint.dy, pressure: pressure),
      ],
      colorValue: color.toARGB32(),
      size: size,
      opacity: opacity,
      brushType: brushType,
      isEraser: isEraser,
    );
  }

  void extendStroke(Offset canvasPoint, {double pressure = 0.65}) {
    final current = liveStrokeNotifier.value;
    if (current == null) return;
    final last = current.points.last;
    final dx = canvasPoint.dx - last.x;
    final dy = canvasPoint.dy - last.y;
    if (dx * dx + dy * dy < 3.0) return;

    final dist = math.sqrt(dx * dx + dy * dy);
    final simPressure = pressure > 0.01
        ? pressure
        : (1.0 - (dist / 45.0).clamp(0.0, 0.55)).clamp(0.35, 1.0);

    liveStrokeNotifier.value = current.copyWith(
      points: [
        ...current.points,
        StrokePoint(x: canvasPoint.dx, y: canvasPoint.dy, pressure: simPressure),
      ],
    );
  }

  void endStroke() {
    final finished = liveStrokeNotifier.value;
    liveStrokeNotifier.value = null;
    if (finished == null || finished.points.isEmpty) return;
    _pushCommand(AddStrokeCommand(finished));
  }

  // ---------------------------------------------------------------------------
  // Zero-Latency Real-Time Flood Fill (Tap + Glide-to-Fill!)
  // ---------------------------------------------------------------------------

  String _computeBarrierSignature(CanvasDocument doc) {
    return '${doc.coloringPageId ?? "blank"}_${doc.strokes.length}_${doc.shapes.length}';
  }

  Future<void> _ensureOutlineBuffer() async {
    const w = AppConstants.fillBufferWidth;
    const h = AppConstants.fillBufferHeight;
    final doc = state.document;
    final sig = _computeBarrierSignature(doc);
    if (_outlineRgba != null && _cachedBarrierSignature == sig) return;

    final recorder = ui.PictureRecorder();
    final canvas =
        Canvas(recorder, Rect.fromLTWH(0, 0, w.toDouble(), h.toDouble()));
    canvas.drawRect(
      Rect.fromLTWH(0, 0, w.toDouble(), h.toDouble()),
      Paint()..color = Colors.white,
    );

    // Include user-drawn strokes and shapes as fill barriers so children can
    // draw shapes/outlines and bucket-fill inside them too!
    if (doc.strokes.isNotEmpty || doc.shapes.isNotEmpty) {
      canvas.save();
      canvas.scale(w / doc.width, h / doc.height);
      final barrierStrokePaint = Paint()
        ..color = Colors.black
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round;
      for (final s in doc.strokes) {
        if (s.isEraser || s.points.isEmpty) continue;
        barrierStrokePaint.strokeWidth = s.size;
        canvas.drawPath(
            BrushRenderer.buildSmoothPath(s.points), barrierStrokePaint);
      }
      for (final sh in doc.shapes) {
        ShapeRenderer.drawShape(
          canvas,
          sh.copyWith(colorValue: 0xFF000000),
        );
      }
      canvas.restore();
    }

    if (doc.coloringPageId != null) {
      final page = ColoringCatalog.findPageById(doc.coloringPageId);
      if (page != null) {
        ColoringIllustrationPainter(
          motif: page.motif,
          fillWhiteBackground: false,
        ).paint(canvas, Size(w.toDouble(), h.toDouble()));
      }
    }

    final picture = recorder.endRecording();
    final img = await picture.toImage(w, h);
    final byteData = await img.toByteData(format: ui.ImageByteFormat.rawRgba);
    img.dispose();
    picture.dispose();

    _outlineRgba = byteData?.buffer.asUint8List() ?? Uint8List(w * h * 4);
    _cachedBarrierSignature = sig;
  }

  /// Instant (<5ms) flood-fill with zero loading spinner.
  /// When [isGlide] is true, smoothly fills uncolored regions as the child
  /// slides their finger across sections!
  Future<void> applyFloodFill({
    required Offset canvasPoint,
    required Color color,
    required Color secondaryColor,
    required FillPatternType patternType,
    required int tolerance,
    bool isGlide = false,
  }) async {
    if (_fillBusy) return;

    const w = AppConstants.fillBufferWidth;
    const h = AppConstants.fillBufferHeight;
    final nx = (canvasPoint.dx / state.document.width).clamp(0.0, 1.0);
    final ny = (canvasPoint.dy / state.document.height).clamp(0.0, 1.0);
    final sx = (nx * (w - 1)).round();
    final sy = (ny * (h - 1)).round();
    final seedPacked = (sy << 12) | sx;

    if (isGlide) {
      if (seedPacked == _lastFillSeedPacked) return;
      final nowMs = DateTime.now().millisecondsSinceEpoch;
      if (nowMs - _lastGlideFillMs < 24) return;
      // Fast pre-check when buffer is already warm: skip dark lines or already-colored pixels
      if (_outlineRgba != null && _fillLayerRgba != null) {
        final idx = (sy * w + sx) << 2;
        if (FloodFillEngine.isDarkOutlinePixel(_outlineRgba!, idx)) return;
        final cVal = color.toARGB32();
        final r = (cVal >> 16) & 0xFF;
        final g = (cVal >> 8) & 0xFF;
        final b = cVal & 0xFF;
        if (_fillLayerRgba![idx + 3] > 200 &&
            _fillLayerRgba![idx] == r &&
            _fillLayerRgba![idx + 1] == g &&
            _fillLayerRgba![idx + 2] == b) {
          return;
        }
      }
      _lastGlideFillMs = nowMs;
    }

    _fillBusy = true;
    _lastFillSeedPacked = seedPacked;
    try {
      await _ensureOutlineBuffer();
      _fillLayerRgba ??= Uint8List(w * h * 4);

      final result = FloodFillEngine.performFloodFill(
        FloodFillTask(
          outlineRgba: _outlineRgba!,
          fillLayerRgba: _fillLayerRgba!,
          width: w,
          height: h,
          startX: sx,
          startY: sy,
          colorValue: color.toARGB32(),
          secondaryColorValue: secondaryColor.toARGB32(),
          patternType: patternType,
          tolerance: tolerance,
        ),
      );

      if (result.filledPixels > 0) {
        _fillLayerRgba = result.updatedFillRgba;
        await _decodeFillImage(_fillLayerRgba!, w, h);
        repaintTicker.markDirty();

        final record = FloodFillRecord(
          id: _uuid.v4(),
          normalizedX: nx,
          normalizedY: ny,
          colorValue: color.toARGB32(),
          secondaryColorValue: secondaryColor.toARGB32(),
          patternType: patternType,
          tolerance: tolerance,
        );
        _pushCommand(AddFillCommand(record));
      }
    } finally {
      _fillBusy = false;
    }
  }

  Future<void> _rebuildFillLayerFromHistory() async {
    const w = AppConstants.fillBufferWidth;
    const h = AppConstants.fillBufferHeight;
    await _ensureOutlineBuffer();
    var buffer = Uint8List(w * h * 4);

    for (final rec in state.document.fills) {
      final result = FloodFillEngine.performFloodFill(
        FloodFillTask(
          outlineRgba: _outlineRgba!,
          fillLayerRgba: buffer,
          width: w,
          height: h,
          startX: (rec.normalizedX * (w - 1)).round(),
          startY: (rec.normalizedY * (h - 1)).round(),
          colorValue: rec.colorValue,
          secondaryColorValue: rec.secondaryColorValue,
          patternType: rec.patternType,
          tolerance: rec.tolerance,
        ),
      );
      buffer = result.updatedFillRgba;
    }

    _fillLayerRgba = buffer;
    await _decodeFillImage(buffer, w, h);
    repaintTicker.markDirty();
    state = state.copyWith(fillRevision: state.fillRevision + 1);
  }

  Future<void> _decodeFillImage(Uint8List rgba, int width, int height) async {
    final completer = Completer<ui.Image>();
    ui.decodeImageFromPixels(
      rgba,
      width,
      height,
      ui.PixelFormat.rgba8888,
      completer.complete,
    );
    final newImg = await completer.future;
    final old = fillLayerImage;
    fillLayerImage = newImg;
    old?.dispose();
  }

  // ---------------------------------------------------------------------------
  // Real-Time Interactive Shape Drawing & 120 FPS Item Dragging
  // ---------------------------------------------------------------------------

  CanvasShapeItem? findHitShape(Offset point) {
    for (final sh in state.document.shapes.reversed) {
      final halfW = math.max(50.0, sh.width * 0.55);
      final halfH = math.max(50.0, sh.height * 0.55);
      if ((point.dx - sh.cx).abs() < halfW &&
          (point.dy - sh.cy).abs() < halfH) {
        return sh;
      }
    }
    return null;
  }

  /// Starts drawing a brand-new shape directly under the child's finger!
  void beginInteractiveShape({
    required Offset startPoint,
    required ShapeType type,
    required Color color,
    required bool filled,
    double strokeWidth = 8,
  }) {
    _shapeCreateOrigin = startPoint;
    liveCreatingShape = CanvasShapeItem(
      id: _uuid.v4(),
      type: type,
      cx: startPoint.dx,
      cy: startPoint.dy,
      width: 24,
      height: 24,
      colorValue: color.toARGB32(),
      strokeWidth: strokeWidth,
      filled: filled,
    );
    if (state.selectedShapeId != null ||
        state.selectedStickerId != null ||
        state.selectedTextId != null) {
      state = state.copyWith(clearSelection: true);
    }
    repaintTicker.markDirty();
  }

  /// Stretches and previews the shape in real time at 120 FPS as the finger moves.
  void updateInteractiveShape(Offset currentPoint) {
    final origin = _shapeCreateOrigin;
    final current = liveCreatingShape;
    if (origin == null || current == null) return;

    final dx = currentPoint.dx - origin.dx;
    final dy = currentPoint.dy - origin.dy;

    if (current.type == ShapeType.line ||
        current.type == ShapeType.dottedLine ||
        current.type == ShapeType.arrow) {
      final length = math.max(32.0, math.sqrt(dx * dx + dy * dy));
      final angle = math.atan2(dy, dx);
      liveCreatingShape = current.copyWith(
        cx: (origin.dx + currentPoint.dx) * 0.5,
        cy: (origin.dy + currentPoint.dy) * 0.5,
        width: length,
        height: current.type == ShapeType.arrow ? math.max(56.0, length * 0.35) : 40,
        rotation: angle,
      );
    } else {
      final w = math.max(24.0, dx.abs());
      final h = math.max(24.0, dy.abs());
      final uniform = current.type == ShapeType.circle ||
          current.type == ShapeType.square ||
          current.type == ShapeType.star ||
          current.type == ShapeType.polygon;
      final side = math.max(w, h);
      liveCreatingShape = current.copyWith(
        cx: (origin.dx + currentPoint.dx) * 0.5,
        cy: (origin.dy + currentPoint.dy) * 0.5,
        width: uniform ? side : w,
        height: uniform ? side : h,
      );
    }
    repaintTicker.markDirty();
  }

  /// Finalizes the interactively drawn shape (or places a default-sized shape on tap).
  void endInteractiveShape() {
    final created = liveCreatingShape;
    final origin = _shapeCreateOrigin;
    liveCreatingShape = null;
    _shapeCreateOrigin = null;
    if (created == null) return;

    final isQuickTap = created.width < 32 && created.height < 32;
    final finalized = isQuickTap
        ? created.copyWith(
            cx: origin?.dx ?? created.cx,
            cy: origin?.dy ?? created.cy,
            width: created.type == ShapeType.line ||
                    created.type == ShapeType.dottedLine
                ? 260
                : 190,
            height: created.type == ShapeType.line ||
                    created.type == ShapeType.dottedLine
                ? 40
                : (created.type == ShapeType.arrow ? 95 : 190),
          )
        : created;

    _pushCommand(AddShapeCommand(finalized));
    state = state.copyWith(
      selectedShapeId: finalized.id,
      selectedStickerId: null,
      selectedTextId: null,
    );
    repaintTicker.markDirty();
  }

  /// Begins smooth 120 FPS dragging of a selected shape, sticker, or text item.
  bool beginDragItemAt(Offset point) {
    selectItemAt(point);
    final st = state;
    _dragLastPoint = point;
    _dragStickerInitial = st.document.stickers
        .where((e) => e.id == st.selectedStickerId)
        .firstOrNull;
    _dragShapeInitial =
        st.document.shapes.where((e) => e.id == st.selectedShapeId).firstOrNull;
    _dragTextInitial =
        st.document.texts.where((e) => e.id == st.selectedTextId).firstOrNull;

    liveDragSticker = _dragStickerInitial;
    liveDragShape = _dragShapeInitial;
    liveDragText = _dragTextInitial;

    return _dragStickerInitial != null ||
        _dragShapeInitial != null ||
        _dragTextInitial != null;
  }

  /// Moves the dragged item smoothly in memory with zero Riverpod rebuilds.
  void updateDragItem(Offset point) {
    if (_dragLastPoint == null) return;
    final delta = point - _dragLastPoint!;
    _dragLastPoint = point;

    if (liveDragSticker != null) {
      liveDragSticker = liveDragSticker!.copyWith(
        cx: liveDragSticker!.cx + delta.dx,
        cy: liveDragSticker!.cy + delta.dy,
      );
      repaintTicker.markDirty();
    } else if (liveDragShape != null) {
      liveDragShape = liveDragShape!.copyWith(
        cx: liveDragShape!.cx + delta.dx,
        cy: liveDragShape!.cy + delta.dy,
      );
      repaintTicker.markDirty();
    } else if (liveDragText != null) {
      liveDragText = liveDragText!.copyWith(
        cx: liveDragText!.cx + delta.dx,
        cy: liveDragText!.cy + delta.dy,
      );
      repaintTicker.markDirty();
    }
  }

  /// Commits a single Undo command when dragging finishes.
  void endDragItem() {
    if (_dragStickerInitial != null && liveDragSticker != null) {
      final before = _dragStickerInitial!;
      final after = liveDragSticker!;
      liveDragSticker = null;
      _dragStickerInitial = null;
      if (before.cx != after.cx || before.cy != after.cy) {
        _pushCommand(UpdateStickerCommand(before: before, after: after));
      }
    } else if (_dragShapeInitial != null && liveDragShape != null) {
      final before = _dragShapeInitial!;
      final after = liveDragShape!;
      liveDragShape = null;
      _dragShapeInitial = null;
      if (before.cx != after.cx || before.cy != after.cy) {
        _pushCommand(UpdateShapeCommand(before: before, after: after));
      }
    } else if (_dragTextInitial != null && liveDragText != null) {
      final before = _dragTextInitial!;
      final after = liveDragText!;
      liveDragText = null;
      _dragTextInitial = null;
      if (before.cx != after.cx || before.cy != after.cy) {
        _pushCommand(UpdateTextCommand(before: before, after: after));
      }
    }
    _dragLastPoint = null;
    repaintTicker.markDirty();
  }

  /// Real-time recoloring of any selected shape or text item when a child taps
  /// a color swatch or slides the custom color mixer!
  void applyColorToSelectedItem(Color color) {
    final cVal = color.toARGB32();
    final shapeId = state.selectedShapeId;
    if (shapeId != null) {
      final found =
          state.document.shapes.where((s) => s.id == shapeId).firstOrNull;
      if (found != null && found.colorValue != cVal) {
        final updated = found.copyWith(colorValue: cVal);
        // Coalesce consecutive color slider changes on the same shape
        if (_undoStack.isNotEmpty &&
            _undoStack.last is UpdateShapeCommand &&
            (_undoStack.last as UpdateShapeCommand).after.id == shapeId) {
          final prevBefore = (_undoStack.removeLast() as UpdateShapeCommand).before;
          _pushCommand(UpdateShapeCommand(before: prevBefore, after: updated));
        } else {
          _pushCommand(UpdateShapeCommand(before: found, after: updated));
        }
      }
      return;
    }

    final textId = state.selectedTextId;
    if (textId != null) {
      final found =
          state.document.texts.where((t) => t.id == textId).firstOrNull;
      if (found != null && found.colorValue != cVal) {
        final updated = found.copyWith(colorValue: cVal);
        if (_undoStack.isNotEmpty &&
            _undoStack.last is UpdateTextCommand &&
            (_undoStack.last as UpdateTextCommand).after.id == textId) {
          final prevBefore = (_undoStack.removeLast() as UpdateTextCommand).before;
          _pushCommand(UpdateTextCommand(before: prevBefore, after: updated));
        } else {
          _pushCommand(UpdateTextCommand(before: found, after: updated));
        }
      }
    }
  }

  // ---------------------------------------------------------------------------
  // Shapes, Stickers, Text, Background Actions
  // ---------------------------------------------------------------------------

  void addShape({
    required ShapeType type,
    required Color color,
    bool filled = true,
    double strokeWidth = 8,
    Offset? at,
  }) {
    final center =
        at ?? Offset(state.document.width * 0.5, state.document.height * 0.5);
    final item = CanvasShapeItem(
      id: _uuid.v4(),
      type: type,
      cx: center.dx,
      cy: center.dy,
      width: type == ShapeType.line || type == ShapeType.dottedLine ? 280 : 200,
      height: type == ShapeType.line || type == ShapeType.dottedLine
          ? 40
          : (type == ShapeType.arrow ? 95 : 200),
      colorValue: color.toARGB32(),
      strokeWidth: strokeWidth,
      filled: filled,
    );
    _pushCommand(AddShapeCommand(item));
    state = state.copyWith(
      selectedShapeId: item.id,
      selectedStickerId: null,
      selectedTextId: null,
    );
  }

  void updateShape(CanvasShapeItem before, CanvasShapeItem after) {
    _pushCommand(UpdateShapeCommand(before: before, after: after));
  }

  void deleteSelectedShape() {
    final id = state.selectedShapeId;
    if (id == null) return;
    final found = state.document.shapes.where((s) => s.id == id).firstOrNull;
    if (found == null) return;
    _pushCommand(RemoveShapeCommand(found));
    state = state.copyWith(clearSelection: true);
  }

  void addSticker(String stickerId, {Offset? at}) {
    final center =
        at ?? Offset(state.document.width * 0.5, state.document.height * 0.5);
    final item = CanvasStickerItem(
      id: _uuid.v4(),
      stickerId: stickerId,
      cx: center.dx,
      cy: center.dy,
      scale: 1.0,
    );
    _pushCommand(AddStickerCommand(item));
    state = state.copyWith(
      selectedStickerId: item.id,
      selectedShapeId: null,
      selectedTextId: null,
    );
  }

  void updateSticker(CanvasStickerItem before, CanvasStickerItem after) {
    _pushCommand(UpdateStickerCommand(before: before, after: after));
  }

  void duplicateSelectedSticker() {
    final id = state.selectedStickerId;
    if (id == null) return;
    final found = state.document.stickers.where((s) => s.id == id).firstOrNull;
    if (found == null) return;
    final dup =
        found.copyWith(id: _uuid.v4(), cx: found.cx + 36, cy: found.cy + 36);
    _pushCommand(AddStickerCommand(dup));
    state = state.copyWith(selectedStickerId: dup.id);
  }

  void flipSelectedSticker({bool horizontal = true}) {
    final id = state.selectedStickerId;
    if (id == null) return;
    final found = state.document.stickers.where((s) => s.id == id).firstOrNull;
    if (found == null) return;
    final updated = horizontal
        ? found.copyWith(flipX: !found.flipX)
        : found.copyWith(flipY: !found.flipY);
    _pushCommand(UpdateStickerCommand(before: found, after: updated));
  }

  void deleteSelectedSticker() {
    final id = state.selectedStickerId;
    if (id == null) return;
    final found = state.document.stickers.where((s) => s.id == id).firstOrNull;
    if (found == null) return;
    _pushCommand(RemoveStickerCommand(found));
    state = state.copyWith(clearSelection: true);
  }

  void addText({
    required String text,
    required Color color,
    double fontSize = 68,
    String fontFamily = 'Rounded',
    bool isBold = true,
    bool isItalic = false,
  }) {
    final item = CanvasTextItem(
      id: _uuid.v4(),
      text: text,
      cx: state.document.width * 0.5,
      cy: state.document.height * 0.5,
      colorValue: color.toARGB32(),
      fontSize: fontSize,
      fontFamily: fontFamily,
      isBold: isBold,
      isItalic: isItalic,
    );
    _pushCommand(AddTextCommand(item));
    state = state.copyWith(
      selectedTextId: item.id,
      selectedShapeId: null,
      selectedStickerId: null,
    );
  }

  void updateText(CanvasTextItem before, CanvasTextItem after) {
    _pushCommand(UpdateTextCommand(before: before, after: after));
  }

  void deleteSelectedText() {
    final id = state.selectedTextId;
    if (id == null) return;
    final found = state.document.texts.where((t) => t.id == id).firstOrNull;
    if (found == null) return;
    _pushCommand(RemoveTextCommand(found));
    state = state.copyWith(clearSelection: true);
  }

  void selectItemAt(Offset point) {
    for (final t in state.document.texts.reversed) {
      if ((point - t.center).distance < 110) {
        state = state.copyWith(
          selectedTextId: t.id,
          selectedStickerId: null,
          selectedShapeId: null,
        );
        return;
      }
    }
    for (final s in state.document.stickers.reversed) {
      if ((point - s.center).distance < 78 * s.scale) {
        state = state.copyWith(
          selectedStickerId: s.id,
          selectedShapeId: null,
          selectedTextId: null,
        );
        return;
      }
    }
    final hitShape = findHitShape(point);
    if (hitShape != null) {
      state = state.copyWith(
        selectedShapeId: hitShape.id,
        selectedStickerId: null,
        selectedTextId: null,
      );
      return;
    }
    state = state.copyWith(clearSelection: true);
  }

  void clearSelection() {
    if (state.selectedShapeId == null &&
        state.selectedStickerId == null &&
        state.selectedTextId == null) {
      return;
    }
    state = state.copyWith(clearSelection: true);
  }

  void setBackgroundColor(Color color) {
    final prev = state.document.backgroundColorValue;
    final next = color.toARGB32();
    if (prev == next) return;
    _pushCommand(ChangeBackgroundCommand(before: prev, after: next));
  }

  // ---------------------------------------------------------------------------
  // Undo / Redo / Reset
  // ---------------------------------------------------------------------------

  Future<void> undo() async {
    if (_undoStack.isEmpty) return;
    final cmd = _undoStack.removeLast();
    _redoStack.add(cmd);
    final updated =
        cmd.revert(state.document).copyWith(updatedAt: DateTime.now());
    state = state.copyWith(
      document: updated,
      canUndo: _undoStack.isNotEmpty,
      canRedo: _redoStack.isNotEmpty,
      clearSelection: true,
    );
    if (cmd is AddFillCommand || cmd is ResetCanvasCommand) {
      await _rebuildFillLayerFromHistory();
    }
    _scheduleSilentAutosave();
  }

  Future<void> redo() async {
    if (_redoStack.isEmpty) return;
    final cmd = _redoStack.removeLast();
    _undoStack.add(cmd);
    final updated =
        cmd.apply(state.document).copyWith(updatedAt: DateTime.now());
    state = state.copyWith(
      document: updated,
      canUndo: _undoStack.isNotEmpty,
      canRedo: _redoStack.isNotEmpty,
    );
    if (cmd is AddFillCommand || cmd is ResetCanvasCommand) {
      await _rebuildFillLayerFromHistory();
    }
    _scheduleSilentAutosave();
  }

  void resetCanvas() {
    if (state.document.isEmpty) return;
    _pushCommand(ResetCanvasCommand(previous: state.document));
    fillLayerImage?.dispose();
    fillLayerImage = null;
    _fillLayerRgba = null;
    _lastFillSeedPacked = -1;
    repaintTicker.markDirty();
    state =
        state.copyWith(fillRevision: state.fillRevision + 1, clearSelection: true);
  }

  // ---------------------------------------------------------------------------
  // Zero-Jank Silent Autosave & GPU-Accelerated Snapshot Save
  // ---------------------------------------------------------------------------

  /// Saves only the lightweight JSON document in the background (<1ms, no image
  /// encoding, no CPU thumbnail resize, and zero loading spinners!).
  void _scheduleSilentAutosave() {
    if (!ref.read(appSettingsProvider).autosaveEnabled) return;
    _autosaveTimer?.cancel();
    _autosaveTimer = Timer(AppConstants.autosaveDebounce, () async {
      if (state.document.isEmpty) return;
      try {
        await ref.read(artworkRepositoryProvider).saveDocument(
              document: state.document,
            );
      } catch (_) {
        // Silent background save
      }
    });
  }

  Future<Uint8List?> captureCanvasPng({double pixelRatio = 1.2}) async {
    try {
      final ctx = repaintBoundaryKey?.currentContext;
      if (ctx == null) return null;
      final ro = ctx.findRenderObject();
      if (ro is! RenderRepaintBoundary) return null;
      final img = await ro.toImage(pixelRatio: pixelRatio);
      final data = await img.toByteData(format: ui.ImageByteFormat.png);
      img.dispose();
      return data?.buffer.asUint8List();
    } catch (_) {
      return null;
    }
  }

  /// Captures GPU-downscaled thumbnail directly via Flutter's engine (avoiding
  /// slow pure-Dart `package:image` decode/resize on the UI thread).
  Future<void> saveNow({bool isCompleted = false}) async {
    _autosaveTimer?.cancel();
    if (state.document.isEmpty && !isCompleted) return;
    final repo = ref.read(artworkRepositoryProvider);
    final thumbBytes = await captureCanvasPng(pixelRatio: 0.35);
    final previewBytes =
        isCompleted ? await captureCanvasPng(pixelRatio: 1.2) : thumbBytes;

    await repo.saveDocument(
      document: state.document,
      thumbnailBytes: thumbBytes,
      previewBytes: previewBytes,
      isCompleted: isCompleted,
    );
    state = state.copyWith(lastSavedAt: DateTime.now());
  }

  Future<void> exportAndShare(ExportFormat format) async {
    final pngBytes = await captureCanvasPng(pixelRatio: 1.8);
    if (pngBytes == null) return;
    final exportSvc = ref.read(exportServiceProvider);
    final file = await exportSvc.exportBytes(
      pngBytes: pngBytes,
      title: state.document.title,
      format: format,
    );
    final mime = switch (format) {
      ExportFormat.png => 'image/png',
      ExportFormat.jpeg => 'image/jpeg',
      ExportFormat.pdf => 'application/pdf',
    };
    await exportSvc.shareFile(
      file,
      title: state.document.title,
      mimeType: mime,
    );
  }
}

final canvasControllerProvider =
    NotifierProvider<CanvasController, CanvasState>(CanvasController.new);
