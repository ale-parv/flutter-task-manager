import 'package:material_ui/material_ui.dart';

class AppTheme {
  static const Color primary = Color(0xFF5142C5);

  static final ThemeData lightTheme = ThemeData(
    brightness: Brightness.light,
    colorScheme: const ColorScheme.light(
      primaryContainer: Color(0xFF5142C5),
      primary: Color(0xFF5142C5),
      onPrimary: Colors.white,
      secondary: Color(0xFF7667DD),
      surface: Color(0xFFFFFFFF),
      onSurface: Color(0xFF191624),
      error: Color(0xFFE74C4C),
      onError: Colors.white,
      outline: Color(0xFFE8E4F2),
    ),

    scaffoldBackgroundColor: Color(0xFFFFF7FE),

    appBarTheme: const AppBarTheme(
      backgroundColor: Color(0xFF5142C5),
      foregroundColor: Colors.white,
      elevation: 0,
    ),

    textTheme: const TextTheme(
      titleLarge: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
      titleMedium: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
      titleSmall: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
      bodyLarge: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
      bodyMedium: TextStyle(fontSize: 16),
      bodySmall: TextStyle(fontSize: 14),
    ),

    bottomNavigationBarTheme: const BottomNavigationBarThemeData(
      backgroundColor: Color(0xFFFFFFFF),
      selectedItemColor: Color(0xFF5142C5),
      unselectedItemColor: Color(0xFFAAA2D9),
    ),

    floatingActionButtonTheme: const FloatingActionButtonThemeData(
      backgroundColor: Color(0xFF5142C5),
      foregroundColor: Colors.white,
    ),
  );

  static final ThemeData darkTheme = ThemeData(
    brightness: Brightness.dark,
    colorScheme: const ColorScheme.dark(
      primaryContainer: Color(0xFF211E30),
      primary: Color(0xFF5142C5),
      onPrimary: Colors.white,
      secondary: Color(0xFFB5A9FF),
      surface: Color(0xFF211E30),
      onSurface: Color(0xFFF4F0FF),
      error: Color(0xFFFF7777),
      onError: Color(0xFF191624),
      outline: Color(0xFF393548),
    ),

    scaffoldBackgroundColor: Color(0xFF151320),

    appBarTheme: const AppBarTheme(
      backgroundColor: Color(0xFF5142C5),
      foregroundColor: Colors.white,
      elevation: 0,
    ),

    textTheme: const TextTheme(
      titleLarge: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
      titleMedium: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
      titleSmall: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
      bodyLarge: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
      bodyMedium: TextStyle(fontSize: 16),
      bodySmall: TextStyle(fontSize: 14),
    ),

    bottomNavigationBarTheme: const BottomNavigationBarThemeData(
      backgroundColor: Color(0xFF211E30),
      selectedItemColor: Color(0xFFB5A9FF),
      unselectedItemColor: Color(0xFFAAA4BC),
    ),

    floatingActionButtonTheme: const FloatingActionButtonThemeData(
      backgroundColor: Color(0xFF5142C5),
      foregroundColor: Colors.white,
    ),
  );
}
