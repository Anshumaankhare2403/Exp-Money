import 'package:exp_money/app.dart';
import 'package:exp_money/core/providers/core_providers.dart';
import 'package:exp_money/core/theme/theme_preferences.dart';
import 'package:exp_money/features/auth/domain/entities/auth_user.dart';
import 'package:exp_money/features/auth/domain/repositories/auth_repository.dart';
import 'package:exp_money/features/auth/presentation/providers/auth_providers.dart';
import 'package:exp_money/features/auth/presentation/screens/sign_in_screen.dart';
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
import 'package:exp_money/features/sync/domain/entities/sync_summary.dart';
import 'package:exp_money/features/sync/domain/repositories/sync_repository.dart';
import 'package:exp_money/features/sync/presentation/providers/sync_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockExpenseRepository extends Mock implements ExpenseRepository {}

class _MockBudgetRepository extends Mock implements BudgetRepository {}

class _MockBackupRepository extends Mock implements BackupRepository {}

class _MockAuthRepository extends Mock implements AuthRepository {}

class _MockSyncRepository extends Mock implements SyncRepository {}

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
  setUpAll(() {
    registerFallbackValue(
      const BudgetCap(
        monthKey: '2026-12',
        category: ExpenseCategory.fixed,
        capCents: 0,
        createdAtMs: 0,
        updatedAtMs: 0,
      ),
    );
  });

  late _MockExpenseRepository expenseRepository;
  late _MockBudgetRepository budgetRepository;
  late _MockBackupRepository backupRepository;
  late _MockAuthRepository authRepository;
  late _MockSyncRepository syncRepository;
  late _FakeThemePreferences themePreferences;

  const testUser = AuthUser(
    uid: 'uid_alice',
    email: 'alice@expmoney.app',
    displayName: 'Alice',
  );

  setUp(() {
    expenseRepository = _MockExpenseRepository();
    budgetRepository = _MockBudgetRepository();
    backupRepository = _MockBackupRepository();
    authRepository = _MockAuthRepository();
    syncRepository = _MockSyncRepository();
    themePreferences = _FakeThemePreferences();

    when(() => authRepository.isFirebaseConfigured).thenReturn(false);
    when(() => authRepository.authStateChanges()).thenAnswer(
      (_) => Stream<AuthUser?>.value(null),
    );
    when(() => authRepository.currentUser).thenReturn(null);

    when(
      () => expenseRepository.getExpensesByMonth(
        '2026-12',
        userId: any(named: 'userId'),
      ),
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
      () => budgetRepository.getCapsForMonth(
        '2026-12',
        userId: any(named: 'userId'),
      ),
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

  testWidgets(
    'shows SignInScreen, enters local mode, renders dashboard, and toggles pure-black dark mode',
    (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            authRepositoryProvider.overrideWithValue(authRepository),
            expenseRepositoryProvider.overrideWithValue(expenseRepository),
            budgetRepositoryProvider.overrideWithValue(budgetRepository),
            themePreferencesProvider.overrideWithValue(themePreferences),
          ],
          child: const ExpMoneyApp(
            splashDuration: Duration(milliseconds: 200),
          ),
        ),
      );

      expect(find.text('Offline-First • Cloud Sync Ready'), findsOneWidget);

      final container = ProviderScope.containerOf(
        tester.element(find.byType(ExpMoneyApp)),
      );
      container.read(selectedMonthKeyProvider.notifier).selectMonth('2026-12');

      await tester.pump(const Duration(milliseconds: 250));
      await tester.pumpAndSettle();

      // Sign-In screen displays icon hero, Email/Password, Google Sign-In, and Local Mode fallback
      expect(find.text('Local Mode'), findsOneWidget);
      expect(find.text('Welcome Back'), findsOneWidget);
      expect(find.textContaining('sync your expenses'), findsNothing);
      expect(find.text('Continue with Google'), findsOneWidget);
      expect(find.text('Continue in Local Mode'), findsOneWidget);

      await tester.tap(find.text('Continue in Local Mode'));
      await tester.pumpAndSettle();

      expect(find.text('EXP Money'), findsOneWidget);
      expect(find.text('December 2026'), findsOneWidget);
      expect(find.text('Monthly Expenditure'), findsOneWidget);
      expect(find.text('Approaching budget cap'), findsOneWidget);
      expect(find.text('Near cap (90%)'), findsOneWidget);

      await tester.tap(find.text('Dark'));
      await tester.pumpAndSettle();

      expect(container.read(appThemeModeProvider), ThemeMode.dark);
      expect(await themePreferences.loadThemeMode(), ThemeMode.dark);
      final darkTheme = Theme.of(
        tester.element(find.byType(DashboardScreen)),
      );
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
    },
  );

  testWidgets(
    'supports signed-in sync, DB restore confirmation, and Excel export',
    (tester) async {
      when(() => authRepository.isFirebaseConfigured).thenReturn(true);
      when(() => authRepository.authStateChanges()).thenAnswer(
        (_) => Stream<AuthUser?>.value(testUser),
      );
      when(() => authRepository.currentUser).thenReturn(testUser);
      when(() => syncRepository.getLastSyncTime('uid_alice')).thenAnswer(
        (_) async => null,
      );
      when(() => syncRepository.syncNow('uid_alice')).thenAnswer(
        (_) async => const SyncSummary(
          pushedExpenses: 1,
          pushedBudgets: 0,
          pulledExpenses: 2,
          pulledBudgets: 1,
          syncedAtMs: 5000,
        ),
      );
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
            authRepositoryProvider.overrideWithValue(authRepository),
            syncRepositoryProvider.overrideWithValue(syncRepository),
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

      expect(find.text('alice@expmoney.app'), findsOneWidget);

      await tester.tap(find.text('Backup'));
      await tester.pumpAndSettle();

      expect(find.text('Account & Cloud Sync'), findsOneWidget);
      await tester.tap(find.text('Sync Now'));
      await tester.pumpAndSettle();
      verify(() => syncRepository.syncNow('uid_alice')).called(1);

      await tester.drag(
        find.descendant(
          of: find.byType(BackupRestoreScreen),
          matching: find.byType(Scrollable),
        ),
        const Offset(0, -350),
      );
      await tester.pumpAndSettle();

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
    },
  );

  testWidgets(
    'saves monthly budget cap async without disposing provider Ref or dialog controllers',
    (tester) async {
      when(() => budgetRepository.upsertCap(any())).thenAnswer((
        invocation,
      ) async {
        await Future<void>.delayed(const Duration(milliseconds: 30));
        return invocation.positionalArguments.first as BudgetCap;
      });
      when(() => authRepository.signOut()).thenAnswer((_) async {});

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            authRepositoryProvider.overrideWithValue(authRepository),
            syncRepositoryProvider.overrideWithValue(syncRepository),
            expenseRepositoryProvider.overrideWithValue(expenseRepository),
            budgetRepositoryProvider.overrideWithValue(budgetRepository),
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

      // Open Forgot Password dialog on SignInScreen and cancel cleanly.
      final signInScrollable = find
          .descendant(
            of: find.byType(SignInScreen),
            matching: find.byType(Scrollable),
          )
          .first;
      final forgotFinder = find.text('Forgot password?');
      await tester.scrollUntilVisible(
        forgotFinder,
        150,
        scrollable: signInScrollable,
      );
      await tester.pumpAndSettle();
      await tester.tap(forgotFinder);
      await tester.pumpAndSettle();
      expect(find.text('Reset Password'), findsOneWidget);
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();

      // Enter local mode and navigate to Budgets tab.
      final localModeFinder = find.text('Continue in Local Mode');
      await tester.scrollUntilVisible(
        localModeFinder,
        -150,
        scrollable: signInScrollable,
      );
      await tester.pumpAndSettle();
      await tester.tap(localModeFinder);
      await tester.pumpAndSettle();

      await tester.tap(find.text('Budgets'));
      await tester.pumpAndSettle();
      expect(find.text('Monthly Budgets'), findsOneWidget);

      // Edit Fixed cap asynchronously (exercises keepAlive BudgetCapActions + dialog state).
      await tester.tap(find.text('Fixed'));
      await tester.pumpAndSettle();
      expect(find.text('Fixed Budget Cap'), findsOneWidget);

      await tester.enterText(find.byType(TextField), '200000');
      await tester.tap(find.text('Save'));
      await tester.pump(const Duration(milliseconds: 50));
      await tester.pumpAndSettle();

      verify(() => budgetRepository.upsertCap(any())).called(1);
      expect(find.text('Fixed Budget Cap'), findsNothing);
      expect(find.text('Fixed budget cap updated.'), findsOneWidget);

      await tester.tap(find.text('Overview'));
      await tester.pumpAndSettle();
      expect(find.text('EXP Money'), findsOneWidget);
    },
  );
}
