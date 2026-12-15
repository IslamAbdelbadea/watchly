import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/utils/api_error.dart';
import '../../data/models/movie.dart';
import '../../data/movie_repository.dart';

class HomeState {
  const HomeState({
    this.loading = true,
    this.trending = const [],
    this.nowPlaying = const [],
    this.topRated = const [],
    this.upcoming = const [],
    this.popular = const [],
    this.errorKey,
  });

  final bool loading;
  final List<Movie> trending;
  final List<Movie> nowPlaying;
  final List<Movie> topRated;
  final List<Movie> upcoming;
  final List<Movie> popular;
  final String? errorKey;

  HomeState copyWith({
    bool? loading,
    List<Movie>? trending,
    List<Movie>? nowPlaying,
    List<Movie>? topRated,
    List<Movie>? upcoming,
    List<Movie>? popular,
    String? errorKey,
    bool clearError = false,
  }) {
    return HomeState(
      loading: loading ?? this.loading,
      trending: trending ?? this.trending,
      nowPlaying: nowPlaying ?? this.nowPlaying,
      topRated: topRated ?? this.topRated,
      upcoming: upcoming ?? this.upcoming,
      popular: popular ?? this.popular,
      errorKey: clearError ? null : (errorKey ?? this.errorKey),
    );
  }
}

class HomeCubit extends Cubit<HomeState> {
  HomeCubit(this._repository) : super(const HomeState());

  final MovieRepository _repository;

  Future<void> load({bool refresh = false}) async {
    if (refresh) _repository.invalidate();
    emit(state.copyWith(loading: state.trending.isEmpty, clearError: true));
    try {
      final results = await Future.wait<List<Movie>>([
        _repository.trending(),
        _repository.nowPlaying(),
        _repository.topRated(),
        _repository.upcoming(),
        _repository.popular(),
      ]);
      emit(
        HomeState(
          loading: false,
          trending: results[0],
          nowPlaying: results[1],
          topRated: results[2],
          upcoming: results[3],
          popular: results[4],
        ),
      );
    } catch (error) {
      emit(state.copyWith(loading: false, errorKey: apiErrorKey(error)));
    }
  }
}
