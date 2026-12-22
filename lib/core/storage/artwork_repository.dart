import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:path_provider/path_provider.dart';

import '../../shared/models/artwork_model.dart';
import '../../shared/models/canvas_models.dart';
import '../constants/app_constants.dart';
import '../errors/app_exception.dart';
import 'local_storage_service.dart';

/// Repository for persisting artwork metadata, editable documents,
/// and cached thumbnails/previews completely offline.
class ArtworkRepository {
  ArtworkRepository(this._storage);

  final LocalStorageService _storage;

  Future<Directory> _ensureDir(String folderName) async {
    final base = await getApplicationDocumentsDirectory();
    final dir = Directory('${base.path}/$folderName');
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }
    return dir;
  }

  List<ArtworkMetadata> listAll() {
    final items = <ArtworkMetadata>[];
    for (final raw in _storage.artworkBox.values) {
      try {
        items.add(ArtworkMetadata.fromJson(Map<String, dynamic>.from(raw)));
      } catch (_) {
        // Skip corrupt records gracefully.
      }
    }
    items.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
    return items;
  }

  ArtworkMetadata? getById(String id) {
    final raw = _storage.artworkBox.get(id);
    if (raw == null) return null;
    try {
      return ArtworkMetadata.fromJson(Map<String, dynamic>.from(raw));
    } catch (_) {
      return null;
    }
  }

  Future<ArtworkMetadata> saveDocument({
    required CanvasDocument document,
    Uint8List? thumbnailBytes,
    Uint8List? previewBytes,
    bool isCompleted = false,
  }) async {
    try {
      final docsDir = await _ensureDir(AppConstants.prefDocsFolder);
      final docFile = File('${docsDir.path}/${document.id}.json');
      final now = DateTime.now();
      final docToSave = document.copyWith(updatedAt: now);
      await docFile.writeAsString(jsonEncode(docToSave.toJson()));

      String? thumbPath;
      String? previewPath;
      final existing = getById(document.id);

      if (thumbnailBytes != null && thumbnailBytes.isNotEmpty) {
        final thumbsDir = await _ensureDir(AppConstants.prefThumbsFolder);
        final thumbFile = File('${thumbsDir.path}/${document.id}.png');
        await thumbFile.writeAsBytes(thumbnailBytes, flush: true);
        thumbPath = thumbFile.path;
      } else {
        thumbPath = existing?.thumbnailPath;
      }

      if (previewBytes != null && previewBytes.isNotEmpty) {
        final exportsDir = await _ensureDir(AppConstants.prefArtworkFolder);
        final prevFile = File('${exportsDir.path}/${document.id}_preview.png');
        await prevFile.writeAsBytes(previewBytes, flush: true);
        previewPath = prevFile.path;
      } else {
        previewPath = existing?.previewPath;
      }

      final metadata = ArtworkMetadata(
        id: document.id,
        title: document.title,
        createdAt: existing?.createdAt ?? now,
        updatedAt: now,
        isColoringPage: document.isColoringPage,
        coloringPageId: document.coloringPageId,
        thumbnailPath: thumbPath,
        documentPath: docFile.path,
        previewPath: previewPath,
        isCompleted: isCompleted || (existing?.isCompleted ?? false),
      );

      await _storage.artworkBox.put(document.id, metadata.toJson());
      await _storage.prefs.setString(
        AppConstants.prefLastArtworkId,
        document.id,
      );
      return metadata;
    } catch (e) {
      throw StorageException('Failed to save artwork', e);
    }
  }

  Future<CanvasDocument?> loadDocument(String id) async {
    final meta = getById(id);
    if (meta?.documentPath == null) return null;
    try {
      final file = File(meta!.documentPath!);
      if (!await file.exists()) return null;
      final text = await file.readAsString();
      final json = Map<String, dynamic>.from(jsonDecode(text) as Map);
      return CanvasDocument.fromJson(json);
    } catch (e) {
      throw StorageException('Failed to load artwork document', e);
    }
  }

  Future<ArtworkMetadata?> rename(String id, String newTitle) async {
    final meta = getById(id);
    if (meta == null) return null;
    final trimmed = newTitle.trim();
    if (trimmed.isEmpty) return meta;
    final updated = meta.copyWith(title: trimmed, updatedAt: DateTime.now());
    await _storage.artworkBox.put(id, updated.toJson());

    final doc = await loadDocument(id);
    if (doc != null && meta.documentPath != null) {
      await File(meta.documentPath!).writeAsString(
        jsonEncode(doc.copyWith(title: trimmed, updatedAt: updated.updatedAt).toJson()),
      );
    }
    return updated;
  }

  Future<ArtworkMetadata?> duplicate(String id, String newId) async {
    final meta = getById(id);
    final doc = await loadDocument(id);
    if (meta == null || doc == null) return null;

    Uint8List? thumb;
    if (meta.thumbnailPath != null && await File(meta.thumbnailPath!).exists()) {
      thumb = await File(meta.thumbnailPath!).readAsBytes();
    }
    Uint8List? preview;
    if (meta.previewPath != null && await File(meta.previewPath!).exists()) {
      preview = await File(meta.previewPath!).readAsBytes();
    }

    final clonedDoc = doc.copyWith(
      id: newId,
      title: '${meta.title} Copy',
      updatedAt: DateTime.now(),
    );
    return saveDocument(
      document: clonedDoc,
      thumbnailBytes: thumb,
      previewBytes: preview,
      isCompleted: meta.isCompleted,
    );
  }

  Future<void> delete(String id) async {
    final meta = getById(id);
    if (meta != null) {
      for (final path in [meta.documentPath, meta.thumbnailPath, meta.previewPath]) {
        if (path != null) {
          final file = File(path);
          if (await file.exists()) {
            await file.delete();
          }
        }
      }
    }
    await _storage.artworkBox.delete(id);
    final lastId = _storage.prefs.getString(AppConstants.prefLastArtworkId);
    if (lastId == id) {
      await _storage.prefs.remove(AppConstants.prefLastArtworkId);
    }
  }

  String? get lastArtworkId =>
      _storage.prefs.getString(AppConstants.prefLastArtworkId);
}
