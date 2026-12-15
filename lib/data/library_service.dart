import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import 'auth_service.dart';
import 'local/app_prefs.dart';
import 'models/movie.dart';

/// Watchlist, favourites and view history.
///
/// Ids live in SharedPreferences (same keys the previous version used) so an
/// upgrade keeps the user's lists, and the full movie record is cached next to
/// them so the lists render offline. Signed-in users also sync to the
/// `users/{uid}` document, which keeps the original Firestore field names.
class LibraryService extends ChangeNotifier {
  LibraryService._();

  static final LibraryService instance = LibraryService._();

  static const int _historyLimit = 40;
  static const int _cacheLimit = 200;

  List<String> _watchlist = [];
  List<String> _favourites = [];
  List<String> _history = [];
  final Map<int, Movie> _movies = {};

  void load() {
    final prefs = AppPrefs.instance;
    _watchlist = prefs.getStringList(AppPrefs.watchlistKey) ?? [];
    _favourites = prefs.getStringList(AppPrefs.favouritesKey) ?? [];
    _history = prefs.getStringList(AppPrefs.historyKey) ?? [];
    final raw = prefs.getString(AppPrefs.movieCacheKey);
    if (raw != null && raw.isNotEmpty) {
      try {
        final decoded = jsonDecode(raw);
        if (decoded is Map) {
          decoded.forEach((key, value) {
            final id = int.tryParse('$key');
            if (id != null && value is Map) {
              _movies[id] = Movie.fromJson(Map<String, dynamic>.from(value));
            }
          });
        }
      } catch (_) {
        // A corrupt cache is not worth crashing over.
      }
    }
  }

  List<Movie> get watchlist => _resolve(_watchlist);
  List<Movie> get favourites => _resolve(_favourites);
  List<Movie> get history => _resolve(_history);

  int get watchlistCount => _watchlist.length;
  int get favouritesCount => _favourites.length;
  int get historyCount => _history.length;

  bool inWatchlist(int id) => _watchlist.contains('$id');
  bool inFavourites(int id) => _favourites.contains('$id');

  List<Movie> _resolve(List<String> ids) {
    return ids
        .map((id) => _movies[int.tryParse(id)])
        .whereType<Movie>()
        .toList(growable: false);
  }

  Future<bool> toggleWatchlist(Movie movie) async {
    final id = '${movie.id}';
    final added = !_watchlist.contains(id);
    _watchlist = added
        ? [id, ..._watchlist]
        : _watchlist.where((item) => item != id).toList();
    _remember(movie);
    await _persist();
    return added;
  }

  Future<bool> toggleFavourite(Movie movie) async {
    final id = '${movie.id}';
    final added = !_favourites.contains(id);
    _favourites = added
        ? [id, ..._favourites]
        : _favourites.where((item) => item != id).toList();
    _remember(movie);
    await _persist();
    return added;
  }

  Future<void> recordView(Movie movie) async {
    final id = '${movie.id}';
    _history = [
      id,
      ..._history.where((item) => item != id),
    ].take(_historyLimit).toList();
    _remember(movie);
    await _persist();
  }

  Future<void> clearHistory() async {
    _history = [];
    await _persist();
  }

  void _remember(Movie movie) {
    _movies[movie.id] = movie;
    if (_movies.length > _cacheLimit) {
      final keep = {..._watchlist, ..._favourites, ..._history};
      final removable = _movies.keys
          .where((id) => !keep.contains('$id'))
          .toList();
      for (final id in removable.take(_movies.length - _cacheLimit)) {
        _movies.remove(id);
      }
    }
  }

  Future<void> _persist() async {
    notifyListeners();
    final prefs = AppPrefs.instance;
    await prefs.setStringList(AppPrefs.watchlistKey, _watchlist);
    await prefs.setStringList(AppPrefs.favouritesKey, _favourites);
    await prefs.setStringList(AppPrefs.historyKey, _history);
    await prefs.setString(
      AppPrefs.movieCacheKey,
      jsonEncode(_movies.map((id, movie) => MapEntry('$id', movie.toJson()))),
    );
    await _pushToRemote();
  }

  Future<void> _pushToRemote() async {
    if (!AuthService.instance.isAvailable) return;
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;
    try {
      await FirebaseFirestore.instance.collection('users').doc(user.uid).set({
        'watchlist': _watchlist,
        'favorites': _favourites,
        'history': _history,
      }, SetOptions(merge: true));
    } catch (error) {
      // Offline writes are queued by Firestore; a hard failure must not block the UI.
      debugPrint('Library sync failed: $error');
    }
  }

  /// Pulls the remote lists after sign-in and merges them with local ones.
  Future<void> syncFromRemote() async {
    if (!AuthService.instance.isAvailable) return;
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;
    try {
      final doc = await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .get();
      final data = doc.data();
      if (data == null) return;
      List<String> read(String key) =>
          (data[key] as List?)?.map((item) => '$item').toList() ?? const [];
      _watchlist = {...read('watchlist'), ..._watchlist}.toList();
      _favourites = {...read('favorites'), ..._favourites}.toList();
      _history = [
        ..._history,
        ...read('history').where((id) => !_history.contains(id)),
      ].take(_historyLimit).toList();
      await _persist();
    } catch (error) {
      debugPrint('Library pull failed: $error');
    }
  }
}
