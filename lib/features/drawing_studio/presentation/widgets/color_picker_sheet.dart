import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../canvas/application/canvas_controller.dart';
import '../../../settings/application/settings_controller.dart';
import '../../application/studio_ui_controller.dart';

/// Kid-friendly color picker with preset palette, recent colors, and HSV sliders.
Future<void> showColorPickerSheet(BuildContext context, WidgetRef ref) {
  return showModalBottomSheet<void>(
    context: context,
    backgroundColor: AppColors.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
    ),
    isScrollControlled: true,
    builder: (ctx) => const _ColorPickerSheet(),
  );
}

class _ColorPickerSheet extends ConsumerWidget {
  const _ColorPickerSheet();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final current = ref.watch(studioUiProvider.select((s) => s.selectedColor));
    final recent =
        ref.watch(appSettingsProvider.select((s) => s.recentColors));
    final hsv = HSVColor.fromColor(current);

    void pick(Color c, {bool saveRecent = true}) {
      ref.read(studioUiProvider.notifier).setColor(c);
      ref.read(canvasControllerProvider.notifier).applyColorToSelectedItem(c);
      if (saveRecent) {
        ref.read(appSettingsProvider.notifier).recordRecentColor(c.toARGB32());
      }
    }

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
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
            const SizedBox(height: 14),
            Row(
              children: [
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: current,
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 3),
                    boxShadow: [
                      BoxShadow(
                        color: current.withValues(alpha: 0.4),
                        blurRadius: 8,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                const Text(
                  'Pick a Color',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
                ),
                const Spacer(),
                TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('Done'),
                ),
              ],
            ),
            const SizedBox(height: 14),
            if (recent.isNotEmpty) ...[
              const Text(
                'Recent Colors',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 8),
              SizedBox(
                height: 44,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: recent.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 8),
                  itemBuilder: (_, i) {
                    final c = Color(recent[i]);
                    final selected = c.toARGB32() == current.toARGB32();
                    return GestureDetector(
                      onTap: () => pick(c),
                      child: Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: c,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: selected ? AppColors.textPrimary : Colors.white,
                            width: selected ? 3.5 : 2,
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 14),
            ],
            const Text(
              'Rainbow Palette',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: AppColors.drawingPalette.map((c) {
                final selected = c.toARGB32() == current.toARGB32();
                return GestureDetector(
                  onTap: () => pick(c),
                  child: Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      color: c,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: selected
                            ? AppColors.textPrimary
                            : (c == Colors.white ? AppColors.outline : Colors.white),
                        width: selected ? 3.5 : 2,
                      ),
                      boxShadow: selected
                          ? [
                              BoxShadow(
                                color: c.withValues(alpha: 0.45),
                                blurRadius: 8,
                              ),
                            ]
                          : null,
                    ),
                    child: selected
                        ? Icon(
                            Icons.check_rounded,
                            size: 20,
                            color: c.computeLuminance() > 0.6
                                ? AppColors.textPrimary
                                : Colors.white,
                          )
                        : null,
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 16),
            const Text(
              'Custom Color Mixer',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 6),
            Row(
              children: [
                const SizedBox(width: 52, child: Text('Hue')),
                Expanded(
                  child: Slider(
                    value: hsv.hue,
                    min: 0,
                    max: 360,
                    activeColor: current,
                    onChanged: (v) =>
                        pick(hsv.withHue(v).toColor(), saveRecent: false),
                    onChangeEnd: (v) =>
                        pick(hsv.withHue(v).toColor(), saveRecent: true),
                  ),
                ),
              ],
            ),
            Row(
              children: [
                const SizedBox(width: 52, child: Text('Bright')),
                Expanded(
                  child: Slider(
                    value: hsv.value,
                    min: 0.15,
                    max: 1.0,
                    activeColor: current,
                    onChanged: (v) =>
                        pick(hsv.withValue(v).toColor(), saveRecent: false),
                    onChangeEnd: (v) =>
                        pick(hsv.withValue(v).toColor(), saveRecent: true),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
