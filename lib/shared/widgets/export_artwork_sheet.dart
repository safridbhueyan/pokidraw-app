import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/theme/app_colors.dart';
import '../../core/errors/app_exception.dart';
import '../../core/services/export_service.dart';
import '../providers/app_providers.dart';

/// Shows a kid- and parent-friendly sheet to save artwork:
/// - On **iOS**: Opens the native iOS Share File bottom sheet (`UIActivityViewController`)
///   so users can tap **"Save Image"**, **"Save to Files"**, **AirDrop**, or **Print**.
/// - On **Android**: Saves directly to the **Photo Gallery** (`Pictures/LittleArtist`),
///   **Device Downloads** (`Downloads/LittleArtist`), or opens the Share Sheet.
Future<void> showExportArtworkSheet({
  required BuildContext context,
  required WidgetRef ref,
  required String title,
  required Future<Uint8List?> Function() capturePngBytes,
  Future<void> Function()? onSaveToAppGallery,
}) {
  return showModalBottomSheet<void>(
    context: context,
    backgroundColor: AppColors.surface,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
    ),
    builder: (_) => _ExportArtworkSheet(
      title: title,
      capturePngBytes: capturePngBytes,
      onSaveToAppGallery: onSaveToAppGallery,
    ),
  );
}

class _ExportArtworkSheet extends ConsumerStatefulWidget {
  const _ExportArtworkSheet({
    required this.title,
    required this.capturePngBytes,
    this.onSaveToAppGallery,
  });

  final String title;
  final Future<Uint8List?> Function() capturePngBytes;
  final Future<void> Function()? onSaveToAppGallery;

  @override
  ConsumerState<_ExportArtworkSheet> createState() =>
      _ExportArtworkSheetState();
}

class _ExportArtworkSheetState extends ConsumerState<_ExportArtworkSheet> {
  bool _busy = false;

  Rect _computeShareOrigin(BuildContext ctx) {
    final size = MediaQuery.sizeOf(ctx);
    return Rect.fromCenter(
      center: Offset(size.width * 0.5, size.height * 0.5),
      width: 64,
      height: 64,
    );
  }

  /// Prepares the file, dismisses this modal bottom sheet first so iOS presents
  /// its native Share File bottom sheet (`UIActivityViewController`) cleanly
  /// without overlapping sheets, and invokes the native share sheet.
  Future<void> _openNativeFileShareSheet({
    required ExportFormat format,
    bool fileOnlyForSave = true,
  }) async {
    if (_busy) return;
    setState(() => _busy = true);
    final messenger = ScaffoldMessenger.maybeOf(context);
    final shareOrigin = _computeShareOrigin(context);
    try {
      final pngBytes = await widget.capturePngBytes();
      if (pngBytes == null || pngBytes.isEmpty) {
        throw const ExportException('Could not capture artwork image');
      }
      final svc = ref.read(exportServiceProvider);
      final file = await svc.exportBytes(
        pngBytes: pngBytes,
        title: widget.title,
        format: format,
      );
      final mime = switch (format) {
        ExportFormat.png => 'image/png',
        ExportFormat.jpeg => 'image/jpeg',
        ExportFormat.pdf => 'application/pdf',
      };

      if (mounted) {
        Navigator.of(context).pop();
      }

      await svc.shareFile(
        file,
        title: widget.title,
        mimeType: mime,
        fileOnlyForSaveSheet: fileOnlyForSave,
        sharePositionOrigin: shareOrigin,
      );
    } catch (e) {
      if (mounted) setState(() => _busy = false);
      final errText =
          e is AppException ? e.message : 'Could not prepare file for saving.';
      messenger?.showSnackBar(
        SnackBar(
          backgroundColor: AppColors.error,
          content: Text(errText),
        ),
      );
    }
  }

