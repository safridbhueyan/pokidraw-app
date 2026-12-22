import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../canvas/application/canvas_controller.dart';

Future<void> showBackgroundPickerSheet(BuildContext context, WidgetRef ref) {
  return showModalBottomSheet<void>(
    context: context,
    backgroundColor: AppColors.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
    ),
    builder: (ctx) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 44,
                height: 5,
                decoration: BoxDecoration(
                  color: AppColors.outline,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              'Canvas Background',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 14),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: AppColors.canvasBackgrounds.map((color) {
                final isTransparent = color.a == 0;
                return GestureDetector(
                  onTap: () {
                    ref
                        .read(canvasControllerProvider.notifier)
                        .setBackgroundColor(color);
                    Navigator.of(ctx).pop();
                  },
                  child: Container(
                    width: 60,
                    height: 60,
                    decoration: BoxDecoration(
                      color: isTransparent ? Colors.grey.shade200 : color,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: AppColors.outline, width: 2),
                    ),
                    child: isTransparent
                        ? const Icon(Icons.grid_on_rounded, color: AppColors.textSecondary)
                        : null,
                  ),
                );
              }).toList(),
            ),
          ],
        ),
      ),
    ),
  );
}
