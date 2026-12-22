import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:image/image.dart' as img;
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:share_plus/share_plus.dart';

import '../constants/app_constants.dart';
import '../errors/app_exception.dart';

enum ExportFormat { png, jpeg, pdf }

class PreparedExportPayload {
  const PreparedExportPayload({
    required this.bytes,
    required this.fileName,
    required this.mimeType,
  });

  final Uint8List bytes;
  final String fileName;
  final String mimeType;
}

Uint8List _encodeJpegIsolate(Uint8List pngBytes) {
  final decoded = img.decodePng(pngBytes);
  if (decoded == null) {
    throw const ExportException('Could not decode image for JPEG export');
  }
  final bg = img.Image(width: decoded.width, height: decoded.height);
  img.fill(bg, color: img.ColorRgb8(255, 255, 255));
  img.compositeImage(bg, decoded);
  return Uint8List.fromList(img.encodeJpg(bg, quality: 92));
}

/// Handles offline conversion (PNG/JPEG/PDF), direct saving to the device
/// Photo Gallery (`Pictures/LittleArtist` on Android, native iOS Share File
/// bottom sheet with "Save Image" / "Save to Files" on iOS), Device Downloads,
/// and native sharing.
class ExportService {
  const ExportService();

  static const MethodChannel _mediaChannel =
      MethodChannel('little_artist/media_saver');

