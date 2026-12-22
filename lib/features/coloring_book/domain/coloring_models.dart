import 'package:material_ui/material_ui.dart';

class ColoringCategory {
  const ColoringCategory({
    required this.id,
    required this.title,
    required this.icon,
    required this.color,
    required this.pages,
  });

  final String id;
  final String title;
  final IconData icon;
  final Color color;
  final List<ColoringPageItem> pages;
}

class ColoringPageItem {
  const ColoringPageItem({
    required this.id,
    required this.categoryId,
    required this.title,
    required this.motif,
    this.difficulty = 1,
  });

  final String id;
  final String categoryId;
  final String title;

  /// Vector illustration template identifier rendered cleanly in crisp black ink.
  final String motif;
  final int difficulty; // 1 easy, 2 medium, 3 detailed
}
