/// Base exception thrown exclusively by the data layer.
sealed class AppException implements Exception {
  const AppException(this.message, [this.cause]);

  final String message;
  final Object? cause;

  @override
  String toString() => message;
}

final class LocalDatabaseException extends AppException {
  const LocalDatabaseException(super.message, [super.cause]);
}

final class BackupStorageException extends AppException {
  const BackupStorageException(super.message, [super.cause]);
}

final class InvalidBackupFormatException extends AppException {
  const InvalidBackupFormatException(super.message, [super.cause]);
}

final class AuthOperationException extends AppException {
  const AuthOperationException(super.message, [super.cause]);
}

final class FirebaseNotConfiguredException extends AppException {
  const FirebaseNotConfiguredException([
    super.message =
        'Firebase is not configured yet. Add android/app/google-services.json and rebuild.',
    super.cause,
  ]);
}

final class CloudSyncException extends AppException {
  const CloudSyncException(super.message, [super.cause]);
}
