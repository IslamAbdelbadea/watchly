import 'package:shared_preferences/shared_preferences.dart';

/// Thin wrapper so the rest of the app never touches SharedPreferences
/// directly. Initialised once in `main()`.
class AppPrefs {
  AppPrefs._();

  static SharedPreferences? _prefs;

  static Future<void> init() async {
    _prefs ??= await SharedPreferences.getInstance();
  }

  static SharedPreferences get instance {
    final prefs = _prefs;
    if (prefs == null) {
      throw StateError('AppPrefs.init() must be called before use');
    }
    return prefs;
  }

  static const String themeModeKey = 'themeMode';
  static const String languageKey = 'language';
  static const String regionKey = 'region';
  static const String onboardingKey = 'onboardingDone';
  static const String searchHistoryKey = 'searchHistory';
  static const String watchlistKey = 'watchlist';
  static const String historyKey = 'history';
  static const String favouritesKey = 'favorites';
  static const String movieCacheKey = 'movieCache';
}
