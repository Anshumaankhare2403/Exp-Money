import 'package:exp_money/firebase_options.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:google_sign_in/google_sign_in.dart';

/// Holds Firebase initialization state so local offline mode degrades safely
/// when Firebase platform configuration is unavailable or unsupported.
class FirebaseBootstrap {
  const FirebaseBootstrap._({
    required this.isConfigured,
    this.errorMessage,
  });

  final bool isConfigured;
  final String? errorMessage;

  static FirebaseBootstrap current = const FirebaseBootstrap._(
    isConfigured: false,
  );

  static bool _googleSignInInitialized = false;

  static Future<void> ensureGoogleSignInInitialized() async {
    if (_googleSignInInitialized) {
      return;
    }
    await GoogleSignIn.instance.initialize();
    _googleSignInInitialized = true;
  }

  static Future<FirebaseBootstrap> initialize() async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) {
      current = const FirebaseBootstrap._(
        isConfigured: false,
        errorMessage: 'Firebase is only configured for Android builds.',
      );
      return current;
    }

    try {
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );
      await ensureGoogleSignInInitialized();
      current = const FirebaseBootstrap._(isConfigured: true);
    } on FirebaseException catch (e) {
      debugPrint('Firebase initialization skipped: ${e.message}');
      current = FirebaseBootstrap._(
        isConfigured: false,
        errorMessage: e.message ?? 'Firebase project not configured.',
      );
    } on PlatformException catch (e) {
      debugPrint('Firebase platform config missing: ${e.message}');
      current = FirebaseBootstrap._(
        isConfigured: false,
        errorMessage: e.message ?? 'Missing android/app/google-services.json.',
      );
    } on MissingPluginException catch (e) {
      debugPrint('Firebase plugin unavailable in host VM: ${e.message}');
      current = FirebaseBootstrap._(
        isConfigured: false,
        errorMessage: e.message,
      );
    }
    return current;
  }
}
