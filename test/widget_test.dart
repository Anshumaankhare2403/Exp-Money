import 'package:exp_money/app.dart';
import 'package:exp_money/core/providers/core_providers.dart';
import 'package:exp_money/core/theme/theme_preferences.dart';
import 'package:exp_money/features/backup/domain/entities/backup_format.dart';
import 'package:exp_money/features/backup/domain/entities/backup_operation_result.dart';
import 'package:exp_money/features/backup/domain/repositories/backup_repository.dart';
import 'package:exp_money/features/backup/presentation/providers/backup_providers.dart';
import 'package:exp_money/features/backup/presentation/screens/backup_restore_screen.dart';
import 'package:exp_money/features/budgets/domain/entities/budget_cap.dart';
import 'package:exp_money/features/budgets/domain/repositories/budget_repository.dart';
import 'package:exp_money/features/budgets/presentation/providers/budget_providers.dart';
import 'package:exp_money/features/expenses/domain/entities/expense.dart';
import 'package:exp_money/features/expenses/domain/entities/expense_category.dart';
import 'package:exp_money/features/expenses/domain/repositories/expense_repository.dart';
import 'package:exp_money/features/expenses/presentation/providers/expense_providers.dart';
import 'package:exp_money/features/expenses/presentation/screens/dashboard_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockExpenseRepository extends Mock implements ExpenseRepository {}

class _MockBudgetRepository extends Mock implements BudgetRepository {}

class _MockBackupRepository extends Mock implements BackupRepository {}

class _FakeThemePreferences implements ThemePreferences {
  ThemeMode _mode = ThemeMode.light;

  @override
  Future<ThemeMode> loadThemeMode() async => _mode;

  @override
  Future<void> saveThemeMode(ThemeMode mode) async {
    _mode = mode;
  }
}

