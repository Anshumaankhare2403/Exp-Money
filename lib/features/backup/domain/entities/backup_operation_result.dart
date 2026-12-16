import 'package:exp_money/features/backup/domain/entities/backup_format.dart';

/// Result metadata returned after a local export or import completes.
class BackupOperationResult {
  const BackupOperationResult({
    required this.format,
    required this.recordsProcessed,
    this.savedFileName,
  });

  final BackupFormat format;
  final int recordsProcessed;
  final String? savedFileName;
}
