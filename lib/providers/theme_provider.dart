import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../theme_manager.dart';

class ThemeProvider with ChangeNotifier {
  bool _isDarkMode = false;
  bool get isDarkMode => _isDarkMode;
  ThemeMode get themeMode => _isDarkMode ? ThemeMode.dark : ThemeMode.light;
  static const String _boxName = 'settings';
  static const String _themeKey = 'isDarkMode';

  ThemeProvider() {
    _loadThemeFromHive();
  }

  void toggleTheme() {
    _isDarkMode = !_isDarkMode;
    _saveThemeToHive();
    notifyListeners();
  }

  Future<void> _loadThemeFromHive() async {
    await Hive.initFlutter();
    final box = await Hive.openBox(_boxName);
    _isDarkMode = box.get(_themeKey, defaultValue: false);
    notifyListeners();
  }

  Future<void> _saveThemeToHive() async {
    final box = await Hive.openBox(_boxName);
    await box.put(_themeKey, _isDarkMode);
  }
}
