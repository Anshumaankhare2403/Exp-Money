import 'dart:async';

import 'package:exp_money/core/config/app_config.dart';
import 'package:exp_money/core/providers/core_providers.dart';
import 'package:exp_money/core/theme/app_theme.dart';
import 'package:exp_money/features/analytics/presentation/screens/analytics_screen.dart';
import 'package:exp_money/features/auth/presentation/providers/auth_providers.dart';
import 'package:exp_money/features/auth/presentation/screens/sign_in_screen.dart';
import 'package:exp_money/features/backup/presentation/screens/backup_restore_screen.dart';
import 'package:exp_money/features/budgets/presentation/screens/budget_settings_screen.dart';
import 'package:exp_money/features/expenses/presentation/screens/activity_screen.dart';
import 'package:exp_money/features/expenses/presentation/screens/dashboard_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class ExpMoneyApp extends ConsumerWidget {
  const ExpMoneyApp({
    this.splashDuration = const Duration(milliseconds: 650),
    super.key,
  });

  final Duration splashDuration;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(appThemeModeProvider);

    return MaterialApp(
      title: AppConfig.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: themeMode,
      home: _BrandedLaunchGate(splashDuration: splashDuration),
    );
  }
}

class _BrandedLaunchGate extends StatefulWidget {
  const _BrandedLaunchGate({required this.splashDuration});

  final Duration splashDuration;

  @override
  State<_BrandedLaunchGate> createState() => _BrandedLaunchGateState();
}

class _BrandedLaunchGateState extends State<_BrandedLaunchGate> {
  late bool _showSplash;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _showSplash = widget.splashDuration > Duration.zero;
    if (_showSplash) {
      _timer = Timer(widget.splashDuration, () {
        if (mounted) {
          setState(() => _showSplash = false);
        }
      });
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final overlayStyle = isDark
        ? SystemUiOverlayStyle.light.copyWith(
            statusBarColor: Colors.transparent,
            systemNavigationBarColor: AppPalette.canvasDark,
            systemNavigationBarIconBrightness: Brightness.light,
          )
        : SystemUiOverlayStyle.dark.copyWith(
            statusBarColor: Colors.transparent,
            systemNavigationBarColor: AppPalette.cardLight,
            systemNavigationBarIconBrightness: Brightness.dark,
          );

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: overlayStyle,
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 350),
        switchInCurve: Curves.easeOutCubic,
        switchOutCurve: Curves.easeInCubic,
        child: _showSplash
            ? const _BrandedSplashScreen(key: ValueKey<String>('splash'))
            : const _AuthGate(key: ValueKey<String>('auth_gate')),
      ),
    );
  }
}

class _AuthGate extends ConsumerWidget {
  const _AuthGate({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authStateProvider);
    final localBypass = ref.watch(localOfflineBypassProvider);

    return authState.when(
      data: (user) {
        if (user != null || localBypass) {
          return const _AppShell(key: ValueKey<String>('app_shell'));
        }
        return const SignInScreen(key: ValueKey<String>('sign_in'));
      },
      loading: () =>
          const _BrandedSplashScreen(key: ValueKey<String>('auth_loading')),
      error: (_, _) => localBypass
          ? const _AppShell(key: ValueKey<String>('app_shell'))
          : const SignInScreen(key: ValueKey<String>('sign_in')),
    );
  }
}

class _BrandedSplashScreen extends StatelessWidget {
  const _BrandedSplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final brand = context.brandColors;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? AppPalette.canvasDark : brand.heroBackground,
      body: SafeArea(
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              SizedBox(
                width: 220,
                height: 220,
                child: Image.asset(
                  'assets/images/exp_money_wordmark.png',
                  fit: BoxFit.contain,
                  semanticLabel: 'EXP Money',
                ),
              ),
              const SizedBox(height: 20),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: brand.heroChipBackground,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  'Offline-First • Cloud Sync Ready',
                  style: TextStyle(
                    color: brand.heroForeground,
                    fontWeight: FontWeight.w700,
                    fontSize: 12,
                    letterSpacing: 0.3,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AppShell extends StatefulWidget {
  const _AppShell({super.key});

  @override
  State<_AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<_AppShell> {
  var _selectedIndex = 0;

  static const List<Widget> _pages = <Widget>[
    DashboardScreen(),
    ActivityScreen(),
    BudgetSettingsScreen(),
    AnalyticsScreen(),
    BackupRestoreScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _selectedIndex,
        children: _pages,
      ),
      bottomNavigationBar: DecoratedBox(
        decoration: BoxDecoration(
          border: Border(
            top: BorderSide(color: context.brandColors.cardBorder),
          ),
        ),
        child: NavigationBar(
          selectedIndex: _selectedIndex,
          labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
          onDestinationSelected: (index) =>
              setState(() => _selectedIndex = index),
          destinations: const <NavigationDestination>[
            NavigationDestination(
              icon: Icon(Icons.space_dashboard_outlined),
              selectedIcon: Icon(Icons.space_dashboard_rounded),
              label: 'Overview',
            ),
            NavigationDestination(
              icon: Icon(Icons.receipt_long_outlined),
              selectedIcon: Icon(Icons.receipt_long_rounded),
              label: 'Activity',
            ),
            NavigationDestination(
              icon: Icon(Icons.donut_large_outlined),
              selectedIcon: Icon(Icons.donut_large_rounded),
              label: 'Budgets',
            ),
            NavigationDestination(
              icon: Icon(Icons.insights_outlined),
              selectedIcon: Icon(Icons.insights_rounded),
              label: 'Analytics',
            ),
            NavigationDestination(
              icon: Icon(Icons.cloud_sync_outlined),
              selectedIcon: Icon(Icons.cloud_sync_rounded),
              label: 'Backup',
            ),
          ],
        ),
      ),
    );
  }
}
