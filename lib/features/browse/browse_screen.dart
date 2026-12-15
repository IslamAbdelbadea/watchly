import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/di.dart';
import '../../core/l10n/app_strings.dart';
import '../../core/l10n/genres.dart';
import '../../core/theme/app_colors.dart';
import '../../data/movie_repository.dart';
import '../../widgets/gradient_background.dart';
import '../../widgets/poster_card.dart';
import '../../widgets/press_scale.dart';
import '../../widgets/shimmer.dart';
import '../../widgets/state_views.dart';
import 'browse_cubit.dart';

class BrowseScreen extends StatelessWidget {
  const BrowseScreen({super.key, this.repository});

  final MovieRepository? repository;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => BrowseCubit(repository ?? appRepository)..load(),
      child: const _BrowseView(),
    );
  }
}

class _BrowseView extends StatelessWidget {
  const _BrowseView();

  static const _sorts = <String, String>{
    'popularity.desc': 'sort_popularity',
    'primary_release_date.desc': 'sort_newest',
    'vote_average.desc': 'sort_rating',
    'original_title.asc': 'sort_az',
  };

  static const _grid = SliverGridDelegateWithFixedCrossAxisCount(
    crossAxisCount: 3,
    crossAxisSpacing: 14,
    mainAxisSpacing: 18,
    childAspectRatio: 0.46,
  );

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: GradientBackground(
        glow: false,
        child: SafeArea(
          bottom: false,
          child: BlocBuilder<BrowseCubit, BrowseState>(
            builder: (context, state) {
              return CustomScrollView(
                physics: const BouncingScrollPhysics(),
                slivers: [
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 14, 20, 2),
                      child: Text(
                        strings.t('browse'),
                        style: Theme.of(context).textTheme.headlineMedium,
                      ),
                    ),
                  ),
                  SliverToBoxAdapter(child: _genreChips(context, state)),
                  SliverToBoxAdapter(child: _sortRow(context, state)),
                  if (state.loading)
                    SliverPadding(
                      padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                      sliver: SliverGrid(
                        gridDelegate: _grid,
                        delegate: SliverChildBuilderDelegate(
                          (_, __) => const SkeletonBox(height: 200),
                          childCount: 9,
                        ),
                      ),
                    )
                  else if (state.errorKey != null && state.movies.isEmpty)
                    SliverFillRemaining(
                      hasScrollBody: false,
                      child: ErrorView(
                        message: strings.t(state.errorKey!),
                        onRetry: () => context.read<BrowseCubit>().load(),
                      ),
                    )
                  else if (state.movies.isEmpty)
                    SliverFillRemaining(
                      hasScrollBody: false,
                      child: EmptyState(
                        icon: Icons.movie_outlined,
                        title: strings.t('no_results'),
                      ),
                    )
                  else ...[
                    SliverPadding(
                      padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
                      sliver: SliverGrid(
                        gridDelegate: _grid,
                        delegate: SliverChildBuilderDelegate(
                          (context, index) {
                            if (index >= state.movies.length) {
                              return const SkeletonBox(height: 200);
                            }
                            return PosterCard(
                              movie: state.movies[index],
                              width: double.infinity,
                            );
                          },
                          childCount:
                              state.movies.length + (state.loadingMore ? 3 : 0),
                        ),
                      ),
                    ),
                    SliverToBoxAdapter(
                      child: state.hasMore
                          ? Padding(
                              padding: const EdgeInsets.only(
                                top: 10,
                                bottom: 120,
                              ),
                              child: Center(
                                child: TextButton.icon(
                                  onPressed: () => context
                                      .read<BrowseCubit>()
                                      .load(more: true),
                                  icon: const Icon(
                                    Icons.expand_more_rounded,
                                    size: 18,
                                  ),
                                  label: Text(strings.t('see_more_films')),
                                ),
                              ),
                            )
                          : const SizedBox(height: 120),
                    ),
                  ],
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _genreChips(BuildContext context, BrowseState state) {
    final strings = context.strings;
    return SizedBox(
      height: 58,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
        itemCount: kMovieGenres.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final genre = kMovieGenres[index];
          final selected = state.genreId == genre.id;
          return PressScale(
            onTap: () => context.read<BrowseCubit>().selectGenre(genre.id),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 220),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
              decoration: BoxDecoration(
                gradient: selected ? AppColors.brandGradient : null,
                color: selected ? null : AppColors.sky.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: selected
                      ? Colors.transparent
                      : AppColors.sky.withValues(alpha: 0.25),
                ),
              ),
              child: Text(
                genre.label(strings.isArabic),
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: selected ? AppColors.ink : AppColors.skySoft,
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _sortRow(BuildContext context, BrowseState state) {
    final strings = context.strings;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 14, 12, 0),
      child: Row(
        children: [
          Text(
            strings.t('sort_by'),
            style: Theme.of(context).textTheme.bodySmall,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  for (final entry in _sorts.entries)
                    Padding(
                      padding: const EdgeInsetsDirectional.only(end: 6),
                      child: PressScale(
                        onTap: () =>
                            context.read<BrowseCubit>().setSort(entry.key),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 11,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(10),
                            color: state.sortBy == entry.key
                                ? AppColors.sky.withValues(alpha: 0.16)
                                : Colors.transparent,
                          ),
                          child: Text(
                            strings.t(entry.value),
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: state.sortBy == entry.key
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
          ),
        ],
      ),
    );
  }
}
