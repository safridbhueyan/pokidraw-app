import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_colors.dart';
import '../../../core/services/export_service.dart';
import '../../../shared/models/canvas_models.dart';
import '../../../shared/widgets/export_artwork_sheet.dart';
import '../../brush_engine/domain/brush_types.dart';
import '../../canvas/application/canvas_controller.dart';
import '../../canvas/presentation/canvas_painter.dart';
import '../../settings/application/settings_controller.dart';
import '../../stickers/presentation/sticker_picker_sheet.dart';
import '../../tutorials/data/tutorial_catalog.dart';
import '../application/studio_ui_controller.dart';
import 'shape_renderer.dart';
import 'widgets/background_picker_sheet.dart';
import 'widgets/color_picker_sheet.dart';
import 'widgets/text_editor_dialog.dart';

class DrawingStudioScreen extends ConsumerWidget {
  const DrawingStudioScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final immersive = ref.watch(
      studioUiProvider.select((s) => s.immersiveMode),
    );
    final canvasTitle = ref.watch(
      canvasControllerProvider.select((s) => s.document.title),
    );
    final tutorialId = ref.watch(
      canvasControllerProvider.select((s) => s.tutorialOverlayId),
    );
    final tutorialStep = ref.watch(
      canvasControllerProvider.select((s) => s.tutorialStepIndex),
    );

