import 'package:flutter/material.dart';

import '../../core/config/app_config.dart';
import '../../core/theme/app_theme.dart';
import 'app_prefs.dart';

/// Holds theme, language and streaming region. Persisted between launches.
class SettingsController extends ChangeNotifier {
  SettingsController._();

  static final SettingsController instance = SettingsController._();

  ThemeMode _themeMode = ThemeMode.dark;
  Locale _locale = const Locale('en');
  String _region = AppConfig.fallbackRegion;

  ThemeMode get themeMode => _themeMode;
  Locale get locale => _locale;
  String get region => _region;
  bool get isArabic => _locale.languageCode == 'ar';

  void load() {
    final prefs = AppPrefs.instance;
    final storedTheme = prefs.getString(AppPrefs.themeModeKey);
    _themeMode = switch (storedTheme) {
      'light' => ThemeMode.light,
      'system' => ThemeMode.system,
      _ => ThemeMode.dark,
    };
    final storedLanguage = prefs.getString(AppPrefs.languageKey);
    if (storedLanguage == 'ar' || storedLanguage == 'en') {
      _locale = Locale(storedLanguage!);
    }
    final storedRegion = prefs.getString(AppPrefs.regionKey);
    if (storedRegion != null && storedRegion.isNotEmpty) {
      _region = storedRegion;
    }
  }

  ThemeData themeFor(Brightness brightness) =>
      AppTheme.build(brightness: brightness, isArabic: isArabic);

  Future<void> setThemeMode(ThemeMode mode) async {
    if (_themeMode == mode) return;
    _themeMode = mode;
    notifyListeners();
    await AppPrefs.instance.setString(AppPrefs.themeModeKey, switch (mode) {
      ThemeMode.light => 'light',
      ThemeMode.system => 'system',
      ThemeMode.dark => 'dark',
    });
  }

  Future<void> setLocale(Locale locale) async {
    if (_locale.languageCode == locale.languageCode) return;
    _locale = locale;
    notifyListeners();
    await AppPrefs.instance.setString(
      AppPrefs.languageKey,
      locale.languageCode,
    );
  }

  Future<void> toggleLanguage() => setLocale(Locale(isArabic ? 'en' : 'ar'));

  Future<void> setRegion(String region) async {
    if (_region == region) return;
    _region = region;
    notifyListeners();
    await AppPrefs.instance.setString(AppPrefs.regionKey, region);
  }
}

/// Regions offered in settings for "where to watch".
class StreamingRegion {
  const StreamingRegion(this.code, this.en, this.ar);

  final String code;
  final String en;
  final String ar;

  String label(bool isArabic) => isArabic ? ar : en;
}

const List<StreamingRegion> kRegions = [
  StreamingRegion('EG', 'Egypt', 'مصر'),
  StreamingRegion('SA', 'Saudi Arabia', 'السعودية'),
  StreamingRegion('AE', 'United Arab Emirates', 'الإمارات'),
  StreamingRegion('MA', 'Morocco', 'المغرب'),
  StreamingRegion('KW', 'Kuwait', 'الكويت'),
  StreamingRegion('GB', 'United Kingdom', 'المملكة المتحدة'),
  StreamingRegion('US', 'United States', 'الولايات المتحدة'),
];
