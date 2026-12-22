import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_colors.dart';
import '../../../core/widgets/bouncy_button.dart';
import '../../../shared/models/canvas_models.dart';
import '../../canvas/application/canvas_controller.dart';
import '../../drawing_studio/application/studio_ui_controller.dart';
import '../../drawing_studio/presentation/drawing_studio_screen.dart';
import '../data/tutorial_catalog.dart';

class TutorialsScreen extends ConsumerWidget {
  const TutorialsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(title: const Text('Drawing Tutorials')),
      body: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: TutorialCatalog.all.length,
        separatorBuilder: (_, _) => const SizedBox(height: 14),
        itemBuilder: (ctx, i) {
          final tut = TutorialCatalog.all[i];
          return BouncyButton(
            onTap: () {
              ref.read(studioUiProvider.notifier).setTool(StudioTool.brush);
              ref.read(studioUiProvider.notifier).setBrush(BrushType.normalPencil);
              ref.read(studioUiProvider.notifier).setColor(const Color(0xFF1F1F24));
              ref.read(canvasControllerProvider.notifier).newBlankCanvas(
                    title: tut.title,
                    tutorialOverlayId: tut.id,
                    tutorialStepIndex: 0,
                  );
              Navigator.of(ctx).push(
                MaterialPageRoute(builder: (_) => const DrawingStudioScreen()),
              );
            },
            child: Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: tut.color.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(24),
                border: Border.all(
                  color: tut.color.withValues(alpha: 0.45),
                  width: 2,
                ),
              ),
              child: Row(
                children: [
                  Container(
                    width: 68,
                    height: 68,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Center(
                      child: Text(
                        tut.emoji,
                        style: const TextStyle(fontSize: 38),
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          tut.title,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${tut.steps.length} fun steps • ${tut.difficulty}',
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Icon(
                    Icons.arrow_forward_ios_rounded,
                    color: tut.color,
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