    return Scaffold(
      backgroundColor: const Color(0xFFF2EEFA),
      body: SafeArea(
        child: Stack(
          children: [
            Column(
              children: [
                if (!immersive) _StudioTopBar(title: canvasTitle),
                if (tutorialId != null && !immersive)
                  _TutorialBanner(
                    tutorialId: tutorialId,
                    stepIndex: tutorialStep,
                  ),
                const Expanded(child: _StudioCanvasArea()),
                if (!immersive) const _SelectionActionBar(),
                if (!immersive) const _StudioBottomDock(),
              ],
            ),
            if (immersive)
              Positioned(
                top: 10,
                right: 10,
                child: FloatingActionButton.small(
                  heroTag: 'exit_immersive',
                  backgroundColor: AppColors.surface,
                  foregroundColor: AppColors.textPrimary,
                  onPressed: () =>
                      ref.read(studioUiProvider.notifier).toggleImmersiveMode(),
                  child: const Icon(Icons.fullscreen_exit_rounded),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _StudioTopBar extends ConsumerWidget {
  const _StudioTopBar({required this.title});

  final String title;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final canUndo = ref.watch(
      canvasControllerProvider.select((s) => s.canUndo),
    );
    final canRedo = ref.watch(
      canvasControllerProvider.select((s) => s.canRedo),
    );
    final guide = ref.watch(studioUiProvider.select((s) => s.guideType));

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(bottom: BorderSide(color: AppColors.outline)),
      ),
      child: Row(
        children: [
          IconButton(
            tooltip: 'Back',
            visualDensity: VisualDensity.compact,
            icon: const Icon(Icons.arrow_back_rounded, size: 24),
            onPressed: () async {
              await ref.read(canvasControllerProvider.notifier).saveNow();
              if (context.mounted) Navigator.of(context).pop();
            },
          ),
          Expanded(
            child: Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
            ),
          ),
          IconButton(
            tooltip: 'Undo',
            visualDensity: VisualDensity.compact,
            icon: const Icon(Icons.undo_rounded, size: 22),
            onPressed: canUndo
                ? () => ref.read(canvasControllerProvider.notifier).undo()
                : null,
          ),
          IconButton(
            tooltip: 'Redo',
            visualDensity: VisualDensity.compact,
            icon: const Icon(Icons.redo_rounded, size: 22),
            onPressed: canRedo
                ? () => ref.read(canvasControllerProvider.notifier).redo()
                : null,
          ),
          IconButton(
            tooltip: 'Guides',
            visualDensity: VisualDensity.compact,
            icon: Icon(
              guide == CanvasGuideType.none
                  ? Icons.grid_off_rounded
                  : Icons.grid_on_rounded,
              size: 21,
              color: guide == CanvasGuideType.none
                  ? AppColors.textSecondary
                  : AppColors.lavender,
            ),
            onPressed: () => ref.read(studioUiProvider.notifier).cycleGuide(),
          ),
          IconButton(
            tooltip: 'Fullscreen',
            visualDensity: VisualDensity.compact,
            icon: const Icon(Icons.fullscreen_rounded, size: 22),
            onPressed: () =>
                ref.read(studioUiProvider.notifier).toggleImmersiveMode(),
          ),
          IconButton(
            tooltip: 'Save & Export to Gallery',
            visualDensity: VisualDensity.compact,
            icon: const Icon(
              Icons.download_rounded,
              size: 23,
              color: AppColors.secondary,
            ),
            onPressed: () {
              final ctrl = ref.read(canvasControllerProvider.notifier);
              showExportArtworkSheet(
                context: context,
                ref: ref,
                title: title,
                capturePngBytes: () => ctrl.captureCanvasPng(pixelRatio: 2.0),
                onSaveToAppGallery: () => ctrl.saveNow(isCompleted: true),
              );
            },
          ),
          PopupMenuButton<String>(
            tooltip: 'More',
            icon: const Icon(Icons.more_vert_rounded),
            onSelected: (value) async {
              final ctrl = ref.read(canvasControllerProvider.notifier);
              switch (value) {
                case 'export_sheet':
                  showExportArtworkSheet(
                    context: context,
                    ref: ref,
                    title: title,
                    capturePngBytes: () =>
                        ctrl.captureCanvasPng(pixelRatio: 2.0),
                    onSaveToAppGallery: () => ctrl.saveNow(isCompleted: true),
                  );
                case 'save':
                  await ctrl.saveNow(isCompleted: true);
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Saved to My Artwork!')),
                    );
                  }
                case 'bg':
                  if (context.mounted) showBackgroundPickerSheet(context, ref);
                case 'png':
                  await ctrl.exportAndShare(ExportFormat.png);
                case 'jpeg':
                  await ctrl.exportAndShare(ExportFormat.jpeg);
                case 'pdf':
                  await ctrl.exportAndShare(ExportFormat.pdf);
                case 'reset':
                  final ok = await showDialog<bool>(
                    context: context,
                    builder: (ctx) => AlertDialog(
                      title: const Text('Clear Canvas?'),
                      content: const Text(
                        'This clears your drawing, and you can still Undo it.',
                      ),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.of(ctx).pop(false),
                          child: const Text('Keep'),
                        ),
                        ElevatedButton(
                          onPressed: () => Navigator.of(ctx).pop(true),
                          child: const Text('Clear'),
                        ),
                      ],
                    ),
                  );
                  if (ok == true) ctrl.resetCanvas();
              }
            },
            itemBuilder: (_) => const [
              PopupMenuItem(
                value: 'export_sheet',
                child: ListTile(
                  leading: Icon(
                    Icons.photo_library_rounded,
                    color: AppColors.primary,
                  ),
                  title: Text('Save to Device / Gallery'),
                  dense: true,
                ),
              ),
              PopupMenuItem(
                value: 'save',
                child: ListTile(
                  leading: Icon(Icons.save_rounded, color: AppColors.lime),
                  title: Text('Save in App'),
                  dense: true,
                ),
              ),
              PopupMenuItem(
                value: 'bg',
                child: ListTile(
                  leading: Icon(
                    Icons.format_color_fill_rounded,
                    color: AppColors.lavender,
                  ),
                  title: Text('Canvas Color'),
                  dense: true,
                ),
              ),
              PopupMenuItem(
                value: 'png',
                child: ListTile(
                  leading: Icon(Icons.share_rounded, color: AppColors.sky),
                  title: Text('Share PNG'),
                  dense: true,
                ),
              ),
              PopupMenuItem(
                value: 'jpeg',
                child: ListTile(
                  leading: Icon(
                    Icons.image_rounded,
                    color: AppColors.tangerine,
                  ),
                  title: Text('Share JPEG'),
                  dense: true,
                ),
              ),
              PopupMenuItem(
                value: 'pdf',
                child: ListTile(
                  leading: Icon(
                    Icons.picture_as_pdf_rounded,
                    color: AppColors.primary,
                  ),
                  title: Text('Share PDF'),
                  dense: true,
                ),
              ),
              PopupMenuItem(
                value: 'reset',
                child: ListTile(
                  leading: Icon(Icons.refresh_rounded, color: AppColors.error),
                  title: Text('Reset Page'),
                  dense: true,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _TutorialBanner extends ConsumerWidget {
  const _TutorialBanner({required this.tutorialId, required this.stepIndex});

  final String tutorialId;
  final int stepIndex;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tutorial = TutorialCatalog.findById(tutorialId);
    if (tutorial == null) return const SizedBox.shrink();
    final safeIdx = stepIndex.clamp(0, tutorial.steps.length - 1);
    final step = tutorial.steps[safeIdx];

    return Container(
      margin: const EdgeInsets.fromLTRB(12, 8, 12, 0),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: tutorial.color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: tutorial.color.withValues(alpha: 0.4)),
      ),
      child: Row(
        children: [
          IconButton(
            icon: const Icon(Icons.chevron_left_rounded),
            onPressed: safeIdx > 0
                ? () => ref
                      .read(canvasControllerProvider.notifier)
                      .setTutorialStep(safeIdx - 1)
                : null,
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Text(
                  step.title,
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 14,
                  ),
                ),
                Text(
                  step.instruction,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(Icons.chevron_right_rounded),
            onPressed: safeIdx < tutorial.steps.length - 1
                ? () => ref
                      .read(canvasControllerProvider.notifier)
                      .setTutorialStep(safeIdx + 1)
                : null,
          ),
        ],
      ),
    );
  }
}

enum _PointerMode { none, stroke, bucketGlide, creatingShape, draggingItem }

class _StudioCanvasArea extends ConsumerStatefulWidget {
  const _StudioCanvasArea();

  @override
  ConsumerState<_StudioCanvasArea> createState() => _StudioCanvasAreaState();
}

class _StudioCanvasAreaState extends ConsumerState<_StudioCanvasArea> {
  final GlobalKey _boundaryKey = GlobalKey();
  _PointerMode _pointerMode = _PointerMode.none;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        ref.read(canvasControllerProvider.notifier).repaintBoundaryKey =
            _boundaryKey;
      }
    });
  }

  Offset _toLogical(Offset local, Size renderedSize, CanvasDocument doc) {
    return Offset(
      (local.dx / renderedSize.width) * doc.width,
      (local.dy / renderedSize.height) * doc.height,
    );
  }

  @override
  Widget build(BuildContext context) {
    final canvasState = ref.watch(canvasControllerProvider);
    final controller = ref.read(canvasControllerProvider.notifier);
    final activeTool = ref.watch(studioUiProvider.select((s) => s.activeTool));
    final guideType = ref.watch(studioUiProvider.select((s) => s.guideType));
    final doc = canvasState.document;

    final repaintListenable = Listenable.merge([
      controller.liveStrokeNotifier,
      controller.repaintTicker,
    ]);

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(10),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final side = constraints.biggest.shortestSide;
            final renderedSize = Size(side, side);
            final isPanMode = activeTool == StudioTool.pan;

            final canvasWidget = SizedBox(
              width: side,
              height: side,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.10),
                      blurRadius: 18,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(20),
                  child: RepaintBoundary(
                    key: _boundaryKey,
                    child: Listener(
                      behavior: HitTestBehavior.opaque,
                      onPointerDown: isPanMode
                          ? null
                          : (event) {
                              final ui = ref.read(studioUiProvider);
                              final tolerance = ref
                                  .read(appSettingsProvider)
                                  .fillTolerance;
                              final pt = _toLogical(
                                event.localPosition,
                                renderedSize,
                                doc,
                              );

                              if (ui.activeTool == StudioTool.bucket) {
                                _pointerMode = _PointerMode.bucketGlide;
                                controller.applyFloodFill(
                                  canvasPoint: pt,
                                  color: ui.selectedColor,
                                  secondaryColor: ui.secondaryColor,
                                  patternType: ui.selectedPattern,
                                  tolerance: tolerance,
                                );
                              } else if (ui.activeTool == StudioTool.shape) {
                                // If tapping an existing shape, drag it smoothly;
                                // otherwise draw & stretch a brand-new shape live!
                                final hitShape = controller.findHitShape(pt);
                                if (hitShape != null) {
                                  _pointerMode = _PointerMode.draggingItem;
                                  controller.beginDragItemAt(pt);
                                } else {
                                  _pointerMode = _PointerMode.creatingShape;
                                  controller.beginInteractiveShape(
                                    startPoint: pt,
                                    type: ui.selectedShape,
                                    color: ui.selectedColor,
                                    filled: ui.shapeFilled,
                                    strokeWidth: ui.brushSize.clamp(4.0, 24.0),
                                  );
                                }
                              } else if (ui.activeTool == StudioTool.sticker ||
                                  ui.activeTool == StudioTool.text) {
                                final hit = controller.beginDragItemAt(pt);
                                _pointerMode = hit
                                    ? _PointerMode.draggingItem
                                    : _PointerMode.none;
                              } else {
                                _pointerMode = _PointerMode.stroke;
                                controller.clearSelection();
                                controller.beginStroke(
                                  canvasPoint: pt,
                                  color: ui.selectedColor,
                                  size: ui.brushSize,
                                  opacity: ui.brushOpacity,
                                  brushType: ui.selectedBrush,
                                  isEraser: ui.activeTool == StudioTool.eraser,
                                  pressure: event.pressure.clamp(0.0, 1.2),
                                );
                              }
                            },
                      onPointerMove: isPanMode
                          ? null
                          : (event) {
                              final pt = _toLogical(
                                event.localPosition,
                                renderedSize,
                                doc,
                              );
                              switch (_pointerMode) {
                                case _PointerMode.stroke:
                                  controller.extendStroke(
                                    pt,
                                    pressure: event.pressure.clamp(0.0, 1.2),
                                  );
                                case _PointerMode.bucketGlide:
                                  final ui = ref.read(studioUiProvider);
                                  final tolerance = ref
                                      .read(appSettingsProvider)
                                      .fillTolerance;
                                  controller.applyFloodFill(
                                    canvasPoint: pt,
                                    color: ui.selectedColor,
                                    secondaryColor: ui.secondaryColor,
                                    patternType: ui.selectedPattern,
                                    tolerance: tolerance,
                                    isGlide: true,
                                  );
                                case _PointerMode.creatingShape:
                                  controller.updateInteractiveShape(pt);
                                case _PointerMode.draggingItem:
                                  controller.updateDragItem(pt);
                                case _PointerMode.none:
                                  break;
                              }
                            },
                      onPointerUp: isPanMode
                          ? null
                          : (_) => _finishPointer(controller),
                      onPointerCancel: isPanMode
                          ? null
                          : (_) => _finishPointer(controller),
                      child: CustomPaint(
                        size: renderedSize,
                        painter: LittleArtistCanvasPainter(
                          controller: controller,
                          document: doc,
                          fillRevision: canvasState.fillRevision,
                          selectedStickerId: canvasState.selectedStickerId,
                          selectedShapeId: canvasState.selectedShapeId,
                          selectedTextId: canvasState.selectedTextId,
                          guideType: guideType,
                          tutorialOverlayId: canvasState.tutorialOverlayId,
                          tutorialStepIndex: canvasState.tutorialStepIndex,
                          repaint: repaintListenable,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            );

            return InteractiveViewer(
              panEnabled: isPanMode,
              scaleEnabled: isPanMode,
              minScale: 1.0,
              maxScale: 4.5,
              child: canvasWidget,
            );
          },
        ),
      ),
    );
  }

