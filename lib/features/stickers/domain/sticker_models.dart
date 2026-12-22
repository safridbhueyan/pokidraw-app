import 'package:material_ui/material_ui.dart';

class StickerCategory {
  const StickerCategory({
    required this.id,
    required this.title,
    required this.icon,
    required this.color,
    required this.items,
  });

  final String id;
  final String title;
  final IconData icon;
  final Color color;
  final List<StickerDef> items;
}

class StickerDef {
  const StickerDef({
    required this.id,
    required this.label,
    required this.glyph,
    required this.bgColor,
  });

  final String id;
  final String label;
  final String glyph;
  final Color bgColor;
}
