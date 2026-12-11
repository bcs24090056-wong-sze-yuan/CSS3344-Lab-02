import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:style_ts/theme_prefs.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    FlutterSecureStorage.setMockInitialValues({});
  });

  test('loadThemeMode defaults to true (dark)', () async {
    final isDark = await ThemePrefs.loadThemeMode();
    expect(isDark, isTrue);
  });

  test('saveThemeMode and loadThemeMode persist light/dark setting', () async {
    await ThemePrefs.saveThemeMode(false);
    expect(await ThemePrefs.loadThemeMode(), isFalse);

    await ThemePrefs.saveThemeMode(true);
    expect(await ThemePrefs.loadThemeMode(), isTrue);
  });
}
