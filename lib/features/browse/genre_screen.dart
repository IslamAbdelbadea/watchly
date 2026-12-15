import 'package:flutter/material.dart';

import '../../core/di.dart';
import '../../core/l10n/app_strings.dart';
import '../../core/l10n/genres.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/api_error.dart';
import '../../data/models/movie.dart';
import '../../data/movie_repository.dart';
import '../../widgets/gradient_background.dart';
import '../../widgets/movie_row.dart';
import '../../widgets/press_scale.dart';
import '../../widgets/state_views.dart';

/// All films of one genre with a sort switch.
class GenreScreen extends StatefulWidget {
  const GenreScreen({super.key, required this.genre, this.repository});

  final GenreInfo genre;
  final MovieRepository? repository;

  @override
  State<GenreScreen> createState() => _GenreScreenState();
}

class _GenreScreenState extends State<GenreScreen> {
  static const _sorts = <String, String>{
    'popularity.desc': 'sort_popularity',
    'primary_release_date.desc': 'sort_newest',
    'vote_average.desc': 'sort_rating',
  };

  String _sort = 'popularity.desc';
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
      final movies = await (widget.repository ?? appRepository).discover(
        genreId: widget.genre.id,
        sortBy: _sort,
      );
      if (mounted) setState(() => _movies = movies);
    } catch (error) {
      if (mounted) setState(() => _errorKey = apiErrorKey(error));
    }
  }

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;
    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(title: Text(widget.genre.label(strings.isArabic))),
      body: GradientBackground(
        glow: false,
        child: SafeArea(
          top: false,
          child: Column(
            children: [
              SizedBox(
                height: 46,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  children: [
                    for (final entry in _sorts.entries)
                      Padding(
                        padding: const EdgeInsetsDirectional.only(end: 8),
                        child: PressScale(
                          onTap: () {
                            if (_sort == entry.key) return;
                            setState(() => _sort = entry.key);
                            _load();
                          },
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 9,
                            ),
                            decoration: BoxDecoration(
                              color: _sort == entry.key
                                  ? AppColors.sky.withValues(alpha: 0.18)
                                  : Colors.transparent,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: _sort == entry.key
                                    ? AppColors.sky.withValues(alpha: 0.6)
                                    : AppColors.stroke,
                              ),
                            ),
                            child: Text(
                              strings.t(entry.value),
                              style: TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w600,
                                color: _sort == entry.key
                                    ? AppColors.sky
                                    : null,
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              Expanded(
                child: Builder(
                  builder: (context) {
                    if (_errorKey != null) {
                      return ErrorView(
                        message: strings.t(_errorKey!),
                        onRetry: _load,
                      );
                    }
                    final movies = _movies;
                    if (movies == null) {
                      return const Center(child: CircularProgressIndicator());
                    }
                    if (movies.isEmpty) {
                      return EmptyState(
                        icon: Icons.movie_outlined,
                        title: strings.t('no_results'),
                      );
                    }
                    return MovieGrid(movies: movies);
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
