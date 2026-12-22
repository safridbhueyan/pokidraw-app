import 'dart:ui';

/// The top-level active studio tool.
enum StudioTool {
  brush,
  eraser,
  bucket,
  shape,
  sticker,
  text,
  pan,
}

/// All 12 supported drawing brushes in Little Artist.
enum BrushType {
  normalPencil,
  softPencil,
  crayon,
  marker,
  paintbrush,
  watercolor,
  calligraphy,
  neon,
  spray,
  rainbow,
  glitter,
  pixel,
}

/// Supported geometric shapes.
enum ShapeType {
  circle,
  rectangle,
  square,
  triangle,
  star,
  heart,
  oval,
  polygon,
  line,
  dottedLine,
  arrow,
}

/// Creative fill modes for the flood-fill bucket tool.
enum FillPatternType {
  solid,
  gradient,
  rainbow,
  polkaDots,
  stripes,
  stars,
  hearts,
  checkerboard,
  glitter,
  animalSpots,
  geometric,
}

/// Background guide overlays for the drawing studio.
enum CanvasGuideType {
  none,
  grid,
  dots,
  symmetryVertical,
}

/// Immutable point with normalized pressure (0.1 - 1.0).
class StrokePoint {
  const StrokePoint({
    required this.x,
    required this.y,
    this.pressure = 0.6,
  });

  final double x;
  final double y;
  final double pressure;

  Offset toOffset() => Offset(x, y);

  Map<String, dynamic> toJson() => {
        'x': x,
        'y': y,
        'p': pressure,
      };

  factory StrokePoint.fromJson(Map<String, dynamic> json) => StrokePoint(
        x: (json['x'] as num).toDouble(),
        y: (json['y'] as num).toDouble(),
        pressure: (json['p'] as num?)?.toDouble() ?? 0.6,
      );
}

/// Immutable freehand stroke record for vector rendering & undo/redo.
class DrawingStroke {
  const DrawingStroke({
    required this.id,
    required this.points,
    required this.colorValue,
    required this.size,
    required this.opacity,
    required this.brushType,
    this.isEraser = false,
  });

  final String id;
  final List<StrokePoint> points;
  final int colorValue;
  final double size;
  final double opacity;
  final BrushType brushType;
  final bool isEraser;

  Color get color => Color(colorValue);

  DrawingStroke copyWith({
    String? id,
    List<StrokePoint>? points,
    int? colorValue,
    double? size,
    double? opacity,
    BrushType? brushType,
    bool? isEraser,
  }) {
    return DrawingStroke(
      id: id ?? this.id,
      points: points ?? this.points,
      colorValue: colorValue ?? this.colorValue,
      size: size ?? this.size,
      opacity: opacity ?? this.opacity,
      brushType: brushType ?? this.brushType,
      isEraser: isEraser ?? this.isEraser,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'pts': points.map((p) => p.toJson()).toList(),
        'c': colorValue,
        's': size,
        'o': opacity,
        'b': brushType.name,
        'e': isEraser,
      };

  factory DrawingStroke.fromJson(Map<String, dynamic> json) => DrawingStroke(
        id: json['id'] as String,
        points: (json['pts'] as List<dynamic>)
            .map((e) => StrokePoint.fromJson(Map<String, dynamic>.from(e as Map)))
            .toList(),
        colorValue: json['c'] as int,
        size: (json['s'] as num).toDouble(),
        opacity: (json['o'] as num).toDouble(),
        brushType: BrushType.values.firstWhere(
          (e) => e.name == json['b'],
          orElse: () => BrushType.paintbrush,
        ),
        isEraser: json['e'] as bool? ?? false,
      );
}

/// Interactive placed shape item.
class CanvasShapeItem {
  const CanvasShapeItem({
    required this.id,
    required this.type,
    required this.cx,
    required this.cy,
    required this.width,
    required this.height,
    required this.colorValue,
    this.strokeWidth = 6,
    this.filled = true,
    this.rotation = 0,
  });

