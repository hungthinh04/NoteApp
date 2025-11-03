import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ThemeProvider with ChangeNotifier {
  ThemeMode _themeMode = ThemeMode.light;
  String _themeName = 'light'; // light, dark, sepia

  ThemeMode get themeMode => _themeMode;
  String get themeName => _themeName;

  ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: Colors.blue,
        brightness: Brightness.light,
      ),
      cardTheme: CardThemeData(
        elevation: 2,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    );
  }

  ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: Colors.blue,
        brightness: Brightness.dark,
      ),
      cardTheme: CardThemeData(
        elevation: 2,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    );
  }

  ThemeData get sepiaTheme {
    return ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: const Color(0xFFD4A574), // Sepia color
        brightness: Brightness.light,
      ),
      scaffoldBackgroundColor: const Color(0xFFF4E4BC),
      cardTheme: CardThemeData(
        elevation: 2,
        color: const Color(0xFFFFF8E8),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    );
  }

  Future<void> loadTheme() async {
    final prefs = await SharedPreferences.getInstance();
    final themeName = prefs.getString('theme') ?? 'light';
    setTheme(themeName);
  }

  Future<void> setTheme(String theme) async {
    _themeName = theme;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('theme', theme);

    switch (theme) {
      case 'dark':
        _themeMode = ThemeMode.dark;
        break;
      case 'sepia':
        // Sepia sẽ dùng light theme với custom colors
        _themeMode = ThemeMode.light;
        break;
      default:
        _themeMode = ThemeMode.light;
    }

    notifyListeners();
  }
}

