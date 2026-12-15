import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'common/constants.dart';
import 'common/theme.dart';
import 'providers/settings_provider.dart';
import 'screens/history/history_screen.dart';
import 'screens/settings/settings_screen.dart';
import 'screens/timer/timer_screen.dart';
import 'widgets/floating_dock.dart';

/// Root widget: themes, and the three-screen shell.
class AdhdTimerApp extends ConsumerWidget {
  const AdhdTimerApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ThemeMode themeMode = ref.watch(
      settingsProvider.select((AppSettings settings) => settings.themeMode),
    );

    return MaterialApp(
      title: AppConstants.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: themeMode,
      home: const HomeShell(),
    );
  }
}

/// Holds the three screens so a running timer survives tab switches.
class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _index = 0;

  static const List<Widget> _screens = <Widget>[
    TimerScreen(),
    HistoryScreen(),
    SettingsScreen(),
  ];

  static const List<DockDestination> _destinations = <DockDestination>[
    DockDestination(
      label: 'Timer',
      icon: Icons.timer_outlined,
      activeIcon: Icons.timer,
    ),
    DockDestination(
      label: 'History',
      icon: Icons.grid_view_outlined,
      activeIcon: Icons.grid_view_rounded,
    ),
    DockDestination(
      label: 'Settings',
      icon: Icons.tune_outlined,
      activeIcon: Icons.tune_rounded,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true,
      body: IndexedStack(index: _index, children: _screens),
      bottomNavigationBar: FloatingDock(
        index: _index,
        destinations: _destinations,
        onSelected: (int value) => setState(() => _index = value),
      ),
    );
  }
}
