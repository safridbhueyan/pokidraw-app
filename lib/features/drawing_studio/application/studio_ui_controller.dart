import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../shared/models/canvas_models.dart';
import '../../brush_engine/domain/brush_types.dart';

class StudioUiState {
  const StudioUiState({
    this.activeTool = StudioTool.brush,
    this.selectedBrush = BrushType.paintbrush,
    this.selectedColor = const Color(0xFFFF6B6B),
    this.secondaryColor = const Color(0xFFFFD93D),
    this.brushSize = 16.0,
    this.brushOpacity = 1.0,
    this.selectedPattern = FillPatternType.solid,
    this.selectedShape = ShapeType.star,
    this.shapeFilled = true,
    this.guideType = CanvasGuideType.none,
    this.immersiveMode = false,
  });

  final StudioTool activeTool;
  final BrushType selectedBrush;
  final Color selectedColor;
  final Color secondaryColor;
  final double brushSize;
  final double brushOpacity;
  final FillPatternType selectedPattern;
  final ShapeType selectedShape;
  final bool shapeFilled;
  final CanvasGuideType guideType;
  final bool immersiveMode;

  StudioUiState copyWith({
    StudioTool? activeTool,
    BrushType? selectedBrush,
    Color? selectedColor,
    Color? secondaryColor,
    double? brushSize,
    double? brushOpacity,
    FillPatternType? selectedPattern,
    ShapeType? selectedShape,
    bool? shapeFilled,
    CanvasGuideType? guideType,
    bool? immersiveMode,
  }) {
    return StudioUiState(
      activeTool: activeTool ?? this.activeTool,
      selectedBrush: selectedBrush ?? this.selectedBrush,
      selectedColor: selectedColor ?? this.selectedColor,
      secondaryColor: secondaryColor ?? this.secondaryColor,
      brushSize: brushSize ?? this.brushSize,
      brushOpacity: brushOpacity ?? this.brushOpacity,
      selectedPattern: selectedPattern ?? this.selectedPattern,
      selectedShape: selectedShape ?? this.selectedShape,
      shapeFilled: shapeFilled ?? this.shapeFilled,
      guideType: guideType ?? this.guideType,
      immersiveMode: immersiveMode ?? this.immersiveMode,
    );
  }
}

class StudioUiController extends Notifier<StudioUiState> {
  @override
  StudioUiState build() => const StudioUiState();

  void setTool(StudioTool tool) {
    state = state.copyWith(activeTool: tool);
  }

  void setBrush(BrushType brush) {
    final meta = BrushCatalog.metaFor(brush);
    state = state.copyWith(
      selectedBrush: brush,
      brushSize: meta.defaultSize,
      brushOpacity: meta.defaultOpacity,
      activeTool: StudioTool.brush,
    );
  }

  void setColor(Color color) {
    state = state.copyWith(selectedColor: color);
  }

  void setSecondaryColor(Color color) {
    state = state.copyWith(secondaryColor: color);
  }

  void setBrushSize(double size) {
    state = state.copyWith(brushSize: size.clamp(2.0, 64.0));
  }

  void setBrushOpacity(double opacity) {
    state = state.copyWith(brushOpacity: opacity.clamp(0.1, 1.0));
  }

  void setPattern(FillPatternType pattern) {
    state = state.copyWith(
      selectedPattern: pattern,
      activeTool: StudioTool.bucket,
    );
  }

  void setShape(ShapeType shape) {
    state = state.copyWith(selectedShape: shape);
  }

  void toggleShapeFilled() {
    state = state.copyWith(shapeFilled: !state.shapeFilled);
  }

  void cycleGuide() {
    final values = CanvasGuideType.values;
    final next = values[(values.indexOf(state.guideType) + 1) % values.length];
    state = state.copyWith(guideType: next);
  }

  void setGuide(CanvasGuideType guide) {
    state = state.copyWith(guideType: guide);
  }

  void toggleImmersiveMode() {
    state = state.copyWith(immersiveMode: !state.immersiveMode);
  }
}

final studioUiProvider =
    NotifierProvider<StudioUiController, StudioUiState>(StudioUiController.new);