  Future<Directory> _internalExportDir() async {
    final base = await getApplicationDocumentsDirectory();
    final dir = Directory('${base.path}/${AppConstants.prefArtworkFolder}');
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }
    return dir;
  }

  String _sanitizeStem(String title) {
    final safeName = title
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9]+'), '_')
        .replaceAll(RegExp(r'^_+|_+$'), '');
    return safeName.isEmpty ? 'little_artist' : safeName;
  }

  String _mimeTypeFor(ExportFormat format) => switch (format) {
        ExportFormat.png => 'image/png',
        ExportFormat.jpeg => 'image/jpeg',
        ExportFormat.pdf => 'application/pdf',
      };

  /// Encodes raw canvas PNG bytes into the requested target [format].
  Future<PreparedExportPayload> preparePayload({
    required Uint8List pngBytes,
    required String title,
    required ExportFormat format,
  }) async {
    final stem = _sanitizeStem(title);
    final stamp = DateTime.now().millisecondsSinceEpoch;

    switch (format) {
      case ExportFormat.png:
        return PreparedExportPayload(
          bytes: pngBytes,
          fileName: '${stem}_$stamp.png',
          mimeType: 'image/png',
        );

      case ExportFormat.jpeg:
        final jpg = await compute(_encodeJpegIsolate, pngBytes);
        return PreparedExportPayload(
          bytes: jpg,
          fileName: '${stem}_$stamp.jpg',
          mimeType: 'image/jpeg',
        );

      case ExportFormat.pdf:
        final pdf = pw.Document();
        final pdfImage = pw.MemoryImage(pngBytes);
        pdf.addPage(
          pw.Page(
            pageFormat: PdfPageFormat.a4,
            margin: const pw.EdgeInsets.all(24),
            build: (_) => pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.center,
              children: [
                pw.Text(
                  title,
                  style: pw.TextStyle(
                    fontSize: 22,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
                pw.SizedBox(height: 16),
                pw.Expanded(
                  child: pw.Center(
                    child: pw.Image(pdfImage, fit: pw.BoxFit.contain),
                  ),
                ),
                pw.SizedBox(height: 12),
                pw.Text(
                  'Made with Little Artist',
                  style: const pw.TextStyle(
                    fontSize: 11,
                    color: PdfColors.grey600,
                  ),
                ),
              ],
            ),
          ),
        );
        final bytes = await pdf.save();
        return PreparedExportPayload(
          bytes: bytes,
          fileName: '${stem}_$stamp.pdf',
          mimeType: 'application/pdf',
        );
    }
  }

  /// Saves an image (PNG or JPEG) to the device Photo Gallery.
  /// - On **iOS**: Opens the native iOS Share File bottom sheet (`UIActivityViewController`)
  ///   with a pure image `XFile` so iOS displays **"Save Image"** & **"Save to Files"**.
  /// - On **Android**: Saves directly into `Pictures/LittleArtist` via `MediaStore`.
  Future<String?> saveToPhotoGallery({
    required Uint8List pngBytes,
    required String title,
    ExportFormat format = ExportFormat.png,
    Rect? sharePositionOrigin,
  }) async {
    final effectiveFormat =
        format == ExportFormat.pdf ? ExportFormat.png : format;
    try {
      if (Platform.isIOS) {
        final file = await exportBytes(
          pngBytes: pngBytes,
          title: title,
          format: effectiveFormat,
        );
        await shareFile(
          file,
          title: title,
          mimeType: _mimeTypeFor(effectiveFormat),
          fileOnlyForSaveSheet: true,
          sharePositionOrigin: sharePositionOrigin,
        );
        return null;
      }

      final payload = await preparePayload(
        pngBytes: pngBytes,
        title: title,
        format: effectiveFormat,
      );

      if (Platform.isAndroid) {
        final savedPath = await _mediaChannel.invokeMethod<String>(
          'saveToGallery',
          {
            'bytes': payload.bytes,
            'fileName': payload.fileName,
            'mimeType': payload.mimeType,
          },
        );
        return savedPath ?? 'Photo Gallery (${payload.fileName})';
      }

      return await _saveToDesktopDownloads(payload);
    } on PlatformException catch (e) {
      throw ExportException(
        e.message ?? 'Could not save to Photo Gallery',
        e,
      );
    } catch (e) {
      if (e is ExportException) rethrow;
      throw ExportException('Failed to save to Photo Gallery', e);
    }
  }

  /// Saves PNG, JPEG, or PDF to device storage.
  /// - On **iOS**: Opens the native iOS Share File bottom sheet (`UIActivityViewController`)
  ///   so the user can tap **"Save Image"** or **"Save to Files"**.
  /// - On **Android**: Saves directly into `Downloads/LittleArtist` via `MediaStore`.
  Future<String?> saveToDeviceDownloads({
    required Uint8List pngBytes,
    required String title,
    required ExportFormat format,
    Rect? sharePositionOrigin,
  }) async {
    try {
      if (Platform.isIOS) {
        final file = await exportBytes(
          pngBytes: pngBytes,
          title: title,
          format: format,
        );
        await shareFile(
          file,
          title: title,
          mimeType: _mimeTypeFor(format),
          fileOnlyForSaveSheet: true,
          sharePositionOrigin: sharePositionOrigin,
        );
        return null;
      }

      final payload = await preparePayload(
        pngBytes: pngBytes,
        title: title,
        format: format,
      );

      if (Platform.isAndroid) {
        final savedPath = await _mediaChannel.invokeMethod<String>(
          'saveToDownloads',
          {
            'bytes': payload.bytes,
            'fileName': payload.fileName,
            'mimeType': payload.mimeType,
          },
        );
        return savedPath ?? 'Downloads/${payload.fileName}';
      }

      return await _saveToDesktopDownloads(payload);
    } on PlatformException catch (e) {
      throw ExportException(
        e.message ?? 'Could not save file to device storage',
        e,
      );
    } catch (e) {
      if (e is ExportException) rethrow;
      throw ExportException('Failed to save file to device storage', e);
    }
  }

  Future<String> _saveToDesktopDownloads(PreparedExportPayload payload) async {
    final downloadsDir =
        await getDownloadsDirectory() ?? await _internalExportDir();
    final targetDir = Directory('${downloadsDir.path}/LittleArtist');
    if (!await targetDir.exists()) {
      await targetDir.create(recursive: true);
    }
    final file = File('${targetDir.path}/${payload.fileName}');
    await file.writeAsBytes(payload.bytes, flush: true);
    return file.path;
  }

  Future<File> exportBytes({
    required Uint8List pngBytes,
    required String title,
    required ExportFormat format,
  }) async {
    try {
      final payload = await preparePayload(
        pngBytes: pngBytes,
        title: title,
        format: format,
      );
      final dir = await _internalExportDir();
      final file = File('${dir.path}/${payload.fileName}');
      await file.writeAsBytes(payload.bytes, flush: true);
      return file;
    } catch (e) {
      if (e is ExportException) rethrow;
      throw ExportException('Failed to export artwork', e);
    }
  }

  /// Opens the native OS Share File bottom sheet (`UIActivityViewController` on iOS).
  ///
  /// When [fileOnlyForSaveSheet] is true (or on iOS), omits extra caption text so
  /// iOS treats the payload strictly as an image/document and prominently surfaces
  /// **"Save Image"** and **"Save to Files"** in the bottom sheet.
  Future<void> shareFile(
    File file, {
    String? title,
    String? mimeType,
    bool fileOnlyForSaveSheet = false,
    Rect? sharePositionOrigin,
  }) async {
    final pureFileShare = fileOnlyForSaveSheet || Platform.isIOS;
    final origin = sharePositionOrigin ?? const Rect.fromLTWH(100, 100, 48, 48);

    await SharePlus.instance.share(
      ShareParams(
        files: [
          XFile(
            file.path,
            mimeType: mimeType,
          ),
        ],
        subject: pureFileShare ? null : (title ?? 'My Little Artist Drawing'),
        text: pureFileShare ? null : 'Look what I made in Little Artist!',
        sharePositionOrigin: origin,
      ),
    );
  }
}
