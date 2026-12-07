class AppException implements Exception {
  const AppException({
    required this.message,
    this.code = 'LOCAL_ERROR',
    this.cause,
  });

  final String message;
  final String code;
  final Object? cause;

  @override
  String toString() => 'AppException($code): $message';
}

class LocalStorageException extends AppException {
  const LocalStorageException({
    required super.message,
    super.code = 'STORAGE_ERROR',
    super.cause,
  });
}

class DatabaseMigrationException extends AppException {
  const DatabaseMigrationException({
    required super.message,
    super.code = 'DB_MIGRATION_ERROR',
    super.cause,
  });
}
