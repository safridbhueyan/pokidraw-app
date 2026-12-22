class AppException implements Exception {
  const AppException(this.message, [this.cause]);

  final String message;
  final Object? cause;

  @override
  String toString() => 'AppException: $message';
}

class StorageException extends AppException {
  const StorageException(super.message, [super.cause]);
}

class ExportException extends AppException {
  const ExportException(super.message, [super.cause]);
}

class FloodFillException extends AppException {
  const FloodFillException(super.message, [super.cause]);
}
