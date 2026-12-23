import 'package:flutter/material.dart';

class AppTheme {
  // Attendance Color Standards matching AGENTS.md
  static const Color presentLight = Color(0xFF1B5E20);
  static const Color presentDark = Color(0xFF81C784);

  static const Color absentLight = Color(0xFFB71C1C);
  static const Color absentDark = Color(0xFFEF5350);

  static const Color leaveLight = Color(0xFFE65100);
  static const Color leaveDark = Color(0xFFFFB74D);

  static const Color unmarked = Color(0xFF9E9E9E);

  // Brand Colors
  static const Color primaryAmber = Color(0xFFE05A10);
  static const Color primaryDark = Color(0xFFBF4805);

  static ThemeData lightTheme = ThemeData(
    useMaterial3: true,
    brightness: Brightness.light,
    colorScheme: const ColorScheme.light(
      primary: primaryAmber,
      onPrimary: Colors.white,
      surface: Color(0xFFFCFBF9),
      onSurface: Color(0xFF1E293B),
      surfaceContainerHighest: Color(0xFFF4F1EC),
    ),
    scaffoldBackgroundColor: const Color(0xFFFCFBF9),
    appBarTheme: const AppBarTheme(
      backgroundColor: Color(0xFFFCFBF9),
      elevation: 0,
      centerTitle: false,
      titleTextStyle: TextStyle(
        fontSize: 20,
        fontWeight: FontWeight.w800,
        color: Color(0xFF1E293B),
      ),
    ),
    cardTheme: CardTheme(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
        side: const BorderSide(color: Color(0xFFE2E8F0)),
      ),
      color: Colors.white,
    ),
  );

  static ThemeData darkTheme = ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    colorScheme: const ColorScheme.dark(
      primary: primaryAmber,
      onPrimary: Colors.white,
      surface: Color(0xFF0F172A),
      onSurface: Color(0xFFF8FAFC),
      surfaceContainerHighest: Color(0xFF1E293B),
    ),
    scaffoldBackgroundColor: const Color(0xFF0B1120),
    appBarTheme: const AppBarTheme(
      backgroundColor: Color(0xFF0F172A),
      elevation: 0,
      centerTitle: false,
      titleTextStyle: TextStyle(
        fontSize: 20,
        fontWeight: FontWeight.w800,
        color: Color(0xFFF8FAFC),
      ),
    ),
    cardTheme: CardTheme(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
        side: const BorderSide(color: Color(0xFF334155)),
      ),
      color: const Color(0xFF1E293B),
    ),
  );
}
