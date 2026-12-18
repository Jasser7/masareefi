import "package:flutter/material.dart";
import "package:flutter_localizations/flutter_localizations.dart";

import "screens/dashboard_screen.dart";
import "screens/entry_form_screen.dart";
import "screens/goals_screen.dart";
import "screens/settings_screen.dart";
import "screens/transactions_screen.dart";
import "state/app_state.dart";
import "theme/app_theme.dart";

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MizanyApp());
}

/// مصاريفي — إدارة المصروفات الشخصية والميزانية وأهداف الادخار.
class MizanyApp extends StatefulWidget {
  const MizanyApp({super.key});

  @override
  State<MizanyApp> createState() => _MizanyAppState();
}

class _MizanyAppState extends State<MizanyApp> {
  final AppState _state = AppState();

  @override
  void initState() {
    super.initState();
    _state.load();
  }

  @override
  void dispose() {
    _state.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _state,
      builder: (context, _) {
        return MaterialApp(
          title: "مصاريفي",
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light(),
          darkTheme: AppTheme.dark(),
          themeMode: _state.darkMode ? ThemeMode.dark : ThemeMode.light,
          // No pinned locale: direction follows the device language
          // (Arabic device → RTL, English device → LTR). Unsupported
          // locales fall back to Arabic.
          supportedLocales: const [Locale("ar"), Locale("en")],
          localeResolutionCallback: (deviceLocale, supportedLocales) {
            for (final supported in supportedLocales) {
              if (supported.languageCode == deviceLocale?.languageCode) {
                return supported;
              }
            }
            return const Locale("ar");
          },
          localizationsDelegates: const [
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          home: _state.loaded
              ? HomeShell(state: _state)
              : const Scaffold(
                  body: Center(child: CircularProgressIndicator()),
                ),
        );
      },
    );
  }
}

class HomeShell extends StatefulWidget {
  final AppState state;

  const HomeShell({super.key, required this.state});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _index = 0;

  static const _titles = ["مصاريفي", "المعاملات", "أهداف الادخار", "الإعدادات"];

  @override
  Widget build(BuildContext context) {
    final state = widget.state;
    final screens = [
      DashboardScreen(state: state),
      TransactionsScreen(state: state),
      GoalsScreen(state: state),
      SettingsScreen(state: state),
    ];
    return Scaffold(
      appBar: AppBar(
        title: Text(_titles[_index]),
        actions: [
          if (_index <= 1)
            Padding(
              padding: const EdgeInsetsDirectional.only(end: 8),
              child: FilledButton.icon(
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => EntryFormScreen(state: state),
                  ),
                ),
                icon: const Icon(Icons.add, size: 18),
                label: const Text("مصروف"),
                style: FilledButton.styleFrom(
                  visualDensity: VisualDensity.compact,
                  padding: const EdgeInsetsDirectional.symmetric(horizontal: 14),
                ),
              ),
            ),
          IconButton(
            icon: Icon(state.darkMode ? Icons.light_mode : Icons.dark_mode),
            tooltip: state.darkMode ? "الوضع النهاري" : "الوضع الليلي",
            onPressed: () => state.setDarkMode(!state.darkMode),
          ),
        ],
      ),
      body: AnimatedBuilder(
        animation: state,
        builder: (context, _) => screens[_index],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (index) => setState(() => _index = index),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: "الرئيسية",
          ),
          NavigationDestination(
            icon: Icon(Icons.receipt_long_outlined),
            selectedIcon: Icon(Icons.receipt_long),
            label: "المعاملات",
          ),
          NavigationDestination(
            icon: Icon(Icons.savings_outlined),
            selectedIcon: Icon(Icons.savings),
            label: "الأهداف",
          ),
          NavigationDestination(
            icon: Icon(Icons.settings_outlined),
            selectedIcon: Icon(Icons.settings),
            label: "الإعدادات",
          ),
        ],
      ),
    );
  }
}
