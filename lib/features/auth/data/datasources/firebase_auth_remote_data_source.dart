import 'package:exp_money/core/errors/exceptions.dart';
import 'package:exp_money/core/firebase/firebase_bootstrap.dart';
import 'package:exp_money/features/auth/domain/entities/auth_user.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';

abstract interface class FirebaseAuthRemoteDataSource {
  bool get isConfigured;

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

class FirebaseAuthRemoteDataSourceImpl implements FirebaseAuthRemoteDataSource {
  FirebaseAuthRemoteDataSourceImpl({
    FirebaseAuth? firebaseAuthOverride,
    GoogleSignIn? googleSignInOverride,
    bool? isConfiguredOverride,
  }) : _firebaseAuthOverride = firebaseAuthOverride,
       _googleSignInOverride = googleSignInOverride,
       _isConfiguredOverride = isConfiguredOverride;

  final FirebaseAuth? _firebaseAuthOverride;
  final GoogleSignIn? _googleSignInOverride;
  final bool? _isConfiguredOverride;

  var _googleInitialized = false;

  @override
  bool get isConfigured =>
      _isConfiguredOverride ?? FirebaseBootstrap.current.isConfigured;

  FirebaseAuth get _auth {
    final override = _firebaseAuthOverride;
    if (override != null) {
      return override;
    }
    if (!isConfigured) {
      throw const FirebaseNotConfiguredException();
    }
    return FirebaseAuth.instance;
  }

  GoogleSignIn get _googleSignIn =>
      _googleSignInOverride ?? GoogleSignIn.instance;

  AuthUser _mapUser(User user) {
    return AuthUser(
      uid: user.uid,
      email: user.email,
      displayName: user.displayName,
      photoUrl: user.photoURL,
      isEmailVerified: user.emailVerified,
    );
  }

  @override
  Stream<AuthUser?> authStateChanges() {
    if (!isConfigured) {
      return Stream<AuthUser?>.value(null);
    }
    return _auth.authStateChanges().map(
      (user) => user == null ? null : _mapUser(user),
    );
  }

  @override
  AuthUser? get currentUser {
    if (!isConfigured) {
      return null;
    }
    final user = _auth.currentUser;
    return user == null ? null : _mapUser(user);
  }

  @override
  Future<AuthUser> signInWithEmailAndPassword({
    required String email,
    required String password,
  }) async {
    try {
      final credential = await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      final user = credential.user;
      if (user == null) {
        throw const AuthOperationException('Sign-in returned no user account.');
      }
      return _mapUser(user);
    } on FirebaseAuthException catch (e) {
      throw AuthOperationException(_mapAuthErrorMessage(e), e);
    }
  }

  @override
  Future<AuthUser> registerWithEmailAndPassword({
    required String email,
    required String password,
    String? displayName,
  }) async {
    try {
      final credential = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      final user = credential.user;
      if (user == null) {
        throw const AuthOperationException(
          'Registration returned no user account.',
        );
      }
      final trimmedName = displayName?.trim();
      if (trimmedName != null && trimmedName.isNotEmpty) {
        await user.updateDisplayName(trimmedName);
        await user.reload();
      }
      final refreshed = _auth.currentUser ?? user;
      return _mapUser(refreshed);
    } on FirebaseAuthException catch (e) {
      throw AuthOperationException(_mapAuthErrorMessage(e), e);
    }
  }

  @override
  Future<void> sendPasswordResetEmail(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email.trim());
    } on FirebaseAuthException catch (e) {
      throw AuthOperationException(_mapAuthErrorMessage(e), e);
    }
  }

  @override
  Future<AuthUser?> signInWithGoogle() async {
    if (!isConfigured) {
      throw const FirebaseNotConfiguredException();
    }
    try {
      if (_googleSignInOverride == null) {
        await FirebaseBootstrap.ensureGoogleSignInInitialized();
      } else if (!_googleInitialized) {
        await _googleSignIn.initialize();
        _googleInitialized = true;
      }

      final googleAccount = await _googleSignIn.authenticate();
      final idToken = googleAccount.authentication.idToken;
      if (idToken == null || idToken.isEmpty) {
        throw const AuthOperationException(
          'Google Sign-In did not return an ID token. Verify SHA-1 fingerprint in Firebase Console.',
        );
      }

      final credential = GoogleAuthProvider.credential(idToken: idToken);
      final userCredential = await _auth.signInWithCredential(credential);
      final user = userCredential.user;
      if (user == null) {
        throw const AuthOperationException(
          'Google Sign-In returned no Firebase user.',
        );
      }
      return _mapUser(user);
    } on GoogleSignInException catch (e) {
      if (e.code == GoogleSignInExceptionCode.canceled) {
        return null;
      }
      throw AuthOperationException(
        e.description ?? 'Google Sign-In failed (${e.code.name}).',
        e,
      );
    } on FirebaseAuthException catch (e) {
      throw AuthOperationException(_mapAuthErrorMessage(e), e);
    }
  }

  @override
  Future<void> signOut() async {
    if (!isConfigured) {
      return;
    }
    try {
      await _googleSignIn.signOut();
    } on Object {
      // Ignore if user signed in via Email/Password only.
    }
    await _auth.signOut();
  }

  String _mapAuthErrorMessage(FirebaseAuthException e) {
    return switch (e.code) {
      'invalid-email' => 'Enter a valid email address.',
      'user-disabled' => 'This account has been disabled.',
      'user-not-found' ||
      'wrong-password' ||
      'invalid-credential' => 'Invalid email or password.',
      'email-already-in-use' =>
        'An account already exists for that email address.',
      'weak-password' => 'Choose a stronger password (at least 6 characters).',
      'too-many-requests' => 'Too many attempts. Try again shortly.',
      'network-request-failed' =>
        'Network unavailable. You can still log expenses offline.',
      _ => e.message ?? 'Authentication failed (${e.code}).',
    };
  }
}
