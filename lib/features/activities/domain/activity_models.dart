import 'package:material_ui/material_ui.dart';

class CreativeActivity {
  const CreativeActivity({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.emoji,
    required this.color,
    required this.kind,
    this.coloringMotif,
    this.promptHint,
  });

  final String id;
  final String title;
  final String subtitle;
  final String emoji;
  final Color color;
  final String kind; // 'coloring', 'drawing', 'tutorial', 'trace'
  final String? coloringMotif;
  final String? promptHint;
}
