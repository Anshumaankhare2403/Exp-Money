import 'package:exp_money/core/providers/core_providers.dart';
import 'package:exp_money/core/settings/user_profile_type.dart';
import 'package:exp_money/core/theme/app_theme.dart';
import 'package:exp_money/core/widgets/brand_logo_badge.dart';
import 'package:exp_money/features/auth/presentation/providers/auth_providers.dart';
import 'package:exp_money/features/auth/presentation/widgets/user_profile_type_selector.dart';
import 'package:exp_money/features/backup/domain/entities/backup_operation_result.dart';
import 'package:exp_money/features/backup/presentation/providers/backup_providers.dart';
import 'package:exp_money/features/sync/presentation/providers/sync_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

class BackupRestoreScreen extends ConsumerWidget {
  const BackupRestoreScreen({super.key});

  Future<void> _confirmAndRestoreSqlite(
    BuildContext context,
    BackupController controller,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
        ),
        title: const Text('Restore Database Backup?'),
        content: const Text(
          'Restoring a .db backup will replace your current offline expenses and monthly budget caps with the data from the selected file.',
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Choose .db File'),
          ),
        ],
      ),
    );

    if (confirmed == true && context.mounted) {
      await _runOperation(
        context,
        controller.importSqlite,
        'SQLite restore',
      );
    }
  }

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
    final themeMode = ref.watch(appThemeModeProvider);
    final authUser = ref.watch(authStateProvider).value;
    final userType =
        ref.watch(activeUserProfileTypeProvider).value ??
        UserProfileType.workingProfessional;
    final authActionState = ref.watch(authControllerProvider);
    final syncState = ref.watch(syncControllerProvider);
    final isBusy = backupState.isLoading;
    final brand = context.brandColors;
    final theme = Theme.of(context);

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
          children: <Widget>[
            Text(
              'Account, Sync & Backup',
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: brand.heroBackground,
                borderRadius: BorderRadius.circular(24),
              ),
              child: Row(
                children: <Widget>[
                  const BrandLogoBadge(size: 52, borderRadius: 16),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          authUser != null
                              ? (authUser.displayName?.isNotEmpty == true
                                    ? authUser.displayName!
                                    : (authUser.email ?? 'Signed-In Account'))
                              : 'Local SQLite Mode',
                          style: theme.textTheme.titleMedium?.copyWith(
                            color: brand.heroForeground,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          authUser != null
                              ? '${authUser.email ?? authUser.uid} • ${userType.label}'
                              : 'Offline SQLite Mode • ${userType.label}',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: brand.heroForeground.withValues(alpha: 0.85),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      'Account & Cloud Sync',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 6),
                    if (authUser != null) ...<Widget>[
                      ref
                          .watch(lastSyncTimeProvider(authUser.uid))
                          .when(
                            data: (lastSync) => Text(
                              lastSync == null
                                  ? 'Not synced with Firestore yet.'
                                  : 'Last synced: ${DateFormat('MMM d, h:mm a').format(lastSync)}',
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                            ),
                            loading: () => const SizedBox.shrink(),
                            error: (_, _) => const SizedBox.shrink(),
                          ),
                      if (syncState.hasError) ...<Widget>[
                        const SizedBox(height: 6),
                        Text(
                          '${syncState.error}',
                          style: TextStyle(
                            color: brand.dangerAccent,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                      const SizedBox(height: 12),
                      Row(
                        children: <Widget>[
                          Expanded(
                            child: FilledButton.icon(
                              onPressed: syncState.isLoading
                                  ? null
                                  : () async {
                                      final summary = await ref
                                          .read(syncControllerProvider.notifier)
                                          .syncNow();
                                      if (context.mounted && summary != null) {
                                        ScaffoldMessenger.of(
                                          context,
                                        ).showSnackBar(
                                          SnackBar(
                                            content: Text(
                                              'Synced ${summary.pushedExpenses + summary.pushedBudgets} pushed, ${summary.pulledExpenses + summary.pulledBudgets} pulled.',
                                            ),
                                          ),
                                        );
                                      }
                                    },
                              icon: const Icon(Icons.sync_rounded),
                              label: Text(
                                syncState.isLoading ? 'Syncing...' : 'Sync Now',
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: authActionState.isLoading
                                  ? null
                                  : () => ref
                                        .read(authControllerProvider.notifier)
                                        .signOut(),
                              icon: const Icon(Icons.logout_rounded),
                              label: const Text('Sign Out'),
                            ),
                          ),
                        ],
                      ),
                    ] else ...<Widget>[
                      Text(
                        'Sign in with Email or Google to enable Firebase Cloud Firestore sync.',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 12),
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton.icon(
                          onPressed: () => ref
                              .read(localOfflineBypassProvider.notifier)
                              .disable(),
                          icon: const Icon(Icons.login_rounded),
                          label: const Text('Sign In / Create Account'),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      'Profile Type',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Customize dashboard insights, quick actions, and default categories for your role.',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 12),
                    UserProfileTypeSelector(
                      selected: userType,
                      onSelected: (type) => ref
                          .read(activeUserProfileTypeProvider.notifier)
                          .setUserType(type),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      'Appearance',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Switch between system default, light, or dark theme.',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      child: SegmentedButton<ThemeMode>(
                        segments: const <ButtonSegment<ThemeMode>>[
                          ButtonSegment<ThemeMode>(
                            value: ThemeMode.system,
                            icon: Icon(Icons.brightness_auto_rounded, size: 18),
                            label: Text('System'),
                          ),
                          ButtonSegment<ThemeMode>(
                            value: ThemeMode.light,
                            icon: Icon(Icons.light_mode_rounded, size: 18),
                            label: Text('Light'),
                          ),
                          ButtonSegment<ThemeMode>(
                            value: ThemeMode.dark,
                            icon: Icon(Icons.dark_mode_rounded, size: 18),
                            label: Text('Dark'),
                          ),
                        ],
                        selected: <ThemeMode>{themeMode},
                        onSelectionChanged: (selection) => ref
                            .read(appThemeModeProvider.notifier)
                            .setThemeMode(selection.first),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            if (backupState.hasError) ...<Widget>[
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: brand.dangerContainer,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Text(
                  '${backupState.error}',
                  style: TextStyle(
                    color: brand.dangerAccent,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(height: 12),
            ],
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Row(
                      children: <Widget>[
                        CircleAvatar(
                          backgroundColor: brand.fixedContainer,
                          child: Icon(
                            Icons.storage_rounded,
                            color: brand.fixedAccent,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Text(
                                'Full SQLite Database (.db)',
                                style: theme.textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              Text(
                                'Exact snapshot of all months, budget caps, and expenses.',
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: theme.colorScheme.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Row(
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
                            icon: const Icon(Icons.upload_file_rounded),
                            label: const Text('Export .db'),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: isBusy
                                ? null
                                : () => _confirmAndRestoreSqlite(
                                    context,
                                    controller,
                                  ),
                            icon: const Icon(Icons.download_rounded),
                            label: const Text('Restore .db'),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Row(
                      children: <Widget>[
                        CircleAvatar(
                          backgroundColor: brand.funContainer,
                          child: Icon(
                            Icons.table_chart_rounded,
                            color: brand.funAccent,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Text(
                                'Expenses Spreadsheet (.csv)',
                                style: theme.textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              Text(
                                'Portable CSV export or transactional import into local SQLite.',
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: theme.colorScheme.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Row(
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
                            icon: const Icon(Icons.file_download_rounded),
                            label: const Text('Export .csv'),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: isBusy
                                ? null
                                : () => _runOperation(
                                    context,
                                    controller.importCsv,
                                    'CSV import',
                                  ),
                            icon: const Icon(Icons.file_upload_rounded),
                            label: const Text('Import .csv'),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Row(
                      children: <Widget>[
                        CircleAvatar(
                          backgroundColor: brand.unexpectedContainer,
                          child: Icon(
                            Icons.grid_on_rounded,
                            color: brand.unexpectedAccent,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Text(
                                'Excel Workbook (.xlsx)',
                                style: theme.textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              Text(
                                'Multi-sheet Excel file with Expenses and Monthly Summary.',
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: theme.colorScheme.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton.tonalIcon(
                        onPressed: isBusy
                            ? null
                            : () => _runOperation(
                                context,
                                controller.exportExcel,
                                'Excel export',
                              ),
                        icon: const Icon(Icons.table_view_rounded),
                        label: const Text('Export .xlsx'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            if (isBusy) ...<Widget>[
              const SizedBox(height: 24),
              const Center(child: CircularProgressIndicator()),
            ],
          ],
        ),
      ),
    );
  }
}
