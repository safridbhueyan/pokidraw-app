import 'package:material_ui/material_ui.dart';

import '../../../shared/models/canvas_models.dart';

class BrushMeta {
  const BrushMeta({
    required this.type,
    required this.label,
    required this.icon,
    required this.defaultSize,
    required this.defaultOpacity,
  });

  final BrushType type;
  final String label;
  final IconData icon;
  final double defaultSize;
  final double defaultOpacity;
}

abstract final class BrushCatalog {
  static const List<BrushMeta> all = [
    BrushMeta(
      type: BrushType.paintbrush,
      label: 'Brush',
      icon: Icons.brush_rounded,
      defaultSize: 16,
      defaultOpacity: 1.0,
    ),
    BrushMeta(
      type: BrushType.normalPencil,
      label: 'Pencil',
      icon: Icons.edit_rounded,
      defaultSize: 6,
      defaultOpacity: 0.92,
    ),
    BrushMeta(
      type: BrushType.softPencil,
      label: 'Soft',
      icon: Icons.create_outlined,
      defaultSize: 10,
      defaultOpacity: 0.55,
    ),
    BrushMeta(
      type: BrushType.crayon,
      label: 'Crayon',
      icon: Icons.gesture_rounded,
      defaultSize: 18,
      defaultOpacity: 0.85,
    ),
    BrushMeta(
      type: BrushType.marker,
      label: 'Marker',
      icon: Icons.border_color_rounded,
      defaultSize: 24,
      defaultOpacity: 0.7,
    ),
    BrushMeta(
      type: BrushType.watercolor,
      label: 'Water',
      icon: Icons.water_drop_rounded,
      defaultSize: 30,
      defaultOpacity: 0.38,
    ),
    BrushMeta(
      type: BrushType.calligraphy,
      label: 'Ribbon',
      icon: Icons.draw_rounded,
      defaultSize: 18,
      defaultOpacity: 0.95,
    ),
    BrushMeta(
      type: BrushType.neon,
      label: 'Neon',
      icon: Icons.bolt_rounded,
      defaultSize: 14,
      defaultOpacity: 1.0,
    ),
    BrushMeta(
      type: BrushType.spray,
      label: 'Spray',
      icon: Icons.blur_on_rounded,
      defaultSize: 28,
      defaultOpacity: 0.75,
    ),
    BrushMeta(
      type: BrushType.rainbow,
      label: 'Rainbow',
      icon: Icons.looks_rounded,
      defaultSize: 18,
      defaultOpacity: 1.0,
    ),
    BrushMeta(
      type: BrushType.glitter,
      label: 'Glitter',
      icon: Icons.auto_awesome_rounded,
      defaultSize: 20,
      defaultOpacity: 0.95,
    ),
    BrushMeta(
      type: BrushType.pixel,
      label: 'Pixel',
      icon: Icons.grid_4x4_rounded,
      defaultSize: 16,
      defaultOpacity: 1.0,
    ),
  ];

  static BrushMeta metaFor(BrushType type) {
    return all.firstWhere(
      (b) => b.type == type,
      orElse: () => all.first,
    );
  }
}
