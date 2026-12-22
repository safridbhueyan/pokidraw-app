import 'dart:typed_data';

import '../../../shared/models/canvas_models.dart';

/// Input payload passed to the background isolate for boundary-aware flood fill.
class FloodFillTask {
  const FloodFillTask({
    required this.outlineRgba,
    required this.fillLayerRgba,
    required this.width,
    required this.height,
    required this.startX,
    required this.startY,
    required this.colorValue,
    required this.secondaryColorValue,
    required this.patternType,
    required this.tolerance,
  });

  /// RGBA pixels of the black-outline guide layer (or empty white canvas).
  final Uint8List outlineRgba;

  /// RGBA pixels of the current fill layer where filled colors are written.
  final Uint8List fillLayerRgba;

  final int width;
  final int height;
  final int startX;
  final int startY;
  final int colorValue;
  final int secondaryColorValue;
  final FillPatternType patternType;
  final int tolerance;
}

class FloodFillResult {
  const FloodFillResult({
    required this.updatedFillRgba,
    required this.filledPixels,
  });

  final Uint8List updatedFillRgba;
  final int filledPixels;
}
