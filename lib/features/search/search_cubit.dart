import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/utils/api_error.dart';
import '../../data/tmdb_api.dart';
import '../../data/movie_repository.dart';

enum SearchFilter { all, movies, people }

class SearchState {
  const SearchState({
    this.query = '',
    this.results = SearchResults.empty,
    this.loading = false,
    this.filter = SearchFilter.all,
    this.errorKey,
  });

  final String query;
  final SearchResults results;
  final bool loading;
  final SearchFilter filter;
  final String? errorKey;

  bool get hasQuery => query.trim().isNotEmpty;

  SearchState copyWith({
    String? query,
    SearchResults? results,
    bool? loading,
    SearchFilter? filter,
    String? errorKey,
    bool clearError = false,
  }) {
    return SearchState(
      query: query ?? this.query,
      results: results ?? this.results,
      loading: loading ?? this.loading,
      filter: filter ?? this.filter,
      errorKey: clearError ? null : (errorKey ?? this.errorKey),
    );
  }
}

class SearchCubit extends Cubit<SearchState> {
  SearchCubit(this._repository) : super(const SearchState());

  final MovieRepository _repository;
  int _requestId = 0;

  Future<void> search(String query) async {
    final trimmed = query.trim();
    if (trimmed.isEmpty) {
      _requestId++;
      emit(const SearchState());
      return;
    }
    final requestId = ++_requestId;
    emit(state.copyWith(query: trimmed, loading: true, clearError: true));
    try {
      final results = await _repository.search(trimmed);
      if (requestId != _requestId) return;
      emit(state.copyWith(results: results, loading: false));
    } catch (error) {
      if (requestId != _requestId) return;
      emit(state.copyWith(loading: false, errorKey: apiErrorKey(error)));
    }
  }

  void setFilter(SearchFilter filter) => emit(state.copyWith(filter: filter));

  void clear() {
    _requestId++;
    emit(const SearchState());
  }
}
