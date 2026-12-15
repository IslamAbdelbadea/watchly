import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../core/config/app_config.dart';
import 'models/movie.dart';
import 'models/movie_details.dart';
import 'models/person.dart';

enum ApiFailure { noKey, network, timeout, server, notFound, parse }

class ApiException implements Exception {
  const ApiException(this.failure, {this.statusCode, this.detail});

  final ApiFailure failure;
  final int? statusCode;
  final String? detail;

  @override
  String toString() => 'ApiException($failure, status: $statusCode)';
}

class SearchResults {
  const SearchResults({this.movies = const [], this.people = const []});

  final List<Movie> movies;
  final List<PersonSummary> people;

  bool get isEmpty => movies.isEmpty && people.isEmpty;

  static const SearchResults empty = SearchResults();
}

/// Thin client over the TMDB v3 API. The key comes from [AppConfig] and is
/// never written into the source.
class TmdbApi {
  TmdbApi({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;
  static const Duration _timeout = Duration(seconds: 15);

  Future<Map<String, dynamic>> _get(
    String path, [
    Map<String, String>? query,
  ]) async {
    if (!AppConfig.hasApiKey) {
      throw const ApiException(ApiFailure.noKey);
    }
    final uri = AppConfig.tmdbUri(path, {'include_adult': 'false', ...?query});
    try {
      final response = await _client.get(uri).timeout(_timeout);
      if (response.statusCode == 200) {
        final decoded = jsonDecode(utf8.decode(response.bodyBytes));
        if (decoded is Map<String, dynamic>) return decoded;
        throw const ApiException(ApiFailure.parse);
      }
      if (response.statusCode == 401) {
        throw const ApiException(ApiFailure.noKey, statusCode: 401);
      }
      if (response.statusCode == 404) {
        throw const ApiException(ApiFailure.notFound, statusCode: 404);
      }
      throw ApiException(ApiFailure.server, statusCode: response.statusCode);
    } on TimeoutException {
      throw const ApiException(ApiFailure.timeout);
    } on http.ClientException {
      throw const ApiException(ApiFailure.network);
    } on FormatException {
      throw const ApiException(ApiFailure.parse);
    }
  }

  List<Movie> _movies(Map<String, dynamic> json) {
    final results = json['results'];
    if (results is! List) return const [];
    return results
        .whereType<Map>()
        .map((item) => Movie.fromJson(Map<String, dynamic>.from(item)))
        .where((movie) => movie.id != 0)
        .toList();
  }

  Future<List<Movie>> movieList(
    String path, {
    Map<String, String>? query,
    String sortBy = '',
  }) async {
    final json = await _get(path, query);
    final movies = _movies(json);
    if (sortBy.isNotEmpty) sortMovies(movies, sortBy);
    return movies;
  }

  Future<SearchResults> search(String query, {int page = 1}) async {
    final json = await _get('/search/multi', {'query': query, 'page': '$page'});
    final results = json['results'];
    if (results is! List) return SearchResults.empty;

    final movies = <Movie>[];
    final people = <PersonSummary>[];
    for (final raw in results.whereType<Map>()) {
      final item = Map<String, dynamic>.from(raw);
      switch (item['media_type']) {
        case 'movie':
          final movie = Movie.fromJson(item);
          if (movie.id != 0) movies.add(movie);
        case 'person':
          final person = PersonSummary.fromJson(item);
          if (person.id != 0) people.add(person);
      }
    }
    return SearchResults(movies: movies, people: people);
  }

  Future<MovieDetails> details(int id) async {
    final json = await _get('/movie/$id', {
      'append_to_response': 'credits,videos,similar,recommendations',
    });
    return MovieDetails.fromJson(json);
  }

  Future<WatchProviders> providers(int id, String region) async {
    final json = await _get('/movie/$id/watch/providers');
    return WatchProviders.fromJson(json, region);
  }

  Future<PersonDetails> person(int id) async {
    final json = await _get('/person/$id', {
      'append_to_response': 'movie_credits',
    });
    return PersonDetails.fromJson(json);
  }

  void dispose() => _client.close();
}

/// Sorts in place. `sortBy` uses TMDB's sort_by vocabulary.
void sortMovies(List<Movie> movies, String sortBy) {
  switch (sortBy) {
    case 'release_date.desc':
      movies.sort((a, b) => b.releaseDate.compareTo(a.releaseDate));
    case 'release_date.asc':
      movies.sort((a, b) => a.releaseDate.compareTo(b.releaseDate));
    case 'vote_average.desc':
      movies.sort((a, b) {
        final byRating = b.voteAverage.compareTo(a.voteAverage);
        return byRating != 0 ? byRating : b.voteCount.compareTo(a.voteCount);
      });
    case 'original_title.asc':
      movies.sort(
        (a, b) => a.title.toLowerCase().compareTo(b.title.toLowerCase()),
      );
    default:
      movies.sort((a, b) => b.popularity.compareTo(a.popularity));
  }
}
