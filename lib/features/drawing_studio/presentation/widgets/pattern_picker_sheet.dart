import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../shared/models/canvas_models.dart';
import '../../application/studio_ui_controller.dart';

Future<void> showPatternPickerSheet(BuildContext context, WidgetRef ref) {
  return showModalBottomSheet<void>(
    context: context,
    backgroundColor: AppColors.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
    ),
    builder: (_) => const _PatternPickerSheet(),
  );
}

class _PatternPickerSheet extends ConsumerWidget {
  const _PatternPickerSheet();

  static const _patterns = [
    (FillPatternType.solid, 'Solid', '🎨'),
    (FillPatternType.gradient, 'Gradient', '🌅'),
    (FillPatternType.rainbow, 'Rainbow', '🌈'),
    (FillPatternType.polkaDots, 'Dots', '⚪'),
    (FillPatternType.stripes, 'Stripes', '🦓'),
    (FillPatternType.stars, 'Stars', '⭐'),
    (FillPatternType.hearts, 'Hearts', '💖'),
    (FillPatternType.checkerboard, 'Checks', '🏁'),
    (FillPatternType.glitter, 'Glitter', '✨'),
    (FillPatternType.animalSpots, 'Spots', '🐆'),
    (FillPatternType.geometric, 'Diamond', '🔷'),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selected =
        ref.watch(studioUiProvider.select((s) => s.selectedPattern));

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
            const Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'Magic Bucket Fill Patterns',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
              ),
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
              itemCount: _patterns.length,
              itemBuilder: (ctx, i) {
                final (type, label, emoji) = _patterns[i];
                final isSelected = selected == type;
                return InkWell(
                  borderRadius: BorderRadius.circular(18),
                  onTap: () {
                    ref.read(studioUiProvider.notifier).setPattern(type);
                    Navigator.of(ctx).pop();
                  },
                  child: Container(
                    decoration: BoxDecoration(
                      color: isSelected
                          ? AppColors.primary.withValues(alpha: 0.14)
                          : AppColors.surfaceSoft,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(
                        color: isSelected ? AppColors.primary : AppColors.outline,
                        width: isSelected ? 2.5 : 1,
                      ),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(4),
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(emoji, style: const TextStyle(fontSize: 26)),
                            const SizedBox(height: 4),
                            Text(
                              label,
                              style: const TextStyle(
                                fontSize: 12,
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