  final String id;
  final ShapeType type;
  final double cx;
  final double cy;
  final double width;
  final double height;
  final int colorValue;
  final double strokeWidth;
  final bool filled;
  final double rotation;

  Color get color => Color(colorValue);
  Offset get center => Offset(cx, cy);

  CanvasShapeItem copyWith({
    String? id,
    ShapeType? type,
    double? cx,
    double? cy,
    double? width,
    double? height,
    int? colorValue,
    double? strokeWidth,
    bool? filled,
    double? rotation,
  }) {
    return CanvasShapeItem(
      id: id ?? this.id,
      type: type ?? this.type,
      cx: cx ?? this.cx,
      cy: cy ?? this.cy,
      width: width ?? this.width,
      height: height ?? this.height,
      colorValue: colorValue ?? this.colorValue,
      strokeWidth: strokeWidth ?? this.strokeWidth,
      filled: filled ?? this.filled,
      rotation: rotation ?? this.rotation,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        't': type.name,
        'cx': cx,
        'cy': cy,
        'w': width,
        'h': height,
        'c': colorValue,
        'sw': strokeWidth,
        'f': filled,
        'r': rotation,
      };

  factory CanvasShapeItem.fromJson(Map<String, dynamic> json) =>
      CanvasShapeItem(
        id: json['id'] as String,
        type: ShapeType.values.firstWhere(
          (e) => e.name == json['t'],
          orElse: () => ShapeType.circle,
        ),
        cx: (json['cx'] as num).toDouble(),
        cy: (json['cy'] as num).toDouble(),
        width: (json['w'] as num).toDouble(),
        height: (json['h'] as num).toDouble(),
        colorValue: json['c'] as int,
        strokeWidth: (json['sw'] as num?)?.toDouble() ?? 6,
        filled: json['f'] as bool? ?? true,
        rotation: (json['r'] as num?)?.toDouble() ?? 0,
      );
}

/// Interactive placed sticker item.
class CanvasStickerItem {
  const CanvasStickerItem({
    required this.id,
    required this.stickerId,
    required this.cx,
    required this.cy,
    this.scale = 1.0,
    this.rotation = 0.0,
    this.flipX = false,
    this.flipY = false,
  });

  final String id;
  final String stickerId;
  final double cx;
  final double cy;
  final double scale;
  final double rotation;
  final bool flipX;
  final bool flipY;

  Offset get center => Offset(cx, cy);

  CanvasStickerItem copyWith({
    String? id,
    String? stickerId,
    double? cx,
    double? cy,
    double? scale,
    double? rotation,
    bool? flipX,
    bool? flipY,
  }) {
    return CanvasStickerItem(
      id: id ?? this.id,
      stickerId: stickerId ?? this.stickerId,
      cx: cx ?? this.cx,
      cy: cy ?? this.cy,
      scale: scale ?? this.scale,
      rotation: rotation ?? this.rotation,
      flipX: flipX ?? this.flipX,
      flipY: flipY ?? this.flipY,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'sid': stickerId,
        'cx': cx,
        'cy': cy,
        'sc': scale,
        'r': rotation,
        'fx': flipX,
        'fy': flipY,
      };

  factory CanvasStickerItem.fromJson(Map<String, dynamic> json) =>
      CanvasStickerItem(
        id: json['id'] as String,
        stickerId: json['sid'] as String,
        cx: (json['cx'] as num).toDouble(),
        cy: (json['cy'] as num).toDouble(),
        scale: (json['sc'] as num?)?.toDouble() ?? 1.0,
        rotation: (json['r'] as num?)?.toDouble() ?? 0.0,
        flipX: json['fx'] as bool? ?? false,
        flipY: json['fy'] as bool? ?? false,
      );
}

/// Interactive placed text item.
class CanvasTextItem {
  const CanvasTextItem({
    required this.id,
    required this.text,
    required this.cx,
    required this.cy,
    required this.colorValue,
    this.fontSize = 48,
    this.fontFamily = 'Rounded',
    this.isBold = true,
    this.isItalic = false,
    this.rotation = 0.0,
  });

