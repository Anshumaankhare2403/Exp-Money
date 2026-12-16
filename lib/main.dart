import 'package:exp_money/app.dart';
import 'package:exp_money/core/firebase/firebase_bootstrap.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await FirebaseBootstrap.initialize();
  runApp(
    const ProviderScope(
      child: ExpMoneyApp(),
    ),
  );
}