  Future<void> _runDirectSaveAction(
    Future<String?> Function(ExportService svc, Uint8List bytes, Rect origin)
        action,
  ) async {
    if (_busy) return;
    setState(() => _busy = true);
    final messenger = ScaffoldMessenger.maybeOf(context);
    final shareOrigin = _computeShareOrigin(context);
    try {
      final pngBytes = await widget.capturePngBytes();
      if (pngBytes == null || pngBytes.isEmpty) {
        throw const ExportException('Could not capture artwork image');
      }
      final svc = ref.read(exportServiceProvider);
      final message = await action(svc, pngBytes, shareOrigin);
      if (mounted) {
        Navigator.of(context).pop();
      }
      if (message != null && messenger != null) {
        messenger.showSnackBar(
          SnackBar(
            content: Row(
              children: [
                const Icon(Icons.check_circle_rounded, color: AppColors.lime),
                const SizedBox(width: 10),
                Expanded(child: Text(message)),
              ],
            ),
          ),
        );
      }
    } catch (e) {
      if (mounted) setState(() => _busy = false);
      final errText = e is AppException
          ? e.message
          : 'Could not save artwork. Please restart the app if you just updated.';
      messenger?.showSnackBar(
        SnackBar(
          backgroundColor: AppColors.error,
          content: Text(errText),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isIOS = Platform.isIOS;

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 22),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 44,
                height: 5,
                decoration: BoxDecoration(
                  color: AppColors.outline,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppColors.secondary.withValues(alpha: 0.16),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(
                    isIOS ? Icons.ios_share_rounded : Icons.download_rounded,
                    color: AppColors.secondary,
                    size: 26,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Save & Export Artwork',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      Text(
                        widget.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 13,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                if (_busy)
                  const SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(strokeWidth: 2.5),
                  ),
              ],
            ),
            const SizedBox(height: 18),

            // 1. Save in App ("My Artwork") when inside Drawing Studio
            if (widget.onSaveToAppGallery != null) ...[
              _PrimaryExportTile(
                icon: Icons.collections_rounded,
                title: 'Save in App ("My Artwork")',
                subtitle: 'Keep editing later anytime inside Little Artist',
                color: AppColors.lime,
                enabled: !_busy,
                onTap: () async {
                  if (_busy) return;
                  setState(() => _busy = true);
                  final messenger = ScaffoldMessenger.maybeOf(context);
                  await widget.onSaveToAppGallery!();
                  if (context.mounted) Navigator.of(context).pop();
                  messenger?.showSnackBar(
                    const SnackBar(
                      content: Text('Saved to My Artwork! 🎨'),
                    ),
                  );
                },
              ),
              const SizedBox(height: 14),
            ],

            // 2. iOS Native Share File Bottom Sheet flow vs Android Direct Save flow
            if (isIOS) ...[
              const Text(
                'SAVE IMAGE OR FILE (iOS SHARE SHEET)',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.8,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 4),
              const Text(
                'Opens the iOS Share Sheet so you can tap "Save Image" or "Save to Files".',
                style: TextStyle(
                  fontSize: 12,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: _FormatActionCard(
                      icon: Icons.ios_share_rounded,
                      badge: 'PNG',
                      label: 'Save Image (HD)',
                      color: AppColors.primary,
                      enabled: !_busy,
                      onTap: () => _openNativeFileShareSheet(
                        format: ExportFormat.png,
                        fileOnlyForSave: true,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _FormatActionCard(
                      icon: Icons.ios_share_rounded,
                      badge: 'JPEG',
                      label: 'Save Image (JPG)',
                      color: AppColors.tangerine,
                      enabled: !_busy,
                      onTap: () => _openNativeFileShareSheet(
                        format: ExportFormat.jpeg,
                        fileOnlyForSave: true,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                child: _FormatActionCard(
                  icon: Icons.picture_as_pdf_rounded,
                  badge: 'PDF',
                  label: 'Save / Share Printable PDF',
                  color: AppColors.lavender,
                  enabled: !_busy,
                  onTap: () => _openNativeFileShareSheet(
                    format: ExportFormat.pdf,
                    fileOnlyForSave: true,
                  ),
                ),
              ),
            ] else ...[
              const Text(
                'SAVE TO PHONE PHOTO GALLERY',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.8,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: _FormatActionCard(
                      icon: Icons.photo_library_rounded,
                      badge: 'PNG',
                      label: 'Gallery (HD)',
                      color: AppColors.primary,
                      enabled: !_busy,
                      onTap: () =>
                          _runDirectSaveAction((svc, bytes, origin) async {
                        final loc = await svc.saveToPhotoGallery(
                          pngBytes: bytes,
                          title: widget.title,
                          format: ExportFormat.png,
                          sharePositionOrigin: origin,
                        );
                        return loc != null ? 'Saved to $loc' : null;
                      }),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _FormatActionCard(
                      icon: Icons.photo_rounded,
                      badge: 'JPEG',
                      label: 'Gallery (JPG)',
                      color: AppColors.tangerine,
                      enabled: !_busy,
                      onTap: () =>
                          _runDirectSaveAction((svc, bytes, origin) async {
                        final loc = await svc.saveToPhotoGallery(
                          pngBytes: bytes,
                          title: widget.title,
                          format: ExportFormat.jpeg,
                          sharePositionOrigin: origin,
                        );
                        return loc != null ? 'Saved to $loc' : null;
                      }),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              const Text(
                'SAVE TO DEVICE DOWNLOADS / FILES',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.8,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: _FormatActionCard(
                      icon: Icons.folder_rounded,
                      badge: 'PNG',
                      label: 'Downloads',
                      color: AppColors.secondary,
                      enabled: !_busy,
                      onTap: () =>
                          _runDirectSaveAction((svc, bytes, origin) async {
                        final loc = await svc.saveToDeviceDownloads(
                          pngBytes: bytes,
                          title: widget.title,
                          format: ExportFormat.png,
                          sharePositionOrigin: origin,
                        );
                        return loc != null ? 'Saved to $loc' : null;
                      }),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _FormatActionCard(
                      icon: Icons.folder_special_rounded,
                      badge: 'JPEG',
                      label: 'Downloads',
                      color: AppColors.sky,
                      enabled: !_busy,
                      onTap: () =>
                          _runDirectSaveAction((svc, bytes, origin) async {
                        final loc = await svc.saveToDeviceDownloads(
                          pngBytes: bytes,
                          title: widget.title,
                          format: ExportFormat.jpeg,
                          sharePositionOrigin: origin,
                        );
                        return loc != null ? 'Saved to $loc' : null;
                      }),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _FormatActionCard(
                      icon: Icons.picture_as_pdf_rounded,
                      badge: 'PDF',
                      label: 'Printable PDF',
                      color: AppColors.lavender,
                      enabled: !_busy,
                      onTap: () =>
                          _runDirectSaveAction((svc, bytes, origin) async {
                        final loc = await svc.saveToDeviceDownloads(
                          pngBytes: bytes,
                          title: widget.title,
                          format: ExportFormat.pdf,
                          sharePositionOrigin: origin,
                        );
                        return loc != null ? 'Saved PDF to $loc' : null;
                      }),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              const Text(
                'SHARE WITH FAMILY & FRIENDS',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.8,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _busy
                          ? null
                          : () => _openNativeFileShareSheet(
                                format: ExportFormat.png,
                                fileOnlyForSave: false,
                              ),
                      icon: const Icon(Icons.share_rounded, size: 18),
                      label: const Text('Share Image'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _busy
                          ? null
                          : () => _openNativeFileShareSheet(
                                format: ExportFormat.pdf,
                                fileOnlyForSave: false,
                              ),
                      icon: const Icon(Icons.picture_as_pdf_rounded, size: 18),
                      label: const Text('Share PDF'),
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _PrimaryExportTile extends StatelessWidget {
  const _PrimaryExportTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.color,
    required this.enabled,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: color.withValues(alpha: 0.14),
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: enabled ? onTap : null,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: color.withValues(alpha: 0.45), width: 1.5),
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(icon, color: Colors.white, size: 22),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(Icons.chevron_right_rounded, color: color),
            ],
          ),
        ),
      ),
    );
  }
}

class _FormatActionCard extends StatelessWidget {
  const _FormatActionCard({
    required this.icon,
    required this.badge,
    required this.label,
    required this.color,
    required this.enabled,
    required this.onTap,
  });

  final IconData icon;
  final String badge;
  final String label;
  final Color color;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: color.withValues(alpha: 0.12),
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: enabled ? onTap : null,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: color.withValues(alpha: 0.4), width: 1.5),
          ),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(icon, color: color, size: 22),
                    const SizedBox(width: 5),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: color,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        badge,
                        style: const TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w900,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textPrimary,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
