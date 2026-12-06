import 'package:flutter/material.dart';

class ThemeProvider extends ChangeNotifier {
  ThemeMode _themeMode = ThemeMode.dark;

  ThemeMode get themeMode => _themeMode;
  bool get isDarkMode => _themeMode == ThemeMode.dark;

  void toggleTheme() {
    _themeMode = isDarkMode ? ThemeMode.light : ThemeMode.dark;
    notifyListeners();
  }

  static final ThemeData lightTheme = ThemeData(
    useMaterial3: true,
    brightness: Brightness.light,
    colorScheme: ColorScheme.fromSeed(
      seedColor: const Color(0xFF0F766E),
      brightness: Brightness.light,
    ),
    scaffoldBackgroundColor: const Color(0xFFF5F7F8),
    cardTheme: CardThemeData(
      elevation: 1,
      color: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
    ),
  );

  static final ThemeData darkTheme = ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    colorScheme: const ColorScheme.dark(
      primary: Color(0xFF2DD4BF),
      onPrimary: Color(0xFF06201D),
      secondary: Color(0xFF94A3B8),
      onSecondary: Color(0xFF0F172A),
      surface: Color(0xFF141416),
      onSurface: Color(0xFFF1F5F9),
      surfaceContainerLowest: Color(0xFF0A0A0B),
      surfaceContainerLow: Color(0xFF121214),
      surfaceContainer: Color(0xFF1A1A1E),
      surfaceContainerHigh: Color(0xFF232328),
      surfaceContainerHighest: Color(0xFF2C2C32),
      outline: Color(0xFF3F3F46),
    ),
    scaffoldBackgroundColor: const Color(0xFF0A0A0B),
    appBarTheme: const AppBarTheme(
      backgroundColor: Color(0xFF121214),
      foregroundColor: Color(0xFFF4F4F5),
      elevation: 0,
    ),
    cardTheme: CardThemeData(
      elevation: 0,
      color: const Color(0xFF17171A),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: const BorderSide(color: Color(0xFF27272A)),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: const Color(0xFF17171A),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFF2E2E34)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFF2E2E34)),
      ),
    ),
  );
}