  final String id;
  final String text;
  final double cx;
  final double cy;
  final int colorValue;
  final double fontSize;
  final String fontFamily;
  final bool isBold;
  final bool isItalic;
  final double rotation;

  Color get color => Color(colorValue);
  Offset get center => Offset(cx, cy);

  CanvasTextItem copyWith({
    String? id,
    String? text,
    double? cx,
    double? cy,
    int? colorValue,
    double? fontSize,
    String? fontFamily,
    bool? isBold,
    bool? isItalic,
    double? rotation,
  }) {
    return CanvasTextItem(
      id: id ?? this.id,
      text: text ?? this.text,
      cx: cx ?? this.cx,
      cy: cy ?? this.cy,
      colorValue: colorValue ?? this.colorValue,
      fontSize: fontSize ?? this.fontSize,
      fontFamily: fontFamily ?? this.fontFamily,
      isBold: isBold ?? this.isBold,
      isItalic: isItalic ?? this.isItalic,
      rotation: rotation ?? this.rotation,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'txt': text,
        'cx': cx,
        'cy': cy,
        'c': colorValue,
        'fs': fontSize,
        'ff': fontFamily,
        'b': isBold,
        'i': isItalic,
        'r': rotation,
      };

  factory CanvasTextItem.fromJson(Map<String, dynamic> json) => CanvasTextItem(
        id: json['id'] as String,
        text: json['txt'] as String,
        cx: (json['cx'] as num).toDouble(),
        cy: (json['cy'] as num).toDouble(),
        colorValue: json['c'] as int,
        fontSize: (json['fs'] as num?)?.toDouble() ?? 48,
        fontFamily: json['ff'] as String? ?? 'Rounded',
        isBold: json['b'] as bool? ?? true,
        isItalic: json['i'] as bool? ?? false,
        rotation: (json['r'] as num?)?.toDouble() ?? 0.0,
      );
}

/// Serialized flood-fill operation so fills can be undone, redone, and replayed.
class FloodFillRecord {
  const FloodFillRecord({
    required this.id,
    required this.normalizedX,
    required this.normalizedY,
    required this.colorValue,
    required this.secondaryColorValue,
    required this.patternType,
    required this.tolerance,
  });

  final String id;
  final double normalizedX; // 0..1 relative to canvas width
  final double normalizedY; // 0..1 relative to canvas height
  final int colorValue;
  final int secondaryColorValue;
  final FillPatternType patternType;
  final int tolerance;

  Map<String, dynamic> toJson() => {
        'id': id,
        'nx': normalizedX,
        'ny': normalizedY,
        'c': colorValue,
        'sc': secondaryColorValue,
        'pt': patternType.name,
        'tol': tolerance,
      };

  factory FloodFillRecord.fromJson(Map<String, dynamic> json) =>
      FloodFillRecord(
        id: json['id'] as String,
        normalizedX: (json['nx'] as num).toDouble(),
        normalizedY: (json['ny'] as num).toDouble(),
        colorValue: json['c'] as int,
        secondaryColorValue: json['sc'] as int? ?? json['c'] as int,
        patternType: FillPatternType.values.firstWhere(
          (e) => e.name == json['pt'],
          orElse: () => FillPatternType.solid,
        ),
        tolerance: json['tol'] as int? ?? 36,
      );
}

/// Full editable canvas document state (independent of rendered bitmaps).
class CanvasDocument {
  const CanvasDocument({
    required this.id,
    required this.title,
    this.coloringPageId,
    this.backgroundColorValue = 0xFFFFFFFF,
    this.width = 1024,
    this.height = 1024,
    this.strokes = const [],
    this.fills = const [],
    this.shapes = const [],
    this.stickers = const [],
    this.texts = const [],
    this.updatedAt,
  });

