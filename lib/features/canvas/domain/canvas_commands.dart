import '../../../shared/models/canvas_models.dart';

/// Base command interface for memory-efficient undo/redo.
/// Never stores full canvas bitmaps — only compact immutable operation records.
abstract class CanvasCommand {
  const CanvasCommand();

  CanvasDocument apply(CanvasDocument doc);
  CanvasDocument revert(CanvasDocument doc);
}

class AddStrokeCommand extends CanvasCommand {
  const AddStrokeCommand(this.stroke);
  final DrawingStroke stroke;

  @override
  CanvasDocument apply(CanvasDocument doc) =>
      doc.copyWith(strokes: [...doc.strokes, stroke]);

  @override
  CanvasDocument revert(CanvasDocument doc) =>
      doc.copyWith(strokes: doc.strokes.where((s) => s.id != stroke.id).toList());
}

class AddFillCommand extends CanvasCommand {
  const AddFillCommand(this.fill);
  final FloodFillRecord fill;

  @override
  CanvasDocument apply(CanvasDocument doc) =>
      doc.copyWith(fills: [...doc.fills, fill]);

  @override
  CanvasDocument revert(CanvasDocument doc) =>
      doc.copyWith(fills: doc.fills.where((f) => f.id != fill.id).toList());
}

class AddShapeCommand extends CanvasCommand {
  const AddShapeCommand(this.shape);
  final CanvasShapeItem shape;

  @override
  CanvasDocument apply(CanvasDocument doc) =>
      doc.copyWith(shapes: [...doc.shapes, shape]);

  @override
  CanvasDocument revert(CanvasDocument doc) =>
      doc.copyWith(shapes: doc.shapes.where((s) => s.id != shape.id).toList());
}

class UpdateShapeCommand extends CanvasCommand {
  const UpdateShapeCommand({required this.before, required this.after});
  final CanvasShapeItem before;
  final CanvasShapeItem after;

  @override
  CanvasDocument apply(CanvasDocument doc) => doc.copyWith(
        shapes: doc.shapes.map((s) => s.id == after.id ? after : s).toList(),
      );

  @override
  CanvasDocument revert(CanvasDocument doc) => doc.copyWith(
        shapes: doc.shapes.map((s) => s.id == before.id ? before : s).toList(),
      );
}

class RemoveShapeCommand extends CanvasCommand {
  const RemoveShapeCommand(this.shape);
  final CanvasShapeItem shape;

  @override
  CanvasDocument apply(CanvasDocument doc) =>
      doc.copyWith(shapes: doc.shapes.where((s) => s.id != shape.id).toList());

  @override
  CanvasDocument revert(CanvasDocument doc) =>
      doc.copyWith(shapes: [...doc.shapes, shape]);
}

class AddStickerCommand extends CanvasCommand {
  const AddStickerCommand(this.sticker);
  final CanvasStickerItem sticker;

  @override
  CanvasDocument apply(CanvasDocument doc) =>
      doc.copyWith(stickers: [...doc.stickers, sticker]);

  @override
  CanvasDocument revert(CanvasDocument doc) => doc.copyWith(
        stickers: doc.stickers.where((s) => s.id != sticker.id).toList(),
      );
}

class UpdateStickerCommand extends CanvasCommand {
  const UpdateStickerCommand({required this.before, required this.after});
  final CanvasStickerItem before;
  final CanvasStickerItem after;

  @override
  CanvasDocument apply(CanvasDocument doc) => doc.copyWith(
        stickers:
            doc.stickers.map((s) => s.id == after.id ? after : s).toList(),
      );

  @override
  CanvasDocument revert(CanvasDocument doc) => doc.copyWith(
        stickers:
            doc.stickers.map((s) => s.id == before.id ? before : s).toList(),
      );
}

class RemoveStickerCommand extends CanvasCommand {
  const RemoveStickerCommand(this.sticker);
  final CanvasStickerItem sticker;

  @override
  CanvasDocument apply(CanvasDocument doc) => doc.copyWith(
        stickers: doc.stickers.where((s) => s.id != sticker.id).toList(),
      );

  @override
  CanvasDocument revert(CanvasDocument doc) =>
      doc.copyWith(stickers: [...doc.stickers, sticker]);
}

class AddTextCommand extends CanvasCommand {
  const AddTextCommand(this.textItem);
  final CanvasTextItem textItem;

  @override
  CanvasDocument apply(CanvasDocument doc) =>
      doc.copyWith(texts: [...doc.texts, textItem]);

  @override
  CanvasDocument revert(CanvasDocument doc) =>
      doc.copyWith(texts: doc.texts.where((t) => t.id != textItem.id).toList());
}

class UpdateTextCommand extends CanvasCommand {
  const UpdateTextCommand({required this.before, required this.after});
  final CanvasTextItem before;
  final CanvasTextItem after;

  @override
  CanvasDocument apply(CanvasDocument doc) => doc.copyWith(
        texts: doc.texts.map((t) => t.id == after.id ? after : t).toList(),
      );

  @override
  CanvasDocument revert(CanvasDocument doc) => doc.copyWith(
        texts: doc.texts.map((t) => t.id == before.id ? before : t).toList(),
      );
}

class RemoveTextCommand extends CanvasCommand {
  const RemoveTextCommand(this.textItem);
  final CanvasTextItem textItem;

  @override
  CanvasDocument apply(CanvasDocument doc) =>
      doc.copyWith(texts: doc.texts.where((t) => t.id != textItem.id).toList());

  @override
  CanvasDocument revert(CanvasDocument doc) =>
      doc.copyWith(texts: [...doc.texts, textItem]);
}

class ChangeBackgroundCommand extends CanvasCommand {
  const ChangeBackgroundCommand({required this.before, required this.after});
  final int before;
  final int after;

  @override
  CanvasDocument apply(CanvasDocument doc) =>
      doc.copyWith(backgroundColorValue: after);

  @override
  CanvasDocument revert(CanvasDocument doc) =>
      doc.copyWith(backgroundColorValue: before);
}

class ResetCanvasCommand extends CanvasCommand {
  const ResetCanvasCommand({required this.previous});
  final CanvasDocument previous;

  @override
  CanvasDocument apply(CanvasDocument doc) => doc.copyWith(
        strokes: const [],
        fills: const [],
        shapes: const [],
        stickers: const [],
        texts: const [],
      );

  @override
  CanvasDocument revert(CanvasDocument doc) => previous;
}
