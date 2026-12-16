import 'package:exp_money/features/auth/data/datasources/firebase_auth_remote_data_source.dart';
import 'package:exp_money/features/auth/domain/entities/auth_user.dart';
import 'package:exp_money/features/auth/domain/repositories/auth_repository.dart';

class AuthRepositoryImpl implements AuthRepository {
  const AuthRepositoryImpl(this._remoteDataSource);

  final FirebaseAuthRemoteDataSource _remoteDataSource;

  @override
  bool get isFirebaseConfigured => _remoteDataSource.isConfigured;

  @override
  Stream<AuthUser?> authStateChanges() => _remoteDataSource.authStateChanges();

  @override
  AuthUser? get currentUser => _remoteDataSource.currentUser;

  @override
  Future<AuthUser> signInWithEmailAndPassword({
    required String email,
    required String password,
  }) => _remoteDataSource.signInWithEmailAndPassword(
    email: email,
    password: password,
  );

  @override
  Future<AuthUser> registerWithEmailAndPassword({
    required String email,
    required String password,
    String? displayName,
  }) => _remoteDataSource.registerWithEmailAndPassword(
    email: email,
    password: password,
    displayName: displayName,
  );

  @override
  Future<void> sendPasswordResetEmail(String email) =>
      _remoteDataSource.sendPasswordResetEmail(email);

  @override
  Future<AuthUser?> signInWithGoogle() => _remoteDataSource.signInWithGoogle();

  @override
  Future<void> signOut() => _remoteDataSource.signOut();
}
