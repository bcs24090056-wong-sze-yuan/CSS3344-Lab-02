import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Helper to persist user's Light/Dark theme preference via Android Keystore.
class ThemePrefs {
  static const _storage = FlutterSecureStorage(
    aOptions: AndroidOptions(),
  );
  static const _key = 'app_theme_mode';

  /// Saves the user's Light/Dark theme preference as an encrypted key-value pair ('dark' or 'light').
  static Future<void> saveThemeMode(bool isDarkMode) async {
    final value = isDarkMode ? 'dark' : 'light';
    await _storage.write(key: _key, value: value);
  }

  /// Loads the saved theme preference from FlutterSecureStorage.
  /// Returns `true` for dark mode, `false` for light mode (defaults to `true`).
  static Future<bool> loadThemeMode() async {
    try {
      final value = await _storage.read(key: _key);
      if (value == 'light') return false;
      return true; // default to dark mode
    } catch (_) {
      return true;
    }
  }
}
