import 'package:material_ui/material_ui.dart';

class TutorialStep {
  const TutorialStep({
    required this.title,
    required this.instruction,
  });

  final String title;
  final String instruction;
}

class DrawingTutorial {
  const DrawingTutorial({
    required this.id,
    required this.title,
    required this.emoji,
    required this.color,
    required this.difficulty,
    required this.steps,
  });

  final String id;
  final String title;
  final String emoji;
  final Color color;
  final String difficulty;
  final List<TutorialStep> steps;
}
