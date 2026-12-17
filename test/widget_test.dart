import 'package:exp_money/app.dart';
import 'package:exp_money/core/providers/core_providers.dart';
import 'package:exp_money/core/settings/balance_preferences.dart';
import 'package:exp_money/core/settings/user_profile_preferences.dart';
import 'package:exp_money/core/settings/user_profile_type.dart';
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
import 'package:exp_money/features/budgets/domain/entities/overall_monthly_budget_cap.dart';
import 'package:exp_money/features/budgets/domain/repositories/budget_repository.dart';
import 'package:exp_money/features/budgets/presentation/providers/budget_providers.dart';
import 'package:exp_money/features/expenses/domain/entities/expense.dart';
import 'package:exp_money/features/expenses/domain/entities/expense_category.dart';
import 'package:exp_money/features/expenses/domain/repositories/expense_repository.dart';
import 'package:exp_money/features/expenses/presentation/providers/expense_providers.dart';
import 'package:exp_money/features/expenses/presentation/screens/dashboard_screen.dart';
import 'package:exp_money/features/income/domain/entities/income.dart';
import 'package:exp_money/features/income/domain/entities/income_category.dart';
import 'package:exp_money/features/income/domain/entities/income_source.dart';
import 'package:exp_money/features/income/domain/repositories/income_repository.dart';
import 'package:exp_money/features/income/presentation/providers/income_providers.dart';
import 'package:exp_money/features/sync/domain/entities/sync_summary.dart';
import 'package:exp_money/features/sync/domain/repositories/sync_repository.dart';
import 'package:exp_money/features/sync/presentation/providers/sync_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockExpenseRepository extends Mock implements ExpenseRepository {}

class _MockBudgetRepository extends Mock implements BudgetRepository {}

class _MockIncomeRepository extends Mock implements IncomeRepository {}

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

class _FakeBalancePreferences implements BalancePreferences {
  final Map<String, int> _balances = <String, int>{};

  @override
  Future<int> loadOpeningBalanceCents({String? userId}) async =>
      _balances[userId ?? 'local'] ?? 0;

  @override
  Future<void> saveOpeningBalanceCents(
    int amountCents, {
    String? userId,
  }) async {
    _balances[userId ?? 'local'] = amountCents;
  }
}

class _FakeUserProfilePreferences implements UserProfilePreferences {
  final Map<String, UserProfileType> _types = <String, UserProfileType>{};

  @override
  Future<UserProfileType> loadUserType({String? userId}) async =>
      _types[userId ?? 'local'] ?? UserProfileType.workingProfessional;

