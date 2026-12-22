import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_colors.dart';
import '../../../core/widgets/bouncy_button.dart';
import '../../../shared/models/canvas_models.dart';
import '../../canvas/application/canvas_controller.dart';
import '../../drawing_studio/application/studio_ui_controller.dart';
import '../../drawing_studio/presentation/drawing_studio_screen.dart';
import '../../settings/application/settings_controller.dart';
import '../../tutorials/presentation/tutorials_screen.dart';
import '../data/activity_catalog.dart';

class ActivitiesScreen extends ConsumerWidget {
  const ActivitiesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final completed =
        ref.watch(appSettingsProvider.select((s) => s.completedChallenges));

    return Scaffold(
      appBar: AppBar(title: const Text('Creative Activities')),
      body: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: ActivityCatalog.all.length,
        separatorBuilder: (_, _) => const SizedBox(height: 12),
        itemBuilder: (ctx, i) {
          final act = ActivityCatalog.all[i];
          final isDone = completed.contains(act.id);

          return BouncyButton(
            onTap: () async {
              ref
                  .read(appSettingsProvider.notifier)
                  .markChallengeCompleted(act.id);

              if (act.kind == 'tutorial') {
                Navigator.of(ctx).push(
                  MaterialPageRoute(builder: (_) => const TutorialsScreen()),
                );
              } else if (act.kind == 'coloring' && act.coloringMotif != null) {
                ref.read(studioUiProvider.notifier).setTool(StudioTool.bucket);
                ref
                    .read(canvasControllerProvider.notifier)
                    .openColoringPage(act.coloringMotif!);
                Navigator.of(ctx).push(
                  MaterialPageRoute(
                    builder: (_) => const DrawingStudioScreen(),
                  ),
                );
              } else {
                ref.read(studioUiProvider.notifier).setTool(StudioTool.brush);
                if (act.id == 'act_rainbow') {
                  ref
                      .read(studioUiProvider.notifier)
                      .setBrush(BrushType.rainbow);
                } else if (act.id == 'act_missing_half') {
                  ref
                      .read(studioUiProvider.notifier)
                      .setGuide(CanvasGuideType.symmetryVertical);
                } else {
                  ref
                      .read(studioUiProvider.notifier)
                      .setGuide(CanvasGuideType.none);
                }
                ref.read(canvasControllerProvider.notifier).newBlankCanvas(
                      title: act.title,
                      activityId: act.id,
                    );
                Navigator.of(ctx).push(
                  MaterialPageRoute(
                    builder: (_) => const DrawingStudioScreen(),
                  ),
                );
                if (act.promptHint != null && ctx.mounted) {
                  ScaffoldMessenger.of(ctx).showSnackBar(
                    SnackBar(content: Text(act.promptHint!)),
                  );
                }
              }
            },
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(22),
                border: Border.all(
                  color: act.color.withValues(alpha: 0.45),
                  width: 2,
                ),
              ),
              child: Row(
                children: [
                  Container(
                    width: 58,
                    height: 58,
                    decoration: BoxDecoration(
                      color: act.color.withValues(alpha: 0.16),
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: Center(
                      child: Text(
                        act.emoji,
                        style: const TextStyle(fontSize: 30),
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          act.title,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          act.subtitle,
                          style: const TextStyle(
                            fontSize: 13,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Icon(
                    isDone
                        ? Icons.check_circle_rounded
                        : Icons.play_circle_fill_rounded,
                    color: isDone ? AppColors.success : act.color,
                    size: 32,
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
