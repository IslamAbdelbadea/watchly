import 'package:flutter/material.dart';

import '../../core/di.dart';
import '../../core/l10n/app_strings.dart';
import '../../core/utils/api_error.dart';
import '../../data/models/movie.dart';
import '../../data/movie_repository.dart';
import '../../widgets/gradient_background.dart';
import '../../widgets/movie_row.dart';
import '../../widgets/state_views.dart';

/// Grid of films for a fixed list such as "Top rated".
class MovieListScreen extends StatefulWidget {
  const MovieListScreen({
    super.key,
    required this.title,
    required this.loader,
    this.repository,
  });

  final String title;
  final Future<List<Movie>> Function(MovieRepository repository) loader;
  final MovieRepository? repository;

  @override
  State<MovieListScreen> createState() => _MovieListScreenState();
}

class _MovieListScreenState extends State<MovieListScreen> {
  List<Movie>? _movies;
  String? _errorKey;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _movies = null;
      _errorKey = null;
    });
    try {
      final movies = await widget.loader(widget.repository ?? appRepository);
      if (mounted) setState(() => _movies = movies);
    } catch (error) {
      if (mounted) setState(() => _errorKey = apiErrorKey(error));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(title: Text(widget.title)),
      body: GradientBackground(
        glow: false,
        child: SafeArea(
          top: false,
          child: Builder(
            builder: (context) {
              if (_errorKey != null) {
                return ErrorView(
                  message: context.t(_errorKey!),
                  onRetry: _load,
                );
              }
              final movies = _movies;
              if (movies == null) {
                return const Center(child: CircularProgressIndicator());
              }
              if (movies.isEmpty) {
                return EmptyState(
                  icon: Icons.movie_filter_outlined,
                  title: context.t('no_results'),
                );
              }
              return MovieGrid(movies: movies);
            },
          ),
        ),
      ),
    );
  }
}
