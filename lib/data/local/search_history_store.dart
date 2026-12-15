import 'package:flutter/foundation.dart';

import 'app_prefs.dart';

/// Recently searched phrases, newest first, with per-item delete.
class SearchHistoryStore extends ChangeNotifier {
  SearchHistoryStore._();

  static final SearchHistoryStore instance = SearchHistoryStore._();

  static const int _limit = 12;

  List<String> _items = const [];

  List<String> get items => _items;

  void load() {
    _items =
        AppPrefs.instance.getStringList(AppPrefs.searchHistoryKey) ?? const [];
  }

  Future<void> add(String query) async {
    final value = query.trim();
    if (value.isEmpty) return;
    final next = [
      value,
      ..._items.where((item) => item.toLowerCase() != value.toLowerCase()),
    ];
    await _save(next.take(_limit).toList());
  }

  Future<void> remove(String query) async {
    await _save(_items.where((item) => item != query).toList());
  }

  Future<void> clear() async => _save(const []);

  Future<void> _save(List<String> next) async {
    _items = next;
    notifyListeners();
    await AppPrefs.instance.setStringList(AppPrefs.searchHistoryKey, next);
  }
}