  void _finishPointer(CanvasController controller) {
    switch (_pointerMode) {
      case _PointerMode.stroke:
        controller.endStroke();
      case _PointerMode.creatingShape:
        controller.endInteractiveShape();
      case _PointerMode.draggingItem:
        controller.endDragItem();
      case _PointerMode.bucketGlide:
      case _PointerMode.none:
        break;
    }
    _pointerMode = _PointerMode.none;
  }
}

class _SelectionActionBar extends ConsumerWidget {
  const _SelectionActionBar();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final st = ref.watch(canvasControllerProvider);
    final ctrl = ref.read(canvasControllerProvider.notifier);

    if (st.selectedStickerId != null) {
      final item = st.document.stickers
          .where((e) => e.id == st.selectedStickerId)
          .firstOrNull;
      if (item == null) return const SizedBox.shrink();
      return _ActionStrip(
        children: [
          _StripBtn(
            icon: Icons.copy_rounded,
            label: 'Copy',
            onTap: ctrl.duplicateSelectedSticker,
          ),
          _StripBtn(
            icon: Icons.flip_rounded,
            label: 'Flip H',
            onTap: () => ctrl.flipSelectedSticker(horizontal: true),
          ),
          _StripBtn(
            icon: Icons.zoom_out_rounded,
            label: 'Smaller',
            onTap: () => ctrl.updateSticker(
              item,
              item.copyWith(scale: (item.scale - 0.16).clamp(0.35, 2.8)),
            ),
          ),
          _StripBtn(
            icon: Icons.zoom_in_rounded,
            label: 'Bigger',
            onTap: () => ctrl.updateSticker(
              item,
              item.copyWith(scale: (item.scale + 0.18).clamp(0.35, 2.8)),
            ),
          ),
          _StripBtn(
            icon: Icons.rotate_right_rounded,
            label: 'Turn',
            onTap: () => ctrl.updateSticker(
              item,
              item.copyWith(rotation: item.rotation + 0.35),
            ),
          ),
          _StripBtn(
            icon: Icons.delete_rounded,
            label: 'Delete',
            color: AppColors.error,
            onTap: ctrl.deleteSelectedSticker,
          ),
        ],
      );
    }

