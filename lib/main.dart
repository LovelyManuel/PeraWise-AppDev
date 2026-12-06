import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';
import 'package:sqflite/sqflite.dart';
import 'package:sqflite_common_ffi_web/sqflite_ffi_web.dart';

import 'providers/expense_provider.dart';
import 'screens/home_screen.dart';
import 'screens/pin_entry_screen.dart';
import 'utils/app_strings.dart';

void main() {
  if (kIsWeb) {
    databaseFactory = databaseFactoryFfiWeb;
  }

  runApp(
    ChangeNotifierProvider(
      create: (_) => ExpenseProvider()..loadExpenses(),
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ExpenseProvider>();

    return MaterialApp(
      title: 'PeraWise',
      debugShowCheckedModeBanner: false,
      locale: provider.language.locale,
      supportedLocales: AppLanguage.values.map((language) => language.locale),
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      theme: _lightTheme,
      darkTheme: _darkTheme,
      themeMode: provider.isDarkMode ? ThemeMode.dark : ThemeMode.light,
      home: const _AppGate(),
    );
  }
}

class _AppGate extends StatelessWidget {
  const _AppGate();

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ExpenseProvider>();
    if (!provider.isReady) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    if (!provider.isUnlocked) return const PinEntryScreen();
    return const HomeScreen();
  }
}

final ThemeData _lightTheme = _buildTheme(
  brightness: Brightness.light,
  background: const Color(0xFFFAF7F2),
  surface: Colors.white,
  text: const Color(0xFF2B1E17),
  muted: const Color(0xFF6E5A4F),
  primary: const Color(0xFF1E5631),
  tint: const Color(0xFFEAF3EC),
);

final ThemeData _darkTheme = _buildTheme(
  brightness: Brightness.dark,
  background: const Color(0xFF16100D),
  surface: const Color(0xFF241914),
  text: const Color(0xFFFAF0E4),
  muted: const Color(0xFFC3AA98),
  primary: const Color(0xFF2E7D4B),
  tint: const Color(0xFF30271F),
);

ThemeData _buildTheme({
  required Brightness brightness,
  required Color background,
  required Color surface,
  required Color text,
  required Color muted,
  required Color primary,
  required Color tint,
}) {
  final scheme =
      ColorScheme.fromSeed(seedColor: primary, brightness: brightness).copyWith(
        primary: primary,
        onPrimary: Colors.white,
        secondary: const Color(0xFFE86A17),
        onSecondary: Colors.white,
        surface: surface,
        onSurface: text,
        surfaceContainerHighest: tint,
        error: const Color(0xFFE86A17),
        onError: Colors.white,
      );

  return ThemeData(
    colorScheme: scheme,
    useMaterial3: true,
    scaffoldBackgroundColor: background,
    appBarTheme: AppBarTheme(
      backgroundColor: background,
      foregroundColor: text,
      elevation: 0,
    ),
    cardTheme: CardThemeData(
      color: surface,
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: surface,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: muted.withValues(alpha: 0.35)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: muted.withValues(alpha: 0.35)),
      ),
    ),
    textTheme: ThemeData(brightness: brightness).textTheme
        .apply(bodyColor: text, displayColor: text),
  );
}
