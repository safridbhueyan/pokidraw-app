/// Metadata record stored in Hive for fast Gallery listing and sorting.
class ArtworkMetadata {
  const ArtworkMetadata({
    required this.id,
    required this.title,
    required this.createdAt,
    required this.updatedAt,
    required this.isColoringPage,
    this.coloringPageId,
    this.thumbnailPath,
    this.documentPath,
    this.previewPath,
    this.isCompleted = false,
  });

  final String id;
  final String title;
  final DateTime createdAt;
  final DateTime updatedAt;
  final bool isColoringPage;
  final String? coloringPageId;
  final String? thumbnailPath;
  final String? documentPath;
  final String? previewPath;
  final bool isCompleted;

  ArtworkMetadata copyWith({
    String? id,
    String? title,
    DateTime? createdAt,
    DateTime? updatedAt,
    bool? isColoringPage,
    String? coloringPageId,
    String? thumbnailPath,
    String? documentPath,
    String? previewPath,
    bool? isCompleted,
  }) {
    return ArtworkMetadata(
      id: id ?? this.id,
      title: title ?? this.title,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      isColoringPage: isColoringPage ?? this.isColoringPage,
      coloringPageId: coloringPageId ?? this.coloringPageId,
      thumbnailPath: thumbnailPath ?? this.thumbnailPath,
      documentPath: documentPath ?? this.documentPath,
      previewPath: previewPath ?? this.previewPath,
      isCompleted: isCompleted ?? this.isCompleted,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'createdAt': createdAt.toIso8601String(),
        'updatedAt': updatedAt.toIso8601String(),
        'isColoringPage': isColoringPage,
        'coloringPageId': coloringPageId,
        'thumbnailPath': thumbnailPath,
        'documentPath': documentPath,
        'previewPath': previewPath,
        'isCompleted': isCompleted,
      };

  factory ArtworkMetadata.fromJson(Map<String, dynamic> json) =>
      ArtworkMetadata(
        id: json['id'] as String,
        title: json['title'] as String? ?? 'My Artwork',
        createdAt: DateTime.tryParse(json['createdAt'] as String? ?? '') ??
            DateTime.now(),
        updatedAt: DateTime.tryParse(json['updatedAt'] as String? ?? '') ??
            DateTime.now(),
        isColoringPage: json['isColoringPage'] as bool? ?? false,
        coloringPageId: json['coloringPageId'] as String?,
        thumbnailPath: json['thumbnailPath'] as String?,
        documentPath: json['documentPath'] as String?,
        previewPath: json['previewPath'] as String?,
        isCompleted: json['isCompleted'] as bool? ?? false,
      );
}