    if (st.selectedShapeId != null) {
      final item = st.document.shapes
          .where((e) => e.id == st.selectedShapeId)
          .firstOrNull;
      if (item == null) return const SizedBox.shrink();
      return _ActionStrip(
        children: [
          _StripBtn(
            icon: item.filled
                ? Icons.check_box_outline_blank_rounded
                : Icons.square_rounded,
            label: item.filled ? 'Outline' : 'Filled',
            onTap: () =>
                ctrl.updateShape(item, item.copyWith(filled: !item.filled)),
          ),
          _StripBtn(
            icon: Icons.zoom_out_rounded,
            label: 'Smaller',
            onTap: () => ctrl.updateShape(
              item,
              item.copyWith(
                width: (item.width * 0.85).clamp(40, 680),
                height: (item.height * 0.85).clamp(24, 680),
              ),
            ),
          ),
          _StripBtn(
            icon: Icons.zoom_in_rounded,
            label: 'Bigger',
            onTap: () => ctrl.updateShape(
              item,
              item.copyWith(
                width: (item.width * 1.15).clamp(40, 680),
                height: (item.height * 1.15).clamp(24, 680),
              ),
            ),
          ),
          _StripBtn(
            icon: Icons.rotate_right_rounded,
            label: 'Turn',
            onTap: () => ctrl.updateShape(
              item,
              item.copyWith(rotation: item.rotation + 0.35),
            ),
          ),
          _StripBtn(
            icon: Icons.delete_rounded,
            label: 'Delete',
            color: AppColors.error,
            onTap: ctrl.deleteSelectedShape,
          ),
        ],
      );
    }

