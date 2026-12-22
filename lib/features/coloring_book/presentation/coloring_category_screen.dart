import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_colors.dart';
import '../../../core/widgets/bouncy_button.dart';
import '../../../shared/models/canvas_models.dart';
import '../../canvas/application/canvas_controller.dart';
import '../../drawing_studio/application/studio_ui_controller.dart';
import '../../drawing_studio/presentation/drawing_studio_screen.dart';
import '../domain/coloring_models.dart';
import 'coloring_illustration_painter.dart';

class ColoringCategoryScreen extends ConsumerWidget {
  const ColoringCategoryScreen({super.key, required this.category});

  final ColoringCategory category;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(title: Text(category.title)),
      body: GridView.builder(
        padding: const EdgeInsets.all(16),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          mainAxisSpacing: 16,
          crossAxisSpacing: 16,
          childAspectRatio: 0.88,
        ),
        itemCount: category.pages.length,
        itemBuilder: (ctx, i) {
          final page = category.pages[i];
          return BouncyButton(
            onTap: () {
              ref.read(studioUiProvider.notifier).setTool(StudioTool.bucket);
              ref
                  .read(canvasControllerProvider.notifier)
                  .openColoringPage(page.id);
              Navigator.of(ctx).push(
                MaterialPageRoute(
                  builder: (_) => const DrawingStudioScreen(),
                ),
              );
            },
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: AppColors.outline, width: 2),
                boxShadow: [
                  BoxShadow(
                    color: category.color.withValues(alpha: 0.14),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                children: [
                  Expanded(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(16),
                      child: Container(
                        color: Colors.white,
                        width: double.infinity,
                        child: CustomPaint(
                          painter: ColoringIllustrationPainter(
                            motif: page.motif,
                            strokeScale: 1.2,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    page.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
