import 'package:exp_money/core/config/app_config.dart';
import 'package:exp_money/core/theme/app_theme.dart';
import 'package:exp_money/features/backup/presentation/screens/backup_restore_screen.dart';
import 'package:exp_money/features/budgets/presentation/screens/budget_settings_screen.dart';
import 'package:exp_money/features/expenses/presentation/screens/dashboard_screen.dart';
import 'package:flutter/material.dart';

class ExpMoneyApp extends StatelessWidget {
  const ExpMoneyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: AppConfig.appName,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      home: const _AppShell(),
    );
  }
}

class _AppShell extends StatefulWidget {
  const _AppShell();

  @override
  State<_AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<_AppShell> {
  var _selectedIndex = 0;

  static const List<Widget> _pages = <Widget>[
    DashboardScreen(),
    BudgetSettingsScreen(),
    BackupRestoreScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _selectedIndex,
        children: _pages,
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (index) =>
            setState(() => _selectedIndex = index),
        destinations: const <NavigationDestination>[
          NavigationDestination(
            icon: Icon(Icons.dashboard_outlined),
            selectedIcon: Icon(Icons.dashboard),
            label: 'Dashboard',
          ),
          NavigationDestination(
            icon: Icon(Icons.pie_chart_outline),
            selectedIcon: Icon(Icons.pie_chart),
            label: 'Budgets',
          ),
          NavigationDestination(
            icon: Icon(Icons.save_alt_outlined),
            selectedIcon: Icon(Icons.save_alt),
            label: 'Backup',
          ),
        ],
      ),
    );
  }
}