  @override
  Future<void> saveUserType(
    UserProfileType userType, {
    String? userId,
  }) async {
    _types[userId ?? 'local'] = userType;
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
  late _MockIncomeRepository incomeRepository;
  late _MockBackupRepository backupRepository;
  late _MockAuthRepository authRepository;
  late _MockSyncRepository syncRepository;
  late _FakeThemePreferences themePreferences;
  late _FakeBalancePreferences balancePreferences;
  late _FakeUserProfilePreferences profilePreferences;

  const testUser = AuthUser(
    uid: 'uid_alice',
    email: 'alice@expmoney.app',
    displayName: 'Alice',
  );

  const sampleExpenses = <Expense>[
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
  ];

  const sampleIncomes = <Income>[
    Income(
      id: 1,
      monthKey: '2026-12',
      category: IncomeCategory.salary,
      sourceName: 'Primary Salary',
      title: 'December Salary',
      amountCents: 2500000,
      incomeDate: '2026-12-01',
      createdAtMs: 900,
      updatedAtMs: 900,
    ),
  ];

  setUp(() {
    expenseRepository = _MockExpenseRepository();
    budgetRepository = _MockBudgetRepository();
    incomeRepository = _MockIncomeRepository();
    backupRepository = _MockBackupRepository();
    authRepository = _MockAuthRepository();
    syncRepository = _MockSyncRepository();
    themePreferences = _FakeThemePreferences();
    balancePreferences = _FakeBalancePreferences();
    profilePreferences = _FakeUserProfilePreferences();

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
    ).thenAnswer((_) async => sampleExpenses);
    when(
      () => expenseRepository.getExpensesByYear(
        any(),
        userId: any(named: 'userId'),
      ),
    ).thenAnswer((_) async => sampleExpenses);
    when(
      () => expenseRepository.getAllExpenses(userId: any(named: 'userId')),
    ).thenAnswer((_) async => sampleExpenses);

    when(
      () => incomeRepository.getIncomesByMonth(
        '2026-12',
        userId: any(named: 'userId'),
      ),
    ).thenAnswer((_) async => sampleIncomes);
    when(
      () => incomeRepository.getIncomesByYear(
        any(),
        userId: any(named: 'userId'),
      ),
    ).thenAnswer((_) async => sampleIncomes);
    when(
      () => incomeRepository.getAllIncomes(userId: any(named: 'userId')),
    ).thenAnswer((_) async => sampleIncomes);
    when(
      () => incomeRepository.getIncomeSources(userId: any(named: 'userId')),
    ).thenAnswer(
      (_) async => const <IncomeSource>[
        IncomeSource(
          id: 1,
          name: 'Primary Salary',
          category: IncomeCategory.salary,
          isSystem: true,
          createdAtMs: 500,
          updatedAtMs: 500,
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
    when(
      () => budgetRepository.getOverallMonthlyCap(
        '2026-12',
        userId: any(named: 'userId'),
      ),
    ).thenAnswer((_) async => null);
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
            incomeRepositoryProvider.overrideWithValue(incomeRepository),
            themePreferencesProvider.overrideWithValue(themePreferences),
            balancePreferencesProvider.overrideWithValue(balancePreferences),
            userProfilePreferencesProvider.overrideWithValue(
              profilePreferences,
            ),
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

      // Sign-In screen displays User Type selector, Email/Password, Google Sign-In, and Local Mode
      expect(find.text('Local Mode'), findsOneWidget);
      expect(find.text('Welcome Back'), findsOneWidget);
      expect(find.text('Select User Type'), findsOneWidget);
      expect(find.text('Student'), findsOneWidget);
      expect(find.text('Working Professional'), findsOneWidget);
      expect(find.textContaining('sync your expenses'), findsNothing);
      expect(find.text('Continue in Local Mode'), findsOneWidget);

      final signInScrollable = find
          .descendant(
            of: find.byType(SignInScreen),
            matching: find.byType(Scrollable),
          )
          .first;
      await tester.scrollUntilVisible(
        find.text('Continue with Google'),
        150,
        scrollable: signInScrollable,
      );
      expect(find.text('Continue with Google'), findsOneWidget);

      await tester.scrollUntilVisible(
        find.text('Student'),
        -150,
        scrollable: signInScrollable,
      );
      await tester.tap(find.text('Student'));
      await tester.pumpAndSettle();

      await tester.scrollUntilVisible(
        find.text('Continue in Local Mode'),
        150,
        scrollable: signInScrollable,
      );
      await tester.tap(find.text('Continue in Local Mode'));
      await tester.pumpAndSettle();

      expect(find.text('EXP Money'), findsOneWidget);
      expect(find.text('Student • Local SQLite Mode'), findsOneWidget);
      expect(find.text('Add Allowance'), findsOneWidget);
      expect(find.text('December 2026'), findsOneWidget);
      expect(find.text('Total Account Balance'), findsOneWidget);
      expect(find.text('Set Opening Balance'), findsOneWidget);
      expect(find.text('Monthly Income'), findsOneWidget);
      expect(find.text('Monthly Expenses'), findsOneWidget);
      expect(find.text('Monthly Savings'), findsOneWidget);

      await tester.tap(find.text('Set Opening Balance'));
      await tester.pumpAndSettle();
      expect(find.text('Opening Wallet Balance'), findsOneWidget);
      await tester.enterText(find.byType(TextField), '20000');
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();
      expect(find.text('Opening: ₹20,000.00'), findsOneWidget);
      expect(find.text('₹36,000.00'), findsOneWidget);

      await tester.tap(find.text('Dark'));
      await tester.pumpAndSettle();

      expect(container.read(appThemeModeProvider), ThemeMode.dark);
      expect(await themePreferences.loadThemeMode(), ThemeMode.dark);
      final darkTheme = Theme.of(
        tester.element(find.byType(DashboardScreen)),
      );
      expect(darkTheme.scaffoldBackgroundColor, Colors.black);
      expect(darkTheme.colorScheme.surface, Colors.black);

      final dashboardScrollable = find
          .descendant(
            of: find.byType(DashboardScreen),
            matching: find.byType(Scrollable),
          )
          .first;

      await tester.scrollUntilVisible(
        find.text('Approaching budget cap'),
        200,
        scrollable: dashboardScrollable,
      );
      expect(find.text('Approaching budget cap'), findsOneWidget);

      await tester.scrollUntilVisible(
        find.text('Near cap (90%)'),
        200,
        scrollable: dashboardScrollable,
      );
      expect(find.text('Near cap (90%)'), findsOneWidget);

      await tester.scrollUntilVisible(
        find.text('Rent'),
        200,
        scrollable: dashboardScrollable,
      );
      expect(find.text('Rent'), findsOneWidget);

      await tester.scrollUntilVisible(
        find.text('December Salary'),
        200,
        scrollable: dashboardScrollable,
      );
      expect(find.text('December Salary'), findsOneWidget);
    },
  );

  testWidgets(
    'supports signed-in sync, Activity search, Analytics charts, DB restore confirmation, and Excel export',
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
          recordsProcessed: 2,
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
            incomeRepositoryProvider.overrideWithValue(incomeRepository),
            backupRepositoryProvider.overrideWithValue(backupRepository),
            themePreferencesProvider.overrideWithValue(themePreferences),
            balancePreferencesProvider.overrideWithValue(balancePreferences),
            userProfilePreferencesProvider.overrideWithValue(
              profilePreferences,
            ),
          ],
          child: const ExpMoneyApp(splashDuration: Duration.zero),
        ),
      );

      final container = ProviderScope.containerOf(
        tester.element(find.byType(ExpMoneyApp)),
      );
      container.read(selectedMonthKeyProvider.notifier).selectMonth('2026-12');
      await tester.pumpAndSettle();

      expect(find.text('Working Pro • alice@expmoney.app'), findsOneWidget);

      // Explore Activity tab search
      await tester.tap(find.text('Activity'));
      await tester.pumpAndSettle();
      expect(find.text('Activity & Search'), findsOneWidget);
      await tester.enterText(find.byType(TextField), 'Rent');
      await tester.pumpAndSettle();
      expect(find.text('Rent'), findsWidgets);
      expect(find.text('December Salary'), findsNothing);

      // Explore Analytics tab
      await tester.tap(find.text('Analytics'));
      await tester.pumpAndSettle();
      expect(find.text('Analytics & Reports'), findsOneWidget);
      expect(find.text('Working Professional View'), findsOneWidget);
      expect(find.text('Income vs. Expenses (2026)'), findsWidgets);

      // Explore Backup tab
      await tester.tap(find.text('Backup'));
      await tester.pumpAndSettle();

      expect(find.text('Account & Cloud Sync'), findsOneWidget);
      expect(find.text('Profile Type'), findsOneWidget);
      await tester.tap(find.text('Student'));
      await tester.pumpAndSettle();
      expect(find.text('alice@expmoney.app • Student'), findsOneWidget);
      await tester.tap(find.text('Sync Now'));
      await tester.pumpAndSettle();
      verify(() => syncRepository.syncNow('uid_alice')).called(1);

      final backupScrollable = find
          .descendant(
            of: find.byType(BackupRestoreScreen),
            matching: find.byType(Scrollable),
          )
          .first;

      await tester.scrollUntilVisible(
        find.text('Restore .db'),
        250,
        scrollable: backupScrollable,
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Restore .db'));
      await tester.pumpAndSettle();
      expect(find.text('Restore Database Backup?'), findsOneWidget);
      verifyNever(() => backupRepository.importSqliteDatabase());

      await tester.tap(find.text('Choose .db File'));
      await tester.pumpAndSettle();
      verify(() => backupRepository.importSqliteDatabase()).called(1);

      await tester.scrollUntilVisible(
        find.text('Export .xlsx'),
        250,
        scrollable: backupScrollable,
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
      when(
        () => budgetRepository.upsertOverallMonthlyCap(
          monthKey: any(named: 'monthKey'),
          capCents: any(named: 'capCents'),
          warningThresholdBps: any(named: 'warningThresholdBps'),
          userId: any(named: 'userId'),
        ),
      ).thenAnswer(
        (invocation) async => OverallMonthlyBudgetCap(
          monthKey: invocation.namedArguments[#monthKey] as String,
          capCents: invocation.namedArguments[#capCents] as int,
          warningThresholdBps:
              invocation.namedArguments[#warningThresholdBps] as int,
          createdAtMs: 1000,
          updatedAtMs: 1000,
        ),
      );
      when(() => authRepository.signOut()).thenAnswer((_) async {});

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            authRepositoryProvider.overrideWithValue(authRepository),
            syncRepositoryProvider.overrideWithValue(syncRepository),
            expenseRepositoryProvider.overrideWithValue(expenseRepository),
            budgetRepositoryProvider.overrideWithValue(budgetRepository),
            incomeRepositoryProvider.overrideWithValue(incomeRepository),
            themePreferencesProvider.overrideWithValue(themePreferences),
            balancePreferencesProvider.overrideWithValue(balancePreferences),
            userProfilePreferencesProvider.overrideWithValue(
              profilePreferences,
            ),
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

      // Edit Overall cap asynchronously.
      await tester.tap(find.text('Set Overall'));
      await tester.pumpAndSettle();
      expect(find.text('Overall Monthly Budget'), findsOneWidget);
      await tester.enterText(find.byType(TextField), '25000');
      await tester.tap(find.text('Save'));
      await tester.pump(const Duration(milliseconds: 50));
      await tester.pumpAndSettle();
      verify(
        () => budgetRepository.upsertOverallMonthlyCap(
          monthKey: '2026-12',
          capCents: 2500000,
        ),
      ).called(1);
      expect(find.text('Overall monthly budget updated.'), findsOneWidget);

      // Edit Fixed cap asynchronously (exercises keepAlive BudgetCapActions + dialog state).
      await tester.tap(find.text('Fixed').first);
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
