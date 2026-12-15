/// Central place for build-time configuration.
///
/// The TMDB key is never stored in the repository. Pass it at build time:
///   flutter run --dart-define=TMDB_API_KEY=your_key
/// or keep it in a local, git-ignored env file and use:
///   flutter run --dart-define-from-file=env.json
class AppConfig {
  const AppConfig._();

  static const String tmdbApiKey = String.fromEnvironment(
    'TMDB_API_KEY',
    defaultValue: '',
  );

  static bool get hasApiKey => tmdbApiKey.trim().isNotEmpty;

  static const String tmdbBaseUrl = 'https://api.themoviedb.org/3';
  static const String imageBaseUrl = 'https://image.tmdb.org/t/p';

  /// Region used for "where to watch" and cinema listings.
  static const String fallbackRegion = 'EG';

  static const int pageSize = 20;

  static Uri tmdbUri(String path, [Map<String, String>? query]) {
    final params = <String, String>{'api_key': tmdbApiKey, ...?query};
    return Uri.parse('$tmdbBaseUrl$path').replace(queryParameters: params);
  }

  static String imageUrl(String? path, {String size = 'w500'}) {
    if (path == null || path.isEmpty) return '';
    if (path.startsWith('http')) return path;
    return '$imageBaseUrl/$size$path';
  }

  static String posterUrl(String? path) => imageUrl(path, size: 'w500');
  static String smallPosterUrl(String? path) => imageUrl(path, size: 'w342');
  static String backdropUrl(String? path) => imageUrl(path, size: 'w780');
  static String profileUrl(String? path) => imageUrl(path, size: 'w185');
}
