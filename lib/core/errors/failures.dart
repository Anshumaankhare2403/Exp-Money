/// Domain-level failure representations consumed by use cases and Riverpod state.
sealed class Failure {
  const Failure(this.message);

  final String message;
}

final class StorageFailure extends Failure {
  const StorageFailure(super.message);
}

final class ValidationFailure extends Failure {
  const ValidationFailure(super.message);
}

final class BackupFailure extends Failure {
  const BackupFailure(super.message);
}

final class AuthFailure extends Failure {
  const AuthFailure(super.message);
}

final class SyncFailure extends Failure {
  const SyncFailure(super.message);
}
