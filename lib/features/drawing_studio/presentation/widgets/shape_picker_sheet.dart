import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../shared/models/canvas_models.dart';
import '../../../canvas/application/canvas_controller.dart';
import '../../application/studio_ui_controller.dart';
import '../shape_renderer.dart';

Future<void> showShapePickerSheet(BuildContext context, WidgetRef ref) {
  return showModalBottomSheet<void>(
    context: context,
    backgroundColor: AppColors.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
    ),
    builder: (_) => const _ShapePickerSheet(),
  );
}

class _ShapePickerSheet extends ConsumerWidget {
  const _ShapePickerSheet();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ui = ref.watch(studioUiProvider);

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 44,
              height: 5,
              decoration: BoxDecoration(
                color: AppColors.outline,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                const Text(
                  'Add a Shape',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
                ),
                const Spacer(),
                FilterChip(
                  label: Text(ui.shapeFilled ? 'Filled' : 'Outline'),
                  selected: ui.shapeFilled,
                  onSelected: (_) =>
                      ref.read(studioUiProvider.notifier).toggleShapeFilled(),
                ),
              ],
            ),
            const SizedBox(height: 12),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 4,
                mainAxisSpacing: 10,
                crossAxisSpacing: 10,
                childAspectRatio: 0.95,
              ),
              itemCount: ShapeType.values.length,
              itemBuilder: (ctx, i) {
                final type = ShapeType.values[i];
                return InkWell(
                  borderRadius: BorderRadius.circular(18),
                  onTap: () {
                    ref.read(studioUiProvider.notifier).setShape(type);
                    ref.read(canvasControllerProvider.notifier).addShape(
                          type: type,
                          color: ui.selectedColor,
                          filled: ui.shapeFilled,
                        );
                    Navigator.of(ctx).pop();
                  },
                  child: Container(
                    decoration: BoxDecoration(
                      color: AppColors.surfaceSoft,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: AppColors.outline),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(4),
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            SizedBox(
                              width: 34,
                              height: 34,
                              child: CustomPaint(
                                painter: _ShapePreviewPainter(
                                  type: type,
                                  color: ui.selectedColor,
                                  filled: ui.shapeFilled,
                                ),
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              ShapeRenderer.labelFor(type),
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _ShapePreviewPainter extends CustomPainter {
  const _ShapePreviewPainter({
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
        id: 'preview',
        type: type,
        cx: size.width * 0.5,
        cy: size.height * 0.5,
        width: size.width * 0.85,
        height: size.height * 0.85,
        colorValue: color.toARGB32(),
        strokeWidth: 3.5,
        filled: filled,
      ),
    );
  }

  @override
  bool shouldRepaint(covariant _ShapePreviewPainter oldDelegate) =>
      oldDelegate.type != type ||
      oldDelegate.color != color ||
      oldDelegate.filled != filled;
}
