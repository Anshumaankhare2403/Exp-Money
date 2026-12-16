import 'package:exp_money/core/firebase/firebase_bootstrap.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  tearDown(() {
    debugDefaultTargetPlatformOverride = null;
  });

  test(
    'FirebaseBootstrap.initialize degrades safely on unsupported platforms',
    () async {
      debugDefaultTargetPlatformOverride = TargetPlatform.windows;

      final result = await FirebaseBootstrap.initialize();

      expect(result.isConfigured, isFalse);
      expect(result.errorMessage, isNotNull);
    },
  );

  test(
    'FirebaseBootstrap.initialize handles missing platform plugin in VM tests',
    () async {
      debugDefaultTargetPlatformOverride = TargetPlatform.android;

      final result = await FirebaseBootstrap.initialize();

      expect(result.isConfigured, isFalse);
    },
  );
}
