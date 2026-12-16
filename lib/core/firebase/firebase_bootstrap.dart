import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:google_sign_in/google_sign_in.dart';

/// Holds Firebase initialization state so local offline mode degrades safely
/// when `android/app/google-services.json` has not been supplied yet.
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

  static Future<FirebaseBootstrap> initialize() async {
    try {
      await Firebase.initializeApp();
      await GoogleSignIn.instance.initialize();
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
