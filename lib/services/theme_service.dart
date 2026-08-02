import 'package:hive_flutter/hive_flutter.dart';

class ThemeService {
  ThemeService._();

  static const _boxName = 'settings';
  static const _themeKey = 'darkMode';

  static Future<Box> _box() async {
    return await Hive.openBox(_boxName);
  }

  static Future<bool> isDarkMode() async {
    final box = await _box();
    return box.get(_themeKey, defaultValue: false);
  }

  static Future<void> saveDarkMode(bool value) async {
    final box = await _box();
    await box.put(_themeKey, value);
  }
}