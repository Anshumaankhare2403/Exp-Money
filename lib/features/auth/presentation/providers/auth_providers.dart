import 'dart:async';

import 'package:exp_money/features/auth/data/datasources/firebase_auth_remote_data_source.dart';
import 'package:exp_money/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:exp_money/features/auth/domain/entities/auth_user.dart';
import 'package:exp_money/features/auth/domain/repositories/auth_repository.dart';
import 'package:exp_money/features/budgets/presentation/providers/budget_providers.dart';
import 'package:exp_money/features/expenses/presentation/providers/expense_providers.dart';
import 'package:exp_money/features/income/presentation/providers/income_providers.dart';
import 'package:exp_money/features/sync/presentation/providers/sync_providers.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'auth_providers.g.dart';

@Riverpod(keepAlive: true)
FirebaseAuthRemoteDataSource firebaseAuthRemoteDataSource(Ref ref) {
  return FirebaseAuthRemoteDataSourceImpl();
}

@Riverpod(keepAlive: true)
AuthRepository authRepository(Ref ref) {
  return AuthRepositoryImpl(ref.watch(firebaseAuthRemoteDataSourceProvider));
}

@Riverpod(keepAlive: true)
Stream<AuthUser?> authState(Ref ref) {
  return ref.watch(authRepositoryProvider).authStateChanges();
}

@Riverpod(keepAlive: true)
String? currentUserId(Ref ref) {
  return ref.watch(authStateProvider).value?.uid;
}

/// Allows continuing in local SQLite mode before `google-services.json` is added.
@Riverpod(keepAlive: true)
class LocalOfflineBypass extends _$LocalOfflineBypass {
  @override
  bool build() => false;

  void enable() => state = true;

  void disable() => state = false;
}

@Riverpod(keepAlive: true)
class AuthController extends _$AuthController {
  @override
  FutureOr<void> build() => null;

  Future<bool> signInWithEmail({
    required String email,
    required String password,
  }) async {
    state = const AsyncLoading();
    final nextState = await AsyncValue.guard(() async {
      final user = await ref
          .read(authRepositoryProvider)
          .signInWithEmailAndPassword(email: email, password: password);
      ref.read(localOfflineBypassProvider.notifier).disable();
      await _syncAfterLogin(user.uid);
    });
    if (ref.mounted) {
      state = nextState;
    }
    return !nextState.hasError;
  }

  Future<bool> registerWithEmail({
    required String email,
    required String password,
    String? displayName,
  }) async {
    state = const AsyncLoading();
    final nextState = await AsyncValue.guard(() async {
      final user = await ref
          .read(authRepositoryProvider)
          .registerWithEmailAndPassword(
            email: email,
            password: password,
            displayName: displayName,
          );
      ref.read(localOfflineBypassProvider.notifier).disable();
      await _syncAfterLogin(user.uid);
    });
    if (ref.mounted) {
      state = nextState;
    }
    return !nextState.hasError;
  }

  Future<bool> signInWithGoogle() async {
    state = const AsyncLoading();
    var didSignIn = false;
    final nextState = await AsyncValue.guard(() async {
      final user = await ref.read(authRepositoryProvider).signInWithGoogle();
      if (user != null) {
        didSignIn = true;
        ref.read(localOfflineBypassProvider.notifier).disable();
        await _syncAfterLogin(user.uid);
      }
    });
    if (ref.mounted) {
      state = nextState;
    }
    return didSignIn && !nextState.hasError;
  }

  Future<bool> sendPasswordReset(String email) async {
    state = const AsyncLoading();
    final nextState = await AsyncValue.guard(
      () => ref.read(authRepositoryProvider).sendPasswordResetEmail(email),
    );
    if (ref.mounted) {
      state = nextState;
    }
    return !nextState.hasError;
  }

  Future<void> signOut() async {
    final uid = ref.read(currentUserIdProvider);
    state = const AsyncLoading();
    final nextState = await AsyncValue.guard(() async {
      await ref.read(authRepositoryProvider).signOut();
      if (uid != null) {
        await ref.read(syncRepositoryProvider).clearSyncedUserData(uid);
      }
      ref
        ..invalidate(monthlyExpensesProvider)
        ..invalidate(yearlyExpensesProvider)
        ..invalidate(allExpensesProvider)
        ..invalidate(monthlyBudgetCapsProvider)
        ..invalidate(overallMonthlyCapProvider)
        ..invalidate(monthlyIncomesProvider)
        ..invalidate(yearlyIncomesProvider)
        ..invalidate(allIncomesProvider)
        ..invalidate(incomeSourcesProvider);
    });
    if (ref.mounted) {
      state = nextState;
    }
  }

  Future<void> _syncAfterLogin(String userId) async {
    try {
      await ref.read(syncRepositoryProvider).syncNow(userId);
      ref
        ..invalidate(monthlyExpensesProvider)
        ..invalidate(yearlyExpensesProvider)
        ..invalidate(allExpensesProvider)
        ..invalidate(monthlyBudgetCapsProvider)
        ..invalidate(overallMonthlyCapProvider)
        ..invalidate(monthlyIncomesProvider)
        ..invalidate(yearlyIncomesProvider)
        ..invalidate(allIncomesProvider)
        ..invalidate(incomeSourcesProvider)
        ..invalidate(lastSyncTimeProvider(userId));
    } on Object {
      // Login remains valid even if device is temporarily offline; pending rows sync later.
    }
  }
}