    if (st.selectedTextId != null) {
      final item = st.document.texts
          .where((e) => e.id == st.selectedTextId)
          .firstOrNull;
      if (item == null) return const SizedBox.shrink();
      return _ActionStrip(
        children: [
          _StripBtn(
            icon: Icons.text_decrease_rounded,
            label: 'Smaller',
            onTap: () => ctrl.updateText(
              item,
              item.copyWith(fontSize: (item.fontSize - 10).clamp(28, 160)),
            ),
          ),
          _StripBtn(
            icon: Icons.text_increase_rounded,
            label: 'Bigger',
            onTap: () => ctrl.updateText(
              item,
              item.copyWith(fontSize: (item.fontSize + 12).clamp(28, 160)),
            ),
          ),
          _StripBtn(
            icon: Icons.rotate_right_rounded,
            label: 'Turn',
            onTap: () => ctrl.updateText(
              item,
              item.copyWith(rotation: item.rotation + 0.25),
            ),
          ),
          _StripBtn(
            icon: Icons.delete_rounded,
            label: 'Delete',
            color: AppColors.error,
            onTap: ctrl.deleteSelectedText,
          ),
        ],
      );
    }

    return const SizedBox.shrink();
  }
}

class _ActionStrip extends StatelessWidget {
  const _ActionStrip({required this.children});
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 6),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.outline),
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(mainAxisSize: MainAxisSize.min, children: children),
      ),
    );
  }
}

