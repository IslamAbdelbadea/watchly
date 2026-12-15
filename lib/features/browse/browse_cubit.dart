import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/utils/api_error.dart';
import '../../data/models/movie.dart';
import '../../data/movie_repository.dart';

class BrowseState {
  const BrowseState({
    this.genreId = 28,
    this.sortBy = 'popularity.desc',
    this.movies = const [],
    this.loading = true,
    this.loadingMore = false,
    this.page = 1,
    this.hasMore = true,
    this.errorKey,
  });

  final int genreId;
  final String sortBy;
  final List<Movie> movies;
  final bool loading;
  final bool loadingMore;
  final int page;
  final bool hasMore;
  final String? errorKey;

  BrowseState copyWith({
    int? genreId,
    String? sortBy,
    List<Movie>? movies,
    bool? loading,
    bool? loadingMore,
    int? page,
    bool? hasMore,
    String? errorKey,
    bool clearError = false,
  }) {
    return BrowseState(
      genreId: genreId ?? this.genreId,
      sortBy: sortBy ?? this.sortBy,
      movies: movies ?? this.movies,
      loading: loading ?? this.loading,
      loadingMore: loadingMore ?? this.loadingMore,
      page: page ?? this.page,
      hasMore: hasMore ?? this.hasMore,
      errorKey: clearError ? null : (errorKey ?? this.errorKey),
    );
  }
}

class BrowseCubit extends Cubit<BrowseState> {
  BrowseCubit(this._repository) : super(const BrowseState());

  final MovieRepository _repository;

  Future<void> load({bool more = false}) async {
    if (state.loadingMore) return;
    final nextPage = more ? state.page + 1 : 1;
    emit(
      state.copyWith(
        loading: !more,
        loadingMore: more,
        clearError: true,
        page: nextPage,
        movies: more ? state.movies : const [],
      ),
    );
    try {
      final movies = await _repository.discover(
        genreId: state.genreId,
        sortBy: state.sortBy,
        page: nextPage,
      );
      final merged = more
          ? [
              ...state.movies,
              ...movies.where(
                (movie) => !state.movies.any((seen) => seen.id == movie.id),
              ),
            ]
          : movies;
      emit(
        state.copyWith(
          loading: false,
          loadingMore: false,
          movies: merged,
          hasMore: movies.isNotEmpty,
        ),
      );
    } catch (error) {
      emit(
        state.copyWith(
          loading: false,
          loadingMore: false,
          errorKey: apiErrorKey(error),
        ),
      );
    }
  }

  void selectGenre(int genreId) {
    if (state.genreId == genreId) return;
    emit(state.copyWith(genreId: genreId, movies: const [], hasMore: true));
    load();
  }

  void setSort(String sortBy) {
    if (state.sortBy == sortBy) return;
    emit(state.copyWith(sortBy: sortBy, movies: const [], hasMore: true));
    load();
  }
}
