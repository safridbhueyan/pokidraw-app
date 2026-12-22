import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_colors.dart';
import '../../../core/services/export_service.dart';
import '../../../shared/models/artwork_model.dart';
import '../../../shared/providers/app_providers.dart';
import '../../../shared/widgets/export_artwork_sheet.dart';
import '../../canvas/application/canvas_controller.dart';
import '../../drawing_studio/presentation/drawing_studio_screen.dart';
import '../application/gallery_controller.dart';

class GalleryScreen extends ConsumerWidget {
  const GalleryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final artworks = ref.watch(galleryControllerProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Artwork'),
        actions: [
          IconButton(
            tooltip: 'Refresh',
            icon: const Icon(Icons.refresh_rounded),
            onPressed: () =>
                ref.read(galleryControllerProvider.notifier).refresh(),
          ),
        ],
      ),
      body: artworks.isEmpty
          ? const Center(
              child: Padding(
                padding: EdgeInsets.all(32),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text('🎨', style: TextStyle(fontSize: 64)),
                    SizedBox(height: 16),
                    Text(
                      'No artwork saved yet!',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    SizedBox(height: 8),
                    Text(
                      'Start drawing or coloring a page and your creations will appear here.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: AppColors.textSecondary),
                    ),
                  ],
                ),
              ),
            )
          : GridView.builder(
              padding: const EdgeInsets.all(16),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: 16,
                crossAxisSpacing: 16,
                childAspectRatio: 0.82,
              ),
              itemCount: artworks.length,
              itemBuilder: (ctx, i) => _ArtworkCard(meta: artworks[i]),
            ),
    );
  }
}

class _ArtworkCard extends ConsumerWidget {
  const _ArtworkCard({required this.meta});

  final ArtworkMetadata meta;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final thumbPath = meta.thumbnailPath ?? meta.previewPath;
    final hasThumb = thumbPath != null && File(thumbPath).existsSync();

    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.outline, width: 2),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: InkWell(
              onTap: () => _openArtwork(context, ref),
              child: hasThumb
                  ? Image.file(File(thumbPath), fit: BoxFit.cover)
                  : Container(
                      color: AppColors.surfaceSoft,
                      child: const Icon(
                        Icons.brush_rounded,
                        size: 48,
                        color: AppColors.lavender,
                      ),
                    ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 8, 4, 8),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        meta.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 14,
                        ),
                      ),
                      Text(
                        meta.isColoringPage ? 'Coloring' : 'Drawing',
                        style: const TextStyle(
                          fontSize: 11,
                          color: AppColors.textSecondary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: 'Save to Device / Gallery',
                  visualDensity: VisualDensity.compact,
                  icon: const Icon(
                    Icons.download_rounded,
                    color: AppColors.secondary,
                    size: 22,
                  ),
                  onPressed: () => _showExportSheet(context, ref),
                ),
                PopupMenuButton<String>(
                  onSelected: (action) => _handleAction(context, ref, action),
                  itemBuilder: (_) => const [
                    PopupMenuItem(value: 'edit', child: Text('Continue Editing')),
                    PopupMenuItem(
                      value: 'export',
                      child: Text('Save to Gallery / Device'),
                    ),
                    PopupMenuItem(value: 'rename', child: Text('Rename')),
                    PopupMenuItem(value: 'dup', child: Text('Duplicate')),
                    PopupMenuItem(value: 'png', child: Text('Share PNG')),
                    PopupMenuItem(value: 'jpeg', child: Text('Share JPEG')),
                    PopupMenuItem(value: 'pdf', child: Text('Share PDF')),
                    PopupMenuItem(
                      value: 'delete',
                      child: Text(
                        'Delete',
                        style: TextStyle(color: AppColors.error),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _openArtwork(BuildContext context, WidgetRef ref) async {
    final doc = await ref.read(artworkRepositoryProvider).loadDocument(meta.id);
    if (doc == null) return;
    await ref.read(canvasControllerProvider.notifier).loadSavedDocument(doc);
    if (context.mounted) {
      await Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => const DrawingStudioScreen()),
      );
      ref.read(galleryControllerProvider.notifier).refresh();
    }
  }

  void _showExportSheet(BuildContext context, WidgetRef ref) {
    showExportArtworkSheet(
      context: context,
      ref: ref,
      title: meta.title,
      capturePngBytes: () =>
          ref.read(galleryControllerProvider.notifier).loadExportPngBytes(meta),
    );
  }

  Future<void> _handleAction(
    BuildContext context,
    WidgetRef ref,
    String action,
  ) async {
    final ctrl = ref.read(galleryControllerProvider.notifier);
    switch (action) {
      case 'edit':
        await _openArtwork(context, ref);
      case 'export':
        _showExportSheet(context, ref);
      case 'rename':
        final newName = await showDialog<String>(
          context: context,
          builder: (_) => _RenameArtworkDialog(initialTitle: meta.title),
        );
        if (newName != null && newName.isNotEmpty) {
          await ctrl.rename(meta.id, newName);
        }
      case 'dup':
        await ctrl.duplicate(meta.id);
      case 'png':
        await ctrl.exportAndShare(meta, ExportFormat.png);
      case 'jpeg':
        await ctrl.exportAndShare(meta, ExportFormat.jpeg);
      case 'pdf':
        await ctrl.exportAndShare(meta, ExportFormat.pdf);
      case 'delete':
        final ok = await showDialog<bool>(
          context: context,
          builder: (ctx) => AlertDialog(
            title: const Text('Delete Artwork?'),
            content: Text('Are you sure you want to delete "${meta.title}"?'),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(ctx).pop(false),
                child: const Text('Keep'),
              ),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.error,
                ),
                onPressed: () => Navigator.of(ctx).pop(true),
                child: const Text('Delete'),
              ),
            ],
          ),
        );
        if (ok == true) await ctrl.delete(meta.id);
    }
  }
}

class _RenameArtworkDialog extends StatefulWidget {
  const _RenameArtworkDialog({required this.initialTitle});

  final String initialTitle;

  @override
  State<_RenameArtworkDialog> createState() => _RenameArtworkDialogState();
}

class _RenameArtworkDialogState extends State<_RenameArtworkDialog> {
  late final TextEditingController _controller =
      TextEditingController(text: widget.initialTitle);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      scrollable: true,
      title: const Text('Rename Artwork'),
      content: TextField(
        controller: _controller,
        autofocus: true,
        textInputAction: TextInputAction.done,
        onSubmitted: (value) => Navigator.of(context).pop(value.trim()),
        decoration: InputDecoration(
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: () => Navigator.of(context).pop(_controller.text.trim()),
          child: const Text('Save'),
        ),
      ],
    );
  }
}
