import 'package:exp_money/features/backup/domain/entities/backup_operation_result.dart';
import 'package:exp_money/features/backup/presentation/providers/backup_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class BackupRestoreScreen extends ConsumerWidget {
  const BackupRestoreScreen({super.key});

  Future<void> _runOperation(
    BuildContext context,
    Future<BackupOperationResult?> Function() action,
    String actionLabel,
  ) async {
    final result = await action();
    if (!context.mounted) {
      return;
    }
    if (result != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            '$actionLabel complete (${result.recordsProcessed} records).',
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final backupState = ref.watch(backupControllerProvider);
    final controller = ref.read(backupControllerProvider.notifier);
    final isBusy = backupState.isLoading;

    return Scaffold(
      appBar: AppBar(title: const Text('Offline Backup & Restore')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: <Widget>[
          if (backupState.hasError) ...<Widget>[
            Card(
              color: Theme.of(context).colorScheme.errorContainer,
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Text(
                  '${backupState.error}',
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.onErrorContainer,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
          ],
          Card.outlined(
            child: Column(
              children: <Widget>[
                const ListTile(
                  leading: Icon(Icons.storage_outlined),
                  title: Text('Full SQLite Database (.db)'),
                  subtitle: Text(
                    'Exports or restores all months, budget caps, and expenses locally.',
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                  child: Row(
                    children: <Widget>[
                      Expanded(
                        child: FilledButton.icon(
                          onPressed: isBusy
                              ? null
                              : () => _runOperation(
                                  context,
                                  controller.exportSqlite,
                                  'SQLite export',
                                ),
                          icon: const Icon(Icons.upload_file_outlined),
                          label: const Text('Export .db'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: isBusy
                              ? null
                              : () => _runOperation(
                                  context,
                                  controller.importSqlite,
                                  'SQLite restore',
                                ),
                          icon: const Icon(Icons.download_outlined),
                          label: const Text('Restore .db'),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Card.outlined(
            child: Column(
              children: <Widget>[
                const ListTile(
                  leading: Icon(Icons.table_chart_outlined),
                  title: Text('Expenses Spreadsheet (.csv)'),
                  subtitle: Text(
                    'Portable CSV export or transactional import into local SQLite.',
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                  child: Row(
                    children: <Widget>[
                      Expanded(
                        child: FilledButton.tonalIcon(
                          onPressed: isBusy
                              ? null
                              : () => _runOperation(
                                  context,
                                  controller.exportCsv,
                                  'CSV export',
                                ),
                          icon: const Icon(Icons.file_download_outlined),
                          label: const Text('Export .csv'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: isBusy
                              ? null
                              : () => _runOperation(
                                  context,
                                  controller.importCsv,
                                  'CSV import',
                                ),
                          icon: const Icon(Icons.file_upload_outlined),
                          label: const Text('Import .csv'),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          if (isBusy) ...<Widget>[
            const SizedBox(height: 24),
            const Center(child: CircularProgressIndicator()),
          ],
        ],
      ),
    );
  }
}
