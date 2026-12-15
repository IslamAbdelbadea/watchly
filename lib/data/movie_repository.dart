import 'tmdb_api.dart';
import 'models/movie.dart';
import 'models/movie_details.dart';
import 'models/person.dart';

/// Session-level cache in front of [TmdbApi]. Lists are cheap to re-fetch but
/// keeping them for a few minutes makes tab switching feel instant.
class MovieRepository {
  MovieRepository({TmdbApi? api}) : _api = api ?? TmdbApi();

  final TmdbApi _api;

  bool isArabic = false;
  String region = 'EG';

  String get _language => isArabic ? 'ar' : 'en-US';

  static const Duration _ttl = Duration(minutes: 10);
  final Map<String, _CacheEntry> _cache = {};

  Future<T> _cached<T>(String key, Future<T> Function() load) async {
    final hit = _cache[key];
    if (hit != null && !hit.isStale) return hit.value as T;
    final value = await load();
    _cache[key] = _CacheEntry(value);
    return value;
  }

  void invalidate() => _cache.clear();

  Map<String, String> get _base => {'language': _language, 'region': region};

  Future<List<Movie>> trending() => _cached(
    'trending|$_language',
    () => _api.movieList('/trending/movie/day', query: _base),
  );

  Future<List<Movie>> nowPlaying() => _cached(
    'now_playing|$_language|$region',
    () => _api.movieList(
      '/movie/now_playing',
      query: _base,
      sortBy: 'release_date.desc',
    ),
  );

  Future<List<Movie>> upcoming() => _cached(
    'upcoming|$_language|$region',
    () => _api.movieList(
      '/movie/upcoming',
      query: _base,
      sortBy: 'release_date.asc',
    ),
  );

  Future<List<Movie>> popular() => _cached(
    'popular|$_language',
    () => _api.movieList('/movie/popular', query: _base),
  );

  Future<List<Movie>> topRated() => _cached(
    'top_rated|$_language',
    () => _api.movieList(
      '/movie/top_rated',
      query: _base,
      sortBy: 'vote_average.desc',
    ),
  );

  Future<List<Movie>> discover({
    required int genreId,
    String sortBy = 'popularity.desc',
    int page = 1,
  }) => _cached(
    'discover|$genreId|$sortBy|$page|$_language',
    () => _api.movieList(
      '/discover/movie',
      query: {
        ..._base,
        'with_genres': '$genreId',
        'sort_by': sortBy,
        'page': '$page',
        'vote_count.gte': sortBy == 'vote_average.desc' ? '200' : '0',
      },
    ),
  );

  Future<SearchResults> search(String query) => _api.search(query);

  Future<MovieDetails> details(int id) async {
    final key = 'details|$id|$_language|$region';
    final hit = _cache[key];
    if (hit != null && !hit.isStale) return hit.value as MovieDetails;

    final details = await _api.details(id);
    WatchProviders providers = WatchProviders.empty;
    try {
      providers = await _api.providers(id, region);
    } on ApiException {
      // Providers are optional: a missing region entry should not break details.
    }
    final withProviders = details.withProviders(providers);
    _cache[key] = _CacheEntry(withProviders);
    return withProviders;
  }

  Future<PersonDetails> person(int id) =>
      _cached('person|$id|$_language', () => _api.person(id));
}

class _CacheEntry {
  _CacheEntry(this.value) : _at = DateTime.now();

  final Object? value;
  final DateTime _at;

  bool get isStale => DateTime.now().difference(_at) > MovieRepository._ttl;
}
