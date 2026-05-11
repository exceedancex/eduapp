import 'package:flutter/material.dart';

import 'models/app_models.dart';
import 'screens/home_screen.dart';
import 'screens/login_screen.dart';
import 'services/api_client.dart';

void main() {
  runApp(const EduPortalApp());
}

class EduPortalApp extends StatefulWidget {
  const EduPortalApp({super.key});

  @override
  State<EduPortalApp> createState() => _EduPortalAppState();
}

class _EduPortalAppState extends State<EduPortalApp> {
  final ApiClient _apiClient = ApiClient();
  AppUser? _currentUser;
  bool _largeTextEnabled = false;
  bool _highContrastEnabled = false;

  @override
  void dispose() {
    _apiClient.close();
    super.dispose();
  }

  void _handleLogin(AppUser user) {
    setState(() {
      _currentUser = user;
    });
  }

  void _handleLogout() {
    setState(() {
      _currentUser = null;
    });
  }

  void _setLargeTextEnabled(bool value) {
    setState(() {
      _largeTextEnabled = value;
    });
  }

  void _setHighContrastEnabled(bool value) {
    setState(() {
      _highContrastEnabled = value;
    });
  }

  ThemeData _buildTheme() {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: const Color(0xFF155E63),
      brightness: Brightness.light,
    );
    final effectiveColorScheme = _highContrastEnabled
        ? colorScheme.copyWith(
            primary: const Color(0xFF0F4F54),
            onPrimary: Colors.white,
            secondary: const Color(0xFF6B4E00),
            onSecondary: Colors.white,
            surface: Colors.white,
            onSurface: const Color(0xFF10191D),
            outline: const Color(0xFF1A2D33),
          )
        : colorScheme;

    return ThemeData(
      useMaterial3: true,
      colorScheme: effectiveColorScheme,
      scaffoldBackgroundColor: _highContrastEnabled
          ? const Color(0xFFF2EFE6)
          : const Color(0xFFF7F3EA),
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        foregroundColor: _highContrastEnabled
            ? const Color(0xFF10191D)
            : const Color(0xFF1A2D33),
        scrolledUnderElevation: 0,
      ),
      inputDecorationTheme: InputDecorationTheme(
        border: const OutlineInputBorder(
          borderRadius: BorderRadius.all(Radius.circular(16)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: const BorderRadius.all(Radius.circular(16)),
          borderSide: BorderSide(
            color: _highContrastEnabled
                ? const Color(0xFF1A2D33)
                : const Color(0xFFD4D9DA),
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: const BorderRadius.all(Radius.circular(16)),
          borderSide: BorderSide(
            color: effectiveColorScheme.primary,
            width: 2,
          ),
        ),
        filled: true,
        fillColor: Colors.white,
      ),
      cardTheme: CardThemeData(
        color: Colors.white,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(28),
          side: _highContrastEnabled
              ? const BorderSide(color: Color(0xFF1A2D33), width: 1.2)
              : BorderSide.none,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'School Portal',
      theme: _buildTheme(),
      builder: (context, child) {
        final mediaQuery = MediaQuery.of(context);
        return MediaQuery(
          data: mediaQuery.copyWith(
            textScaler: TextScaler.linear(_largeTextEnabled ? 1.15 : 1.0),
          ),
          child: child ?? const SizedBox.shrink(),
        );
      },
      home: AnimatedSwitcher(
        duration: const Duration(milliseconds: 220),
        child: _currentUser == null
            ? LoginScreen(
                key: const ValueKey('login-screen'),
                apiClient: _apiClient,
                onLogin: _handleLogin,
              )
            : HomeScreen(
                key: ValueKey(_currentUser!.email),
                user: _currentUser!,
                apiClient: _apiClient,
                onLogout: _handleLogout,
                largeTextEnabled: _largeTextEnabled,
                highContrastEnabled: _highContrastEnabled,
                onLargeTextChanged: _setLargeTextEnabled,
                onHighContrastChanged: _setHighContrastEnabled,
              ),
      ),
    );
  }
}