  final String id;
  final String title;
  final String? coloringPageId;
  final int backgroundColorValue;
  final double width;
  final double height;
  final List<DrawingStroke> strokes;
  final List<FloodFillRecord> fills;
  final List<CanvasShapeItem> shapes;
  final List<CanvasStickerItem> stickers;
  final List<CanvasTextItem> texts;
  final DateTime? updatedAt;

  Color get backgroundColor => Color(backgroundColorValue);
  bool get isColoringPage => coloringPageId != null;
  bool get isEmpty =>
      strokes.isEmpty &&
      fills.isEmpty &&
      shapes.isEmpty &&
      stickers.isEmpty &&
      texts.isEmpty;

  CanvasDocument copyWith({
    String? id,
    String? title,
    String? coloringPageId,
    int? backgroundColorValue,
    double? width,
    double? height,
    List<DrawingStroke>? strokes,
    List<FloodFillRecord>? fills,
    List<CanvasShapeItem>? shapes,
    List<CanvasStickerItem>? stickers,
    List<CanvasTextItem>? texts,
    DateTime? updatedAt,
    bool clearColoringPageId = false,
  }) {
    return CanvasDocument(
      id: id ?? this.id,
      title: title ?? this.title,
      coloringPageId:
          clearColoringPageId ? null : (coloringPageId ?? this.coloringPageId),
      backgroundColorValue: backgroundColorValue ?? this.backgroundColorValue,
      width: width ?? this.width,
      height: height ?? this.height,
      strokes: strokes ?? this.strokes,
      fills: fills ?? this.fills,
      shapes: shapes ?? this.shapes,
      stickers: stickers ?? this.stickers,
      texts: texts ?? this.texts,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'coloringPageId': coloringPageId,
        'bg': backgroundColorValue,
        'w': width,
        'h': height,
        'strokes': strokes.map((e) => e.toJson()).toList(),
        'fills': fills.map((e) => e.toJson()).toList(),
        'shapes': shapes.map((e) => e.toJson()).toList(),
        'stickers': stickers.map((e) => e.toJson()).toList(),
        'texts': texts.map((e) => e.toJson()).toList(),
        'updatedAt': (updatedAt ?? DateTime.now()).toIso8601String(),
      };

  factory CanvasDocument.fromJson(Map<String, dynamic> json) => CanvasDocument(
        id: json['id'] as String,
        title: json['title'] as String? ?? 'My Drawing',
        coloringPageId: json['coloringPageId'] as String?,
        backgroundColorValue: json['bg'] as int? ?? 0xFFFFFFFF,
        width: (json['w'] as num?)?.toDouble() ?? 1024,
        height: (json['h'] as num?)?.toDouble() ?? 1024,
        strokes: (json['strokes'] as List<dynamic>? ?? [])
            .map((e) =>
                DrawingStroke.fromJson(Map<String, dynamic>.from(e as Map)))
            .toList(),
        fills: (json['fills'] as List<dynamic>? ?? [])
            .map((e) =>
                FloodFillRecord.fromJson(Map<String, dynamic>.from(e as Map)))
            .toList(),
        shapes: (json['shapes'] as List<dynamic>? ?? [])
            .map((e) =>
                CanvasShapeItem.fromJson(Map<String, dynamic>.from(e as Map)))
            .toList(),
        stickers: (json['stickers'] as List<dynamic>? ?? [])
            .map((e) =>
                CanvasStickerItem.fromJson(Map<String, dynamic>.from(e as Map)))
            .toList(),
        texts: (json['texts'] as List<dynamic>? ?? [])
            .map((e) =>
                CanvasTextItem.fromJson(Map<String, dynamic>.from(e as Map)))
            .toList(),
        updatedAt: json['updatedAt'] != null
            ? DateTime.tryParse(json['updatedAt'] as String)
            : null,
      );
}
