import 'package:exp_money/features/auth/domain/entities/auth_user.dart';

/// Authentication contract supporting Email/Password and Google Sign-In.
abstract interface class AuthRepository {
  bool get isFirebaseConfigured;

  Stream<AuthUser?> authStateChanges();

  AuthUser? get currentUser;

  Future<AuthUser> signInWithEmailAndPassword({
    required String email,
    required String password,
  });

  Future<AuthUser> registerWithEmailAndPassword({
    required String email,
    required String password,
    String? displayName,
  });

  Future<void> sendPasswordResetEmail(String email);

  Future<AuthUser?> signInWithGoogle();

  Future<void> signOut();
}
