import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/services/export_service.dart';
import '../../core/storage/artwork_repository.dart';
import '../../core/storage/local_storage_service.dart';

/// Overridden in `main.dart` after async Hive + SharedPreferences init.
final localStorageServiceProvider = Provider<LocalStorageService>((ref) {
  throw UnimplementedError('localStorageServiceProvider must be overridden');
});

final artworkRepositoryProvider = Provider<ArtworkRepository>((ref) {
  return ArtworkRepository(ref.watch(localStorageServiceProvider));
});

final exportServiceProvider = Provider<ExportService>((ref) {
  return const ExportService();
});
