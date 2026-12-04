import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:provider/provider.dart';
import 'package:sqflite/sqflite.dart';
import 'package:sqflite_common_ffi_web/sqflite_ffi_web.dart';

import 'providers/expense_provider.dart';
import 'screens/home_screen.dart';

void main() {
  if (kIsWeb) {
    databaseFactory = databaseFactoryFfiWeb;
  }

  runApp(
    ChangeNotifierProvider(
      create: (_) => ExpenseProvider()
        ..loadExpenses()
        ..loadThemeMode(),
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ExpenseProvider>();
    const lightColorScheme = ColorScheme.light(
      primary: Color(0xFF1E5631),
      onPrimary: Colors.white,
      secondary: Color(0xFFE86A17),
      onSecondary: Colors.white,
      surface: Colors.white,
      onSurface: Color(0xFF2B1E17),
      onSurfaceVariant: Color(0xFF6E5A4F),
      outline: Color(0xFFE7DDD3),
    );
    const darkColorScheme = ColorScheme.dark(
      primary: Color(0xFF72A67E),
      onPrimary: Color(0xFF102318),
      secondary: Color(0xFFE8690F),
      onSecondary: Colors.white,
      surface: Color(0xFF1E221E),
      onSurface: Color(0xFFEDEDED),
      onSurfaceVariant: Color(0xFFB4B9B4),
      outline: Color(0xFF3A403A),
    );

    return MaterialApp(
      title: 'PeraWise',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: lightColorScheme,
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFFFAF7F2),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFFFAF7F2),
          foregroundColor: Color(0xFF2B1E17),
          elevation: 0,
        ),
        cardTheme: CardThemeData(
          color: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Color(0xFFE7DDD3)),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Color(0xFFE7DDD3)),
          ),
        ),
        textTheme: ThemeData.light().textTheme.apply(
          bodyColor: const Color(0xFF2B1E17),
          displayColor: const Color(0xFF2B1E17),
        ),
      ),
      darkTheme: ThemeData(
        colorScheme: darkColorScheme,
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFF121412),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF121412),
          foregroundColor: Color(0xFFEDEDED),
          elevation: 0,
        ),
        cardTheme: CardThemeData(
          color: const Color(0xFF1E221E),
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: const Color(0xFF1E221E),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Color(0xFF3A403A)),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Color(0xFF3A403A)),
          ),
        ),
        textTheme: ThemeData.dark().textTheme.apply(
          bodyColor: const Color(0xFFEDEDED),
          displayColor: const Color(0xFFEDEDED),
        ),
        filledButtonTheme: FilledButtonThemeData(
          style: FilledButton.styleFrom(
            backgroundColor: const Color(0xFFE8690F),
            foregroundColor: Colors.white,
          ),
        ),
      ),
      themeMode: provider.themeMode,
      home: const HomeScreen(),
    );
  }
}