void main() {
  late _MockExpenseRepository expenseRepository;
  late _MockBudgetRepository budgetRepository;
  late _MockBackupRepository backupRepository;
  late _FakeThemePreferences themePreferences;

  setUp(() {
    expenseRepository = _MockExpenseRepository();
    budgetRepository = _MockBudgetRepository();
    backupRepository = _MockBackupRepository();
    themePreferences = _FakeThemePreferences();

    when(
      () => expenseRepository.getExpensesByMonth('2026-12'),
    ).thenAnswer(
      (_) async => const <Expense>[
        Expense(
          id: 1,
          monthKey: '2026-12',
          category: ExpenseCategory.fixed,
          title: 'Rent',
          amountCents: 900000,
          expenseDate: '2026-12-01',
          createdAtMs: 1000,
          updatedAtMs: 1000,
        ),
      ],
    );

    when(
      () => budgetRepository.getCapsForMonth('2026-12'),
    ).thenAnswer(
      (_) async => const <ExpenseCategory, BudgetCap>{
        ExpenseCategory.fixed: BudgetCap(
          id: 1,
          monthKey: '2026-12',
          category: ExpenseCategory.fixed,
          capCents: 1000000,
          createdAtMs: 1000,
          updatedAtMs: 1000,
        ),
      },
    );
  });

  testWidgets('renders branded splash, dashboard, and toggles light/dark mode', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          expenseRepositoryProvider.overrideWithValue(expenseRepository),
          budgetRepositoryProvider.overrideWithValue(budgetRepository),
          themePreferencesProvider.overrideWithValue(themePreferences),
        ],
        child: const ExpMoneyApp(
          splashDuration: Duration(milliseconds: 200),
        ),
      ),
    );

    // Branded launch splash is displayed initially
    expect(find.text('100% Offline • Local SQLite'), findsOneWidget);

    final container = ProviderScope.containerOf(
      tester.element(find.byType(ExpMoneyApp)),
    );
    container.read(selectedMonthKeyProvider.notifier).selectMonth('2026-12');

    // Advance past splash timer + AnimatedSwitcher transition
    await tester.pump(const Duration(milliseconds: 250));
    await tester.pumpAndSettle();

    expect(find.text('EXP Money'), findsOneWidget);
    expect(find.text('December 2026'), findsOneWidget);
    expect(find.text('Monthly Expenditure'), findsOneWidget);
    expect(find.text('Approaching budget cap'), findsOneWidget);
    expect(find.text('Near cap (90%)'), findsOneWidget);
    expect(find.text('Overview'), findsOneWidget);
    expect(find.text('Budgets'), findsOneWidget);
    expect(find.text('Backup'), findsOneWidget);

    // Initially light mode -> toggle button shows 'Dark'; tapping switches to dark mode
    expect(find.text('Dark'), findsOneWidget);
    await tester.tap(find.text('Dark'));
    await tester.pumpAndSettle();

    expect(container.read(appThemeModeProvider), ThemeMode.dark);
    expect(await themePreferences.loadThemeMode(), ThemeMode.dark);
    expect(find.text('Light'), findsOneWidget);
    final darkTheme = Theme.of(tester.element(find.byType(DashboardScreen)));
    expect(darkTheme.scaffoldBackgroundColor, Colors.black);
    expect(darkTheme.colorScheme.surface, Colors.black);

    await tester.scrollUntilVisible(
      find.text('Rent'),
      200,
      scrollable: find
          .descendant(
            of: find.byType(DashboardScreen),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    expect(find.text('Rent'), findsOneWidget);
  });

  testWidgets('prompts for confirmation before restoring SQLite .db backup', (
    tester,
  ) async {
    when(() => backupRepository.importSqliteDatabase()).thenAnswer(
      (_) async => null,
    );
    when(() => backupRepository.exportExpensesExcel()).thenAnswer(
      (_) async => const BackupOperationResult(
        format: BackupFormat.excel,
        recordsProcessed: 1,
        savedFileName: 'exp_money_expenses.xlsx',
      ),
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          expenseRepositoryProvider.overrideWithValue(expenseRepository),
          budgetRepositoryProvider.overrideWithValue(budgetRepository),
          backupRepositoryProvider.overrideWithValue(backupRepository),
          themePreferencesProvider.overrideWithValue(themePreferences),
        ],
        child: const ExpMoneyApp(splashDuration: Duration.zero),
      ),
    );

    final container = ProviderScope.containerOf(
      tester.element(find.byType(ExpMoneyApp)),
    );
    container.read(selectedMonthKeyProvider.notifier).selectMonth('2026-12');
    await tester.pumpAndSettle();

    await tester.tap(find.text('Backup'));
    await tester.pumpAndSettle();

    expect(find.text('Appearance'), findsOneWidget);

    await tester.tap(
      find.descendant(
        of: find.byType(BackupRestoreScreen),
        matching: find.text('Dark'),
      ),
    );
    await tester.pumpAndSettle();
    expect(container.read(appThemeModeProvider), ThemeMode.dark);

    await tester.tap(
      find.descendant(
        of: find.byType(BackupRestoreScreen),
        matching: find.text('System'),
      ),
    );
    await tester.pumpAndSettle();
    expect(container.read(appThemeModeProvider), ThemeMode.system);

    await tester.tap(find.text('Restore .db'));
    await tester.pumpAndSettle();

    expect(find.text('Restore Database Backup?'), findsOneWidget);
    verifyNever(() => backupRepository.importSqliteDatabase());

    await tester.tap(find.text('Choose .db File'));
    await tester.pumpAndSettle();

    verify(() => backupRepository.importSqliteDatabase()).called(1);

    await tester.drag(
      find.descendant(
        of: find.byType(BackupRestoreScreen),
        matching: find.byType(Scrollable),
      ),
      const Offset(0, -350),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Export .xlsx'));
    await tester.pumpAndSettle();

    verify(() => backupRepository.exportExpensesExcel()).called(1);
    expect(find.text('Excel export complete (1 records).'), findsOneWidget);
  });
}
