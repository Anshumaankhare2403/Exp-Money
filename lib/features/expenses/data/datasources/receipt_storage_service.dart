import 'dart:io';

import 'package:exp_money/core/config/app_config.dart';
import 'package:exp_money/core/errors/exceptions.dart';
import 'package:file_picker/file_picker.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:uuid/uuid.dart';

/// Stores picked receipt images safely in app-private local storage via SAF.
class ReceiptStorageService {
  ReceiptStorageService({
    Future<Directory> Function()? docsDirProvider,
    Uuid? uuid,
  }) : _docsDirProvider = docsDirProvider ?? getApplicationDocumentsDirectory,
       _uuid = uuid ?? const Uuid();

  final Future<Directory> Function() _docsDirProvider;
  final Uuid _uuid;

  Future<String?> pickAndSaveReceipt() async {
    try {
      final picked = await FilePicker.pickFile(
        type: FileType.image,
        dialogTitle: 'Attach Receipt Image',
      );
      if (picked == null) {
        return null;
      }

      final length = await picked.length();
      if (length != null && length > AppConfig.maxReceiptImageSizeBytes) {
        throw const BackupStorageException(
          'Receipt image exceeds the 10 MiB limit.',
        );
      }

      final bytes = await picked.readAsBytes();
      if (bytes.length > AppConfig.maxReceiptImageSizeBytes) {
        throw const BackupStorageException(
          'Receipt image exceeds the 10 MiB limit.',
        );
      }

      final rawExt = p.extension(picked.name).toLowerCase();
      final ext = switch (rawExt) {
        '.png' || '.jpg' || '.jpeg' || '.webp' => rawExt,
        _ => '.jpg',
      };

      final docsDir = await _docsDirProvider();
      final receiptsDir = Directory(
        p.join(docsDir.path, AppConfig.receiptsDirectoryName),
      );
      if (!receiptsDir.existsSync()) {
        await receiptsDir.create(recursive: true);
      }

      final targetFile = File(p.join(receiptsDir.path, '${_uuid.v4()}$ext'));
      await targetFile.writeAsBytes(bytes, flush: true);
      return targetFile.path;
    } on AppException {
      rethrow;
    } on FileSystemException catch (e) {
      throw BackupStorageException('Failed to save receipt image locally', e);
    }
  }

  Future<void> deleteReceipt(String? path) async {
    if (path == null || path.isEmpty) {
      return;
    }
    try {
      final file = File(path);
      if (file.existsSync()) {
        await file.delete();
      }
    } on FileSystemException {
      // Best-effort cleanup of local attachment file.
    }
  }
}