class _StripBtn extends StatelessWidget {
  const _StripBtn({
    required this.icon,
    required this.label,
    required this.onTap,
    this.color,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 22, color: color ?? AppColors.textPrimary),
            Text(
              label,
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w700,
                color: color ?? AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StudioBottomDock extends ConsumerWidget {
  const _StudioBottomDock();

  static const _inlinePatterns = [
    (FillPatternType.solid, 'Solid', '🎨'),
    (FillPatternType.rainbow, 'Rainbow', '🌈'),
    (FillPatternType.glitter, 'Glitter', '✨'),
    (FillPatternType.stars, 'Stars', '⭐'),
    (FillPatternType.hearts, 'Hearts', '💖'),
    (FillPatternType.polkaDots, 'Dots', '⚪'),
    (FillPatternType.stripes, 'Stripes', '🦓'),
    (FillPatternType.gradient, 'Gradient', '🌅'),
    (FillPatternType.checkerboard, 'Checks', '🏁'),
    (FillPatternType.animalSpots, 'Spots', '🐆'),
    (FillPatternType.geometric, 'Diamond', '🔷'),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ui = ref.watch(studioUiProvider);
    final uiCtrl = ref.read(studioUiProvider.notifier);

    return Container(
      decoration: const BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
        boxShadow: [
          BoxShadow(
            color: Color(0x14000000),
            blurRadius: 12,
            offset: Offset(0, -3),
          ),
        ],
      ),
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Contextual inline strip 1A: Brushes (when Brush active)
          if (ui.activeTool == StudioTool.brush)
            SizedBox(
              height: 44,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: BrushCatalog.all.length,
                separatorBuilder: (_, _) => const SizedBox(width: 6),
                itemBuilder: (_, i) {
                  final b = BrushCatalog.all[i];
                  final selected = ui.selectedBrush == b.type;
                  return ChoiceChip(
                    selected: selected,
                    showCheckmark: false,
                    avatar: Icon(
                      b.icon,
                      size: 18,
                      color: selected ? Colors.white : AppColors.textPrimary,
                    ),
                    label: Text(b.label),
                    labelStyle: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: selected ? Colors.white : AppColors.textPrimary,
                    ),
                    selectedColor: AppColors.primary,
                    backgroundColor: AppColors.surfaceSoft,
                    onSelected: (_) => uiCtrl.setBrush(b.type),
                  );
                },
              ),
            ),

          // Contextual inline strip 1B: Instant Fill Patterns (when Bucket active)
          if (ui.activeTool == StudioTool.bucket)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: SizedBox(
                height: 42,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: _inlinePatterns.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 6),
                  itemBuilder: (_, i) {
                    final (type, label, emoji) = _inlinePatterns[i];
                    final selected = ui.selectedPattern == type;
                    return ChoiceChip(
                      selected: selected,
                      showCheckmark: false,
                      label: Text('$emoji $label'),
                      labelStyle: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: selected ? Colors.white : AppColors.textPrimary,
                      ),
                      selectedColor: AppColors.secondary,
                      backgroundColor: AppColors.surfaceSoft,
                      onSelected: (_) => uiCtrl.setPattern(type),
                    );
                  },
                ),
              ),
            ),

          // Contextual inline strip 1C: Instant Live Shapes (when Shapes active)
          if (ui.activeTool == StudioTool.shape)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: SizedBox(
                height: 44,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  children: [
                    FilterChip(
                      selected: ui.shapeFilled,
                      showCheckmark: false,
                      label: Text(ui.shapeFilled ? '● Filled' : '○ Outline'),
                      labelStyle: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                        color: ui.shapeFilled
                            ? Colors.white
                            : AppColors.textPrimary,
                      ),
                      selectedColor: AppColors.lavender,
                      backgroundColor: AppColors.surfaceSoft,
                      onSelected: (_) => uiCtrl.toggleShapeFilled(),
                    ),
                    const SizedBox(width: 8),
                    ...ShapeType.values.map((type) {
                      final selected = ui.selectedShape == type;
                      return Padding(
                        padding: const EdgeInsets.only(right: 6),
                        child: ChoiceChip(
                          selected: selected,
                          showCheckmark: false,
                          avatar: SizedBox(
                            width: 18,
                            height: 18,
                            child: CustomPaint(
                              painter: _InlineShapeIconPainter(
                                type: type,
                                color: selected
                                    ? Colors.white
                                    : ui.selectedColor,
                                filled: ui.shapeFilled,
                              ),
                            ),
                          ),
                          label: Text(ShapeRenderer.labelFor(type)),
                          labelStyle: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: selected
                                ? Colors.white
                                : AppColors.textPrimary,
                          ),
                          selectedColor: AppColors.sky,
                          backgroundColor: AppColors.surfaceSoft,
                          onSelected: (_) => uiCtrl.setShape(type),
                        ),
                      );
                    }),
                  ],
                ),
              ),
            ),

          if (ui.activeTool == StudioTool.brush ||
              ui.activeTool == StudioTool.eraser)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 2),
              child: Row(
                children: [
                  const Icon(
                    Icons.lens_rounded,
                    size: 12,
                    color: AppColors.textSecondary,
                  ),
                  Expanded(
                    child: Slider(
                      value: ui.brushSize,
                      min: 3,
                      max: 56,
                      activeColor: ui.activeTool == StudioTool.eraser
                          ? AppColors.textSecondary
                          : ui.selectedColor,
                      onChanged: uiCtrl.setBrushSize,
                    ),
                  ),
                  const Icon(
                    Icons.lens_rounded,
                    size: 22,
                    color: AppColors.textSecondary,
                  ),
                ],
              ),
            ),

          // Row 2: Quick color swatches (applies live in real t
          //ime to selected shapes/text too!)
          SizedBox(
            height: 42,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: [
                GestureDetector(
                  onTap: () => showColorPickerSheet(context, ref),
                  child: Container(
                    width: 38,
                    height: 38,
                    margin: const EdgeInsets.only(right: 8),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: const SweepGradient(
                        colors: [
                          Colors.red,
                          Colors.yellow,
                          Colors.green,
                          Colors.cyan,
                          Colors.blue,
                          Colors.purple,
                          Colors.red,
                        ],
                      ),
                      border: Border.all(color: Colors.white, width: 2.5),
                    ),
                    child: const Icon(
                      Icons.colorize_rounded,
                      size: 18,
                      color: Colors.white,
                    ),
                  ),
                ),
                ...AppColors.drawingPalette.map((c) {
                  final sel = ui.selectedColor.toARGB32() == c.toARGB32();
                  return GestureDetector(
                    onTap: () {
                      uiCtrl.setColor(c);
                      ref
                          .read(canvasControllerProvider.notifier)
                          .applyColorToSelectedItem(c);
                      ref
                          .read(appSettingsProvider.notifier)
                          .recordRecentColor(c.toARGB32());
                    },
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 120),
                      width: sel ? 38 : 34,
                      height: sel ? 38 : 34,
                      margin: const EdgeInsets.only(right: 7),
                      decoration: BoxDecoration(
                        color: c,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: sel
                              ? AppColors.textPrimary
                              : (c == Colors.white
                                    ? AppColors.outline
                                    : Colors.white),
                          width: sel ? 3 : 2,
                        ),
                      ),
                    ),
                  );
                }),
              ],
            ),
          ),

          const SizedBox(height: 8),

          // Row 3: Main tools (no blocking popups for Fill or Shapes — draw directly!)
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _ToolButton(
                  icon: Icons.brush_rounded,
                  label: 'Brush',
                  active: ui.activeTool == StudioTool.brush,
                  color: AppColors.primary,
                  onTap: () => uiCtrl.setTool(StudioTool.brush),
                ),
                _ToolButton(
                  icon: Icons.format_color_fill_rounded,
                  label: 'Fill',
                  active: ui.activeTool == StudioTool.bucket,
                  color: AppColors.secondary,
                  onTap: () => uiCtrl.setTool(StudioTool.bucket),
                ),
                _ToolButton(
                  icon: Icons.cleaning_services_rounded,
                  label: 'Eraser',
                  active: ui.activeTool == StudioTool.eraser,
                  color: AppColors.tangerine,
                  onTap: () => uiCtrl.setTool(StudioTool.eraser),
                ),
                _ToolButton(
                  icon: Icons.interests_rounded,
                  label: 'Shapes',
                  active: ui.activeTool == StudioTool.shape,
                  color: AppColors.sky,
                  onTap: () => uiCtrl.setTool(StudioTool.shape),
                ),
                _ToolButton(
                  icon: Icons.emoji_emotions_rounded,
                  label: 'Stickers',
                  active: ui.activeTool == StudioTool.sticker,
                  color: AppColors.bubblegum,
                  onTap: () {
                    uiCtrl.setTool(StudioTool.sticker);
                    showStickerPickerSheet(context, ref);
                  },
                ),
                _ToolButton(
                  icon: Icons.title_rounded,
                  label: 'Text',
                  active: ui.activeTool == StudioTool.text,
                  color: AppColors.lime,
                  onTap: () {
                    uiCtrl.setTool(StudioTool.text);
                    showTextEditorDialog(context, ref);
                  },
                ),
                _ToolButton(
                  icon: Icons.zoom_in_rounded,
                  label: 'Zoom',
                  active: ui.activeTool == StudioTool.pan,
                  color: AppColors.accentDark,
                  onTap: () => uiCtrl.setTool(
                    ui.activeTool == StudioTool.pan
                        ? StudioTool.brush
                        : StudioTool.pan,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _InlineShapeIconPainter extends CustomPainter {
  const _InlineShapeIconPainter({
    required this.type,
    required this.color,
    required this.filled,
  });

  final ShapeType type;
  final Color color;
  final bool filled;

  @override
  void paint(Canvas canvas, Size size) {
    ShapeRenderer.drawShape(
      canvas,
      CanvasShapeItem(
        id: 'icon',
        type: type,
        cx: size.width * 0.5,
        cy: size.height * 0.5,
        width: size.width * 0.9,
        height: size.height * 0.9,
        colorValue: color.toARGB32(),
        strokeWidth: 2.2,
        filled: filled,
      ),
    );
  }

  @override
  bool shouldRepaint(covariant _InlineShapeIconPainter oldDelegate) =>
      oldDelegate.type != type ||
      oldDelegate.color != color ||
      oldDelegate.filled != filled;
}

class _ToolButton extends StatelessWidget {
  const _ToolButton({
    required this.icon,
    required this.label,
    required this.active,
    required this.color,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool active;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 6),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 140),
          width: 64,
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            color: active ? color : AppColors.surfaceSoft,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: active ? color : Colors.transparent,
              width: 1.5,
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 24, color: active ? Colors.white : color),
              const SizedBox(height: 2),
              Text(
                label,
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w800,
                  color: active ? Colors.white : AppColors.textPrimary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
