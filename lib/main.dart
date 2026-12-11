import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'aesthetic_screen.dart';
import 'auth_screen.dart';
import 'database.dart';
import 'models.dart';
import 'theme.dart';
import 'theme_prefs.dart';
import 'wardrobe_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  db = await AppDatabase.open();
  final initialDarkMode = await ThemePrefs.loadThemeMode();
  runApp(StyleApp(initialDarkMode: initialDarkMode));
}

class StyleApp extends StatefulWidget {
  const StyleApp({super.key, this.initialDarkMode = true});
  final bool initialDarkMode;

  @override
  State<StyleApp> createState() => _StyleAppState();
}

class _StyleAppState extends State<StyleApp> {
  User? _user;
  bool _changingStyle = false;
  late bool _isDarkMode;

  @override
  void initState() {
    super.initState();
    _isDarkMode = widget.initialDarkMode;
  }

  void _onLogin(User u) => setState(() {
        _user = u;
        _changingStyle = false;
      });

  void _onAestheticSaved(String id) => setState(() {
        _user = User(_user!.id, _user!.email, id);
        _changingStyle = false;
      });

  void _logout() => setState(() => _user = null);

  void _toggleTheme() {
    setState(() {
      _isDarkMode = !_isDarkMode;
    });
    ThemePrefs.saveThemeMode(_isDarkMode);
  }

  @override
  Widget build(BuildContext context) {
    final a = aestheticById(_user?.aesthetic);
    final accent = a == null ? AppColors.brand : Color(a.color);

    // Which screen to show: login -> picker -> wardrobe.
    Widget screen;
    if (_user == null) {
      screen = AuthScreen(onLogin: _onLogin);
    } else if (_user!.aesthetic == null || _changingStyle) {
      screen = AestheticPickerScreen(
        user: _user!,
        onSaved: _onAestheticSaved,
        onCancel: _user!.aesthetic == null
            ? null
            : () => setState(() => _changingStyle = false),
        onLogout: _logout,
      );
    } else {
      screen = WardrobeScreen(
        // New key when the style changes, so the wardrobe reloads.
        key: ValueKey('${_user!.id}-${_user!.aesthetic}'),
        user: _user!,
        onChangeStyle: () => setState(() => _changingStyle = true),
        onLogout: _logout,
        isDarkMode: _isDarkMode,
        onToggleTheme: _toggleTheme,
      );
    }

    return MaterialApp(
      title: 'StyleTS',
      debugShowCheckedModeBanner: false,
      theme: appTheme(accent, isDark: _isDarkMode),
      // Status-bar icons (Android).
      builder: (context, child) => AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle.light.copyWith(
          statusBarColor: Colors.transparent,
          systemNavigationBarColor:
              _isDarkMode ? AppColors.bg : const Color(0xFFF5F5F8),
          systemNavigationBarIconBrightness:
              _isDarkMode ? Brightness.light : Brightness.dark,
        ),
        child: child!,
      ),
      // Screens fade and slide in when they change.
      home: AnimatedSwitcher(
        duration: const Duration(milliseconds: 350),
        switchInCurve: Curves.easeOutCubic,
        switchOutCurve: Curves.easeInCubic,
        transitionBuilder: (child, animation) => FadeTransition(
          opacity: animation,
          child: SlideTransition(
            position: Tween(
              begin: const Offset(0, 0.03),
              end: Offset.zero,
            ).animate(animation),
            child: child,
          ),
        ),
        child: screen,
      ),
    );
  }
}
