import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/di.dart';
import '../../core/l10n/app_strings.dart';
import '../../core/l10n/genres.dart';
import '../../core/theme/app_colors.dart';
import '../../data/models/movie.dart';
import '../../data/movie_repository.dart';
import '../../widgets/brand_mark.dart';
import '../../widgets/gradient_background.dart';
import '../../widgets/hero_carousel.dart';
import '../../widgets/movie_row.dart';
import '../../widgets/press_scale.dart';
import '../../widgets/shimmer.dart';
import '../../widgets/state_views.dart';
import '../browse/genre_screen.dart';
import '../browse/movie_list_screen.dart';
import '../chat/chat_screen.dart';
import 'home_cubit.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({
    super.key,
    required this.onOpenSearch,
    required this.onOpenProfile,
    this.repository,
  });

  final VoidCallback onOpenSearch;
  final VoidCallback onOpenProfile;
  final MovieRepository? repository;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => HomeCubit(repository ?? appRepository)..load(),
      child: _HomeView(
        onOpenSearch: onOpenSearch,
        onOpenProfile: onOpenProfile,
      ),
    );
  }
}

class _HomeView extends StatelessWidget {
  const _HomeView({required this.onOpenSearch, required this.onOpenProfile});

  final VoidCallback onOpenSearch;
  final VoidCallback onOpenProfile;

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;

    return Scaffold(
      backgroundColor: Colors.transparent,
      floatingActionButton: const Padding(
        padding: EdgeInsets.only(bottom: 96),
        child: _ChatButton(),
      ),
      body: GradientBackground(
        child: SafeArea(
          bottom: false,
          child: BlocBuilder<HomeCubit, HomeState>(
            builder: (context, state) {
              return RefreshIndicator(
                onRefresh: () => context.read<HomeCubit>().load(refresh: true),
                edgeOffset: 8,
                child: CustomScrollView(
                  physics: const AlwaysScrollableScrollPhysics(
                    parent: BouncingScrollPhysics(),
                  ),
                  slivers: [
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(20, 8, 12, 6),
                        child: Row(
                          children: [
                            const BrandMark(size: 34, radius: 11),
                            const SizedBox(width: 10),
                            Text(
                              strings.t('app_name'),
                              style: Theme.of(context).textTheme.headlineSmall
                                  ?.copyWith(
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: -0.6,
                                  ),
                            ),
                            const Spacer(),
                            _CircleIcon(
                              icon: Icons.search_rounded,
                              onTap: onOpenSearch,
                            ),
                            const SizedBox(width: 8),
                            _CircleIcon(
                              icon: Icons.person_outline_rounded,
                              onTap: onOpenProfile,
                            ),
                          ],
                        ),
                      ),
                    ),
                    if (state.loading && state.trending.isEmpty)
                      const SliverToBoxAdapter(child: _HomeSkeleton())
                    else if (state.errorKey != null && state.trending.isEmpty)
                      SliverFillRemaining(
                        hasScrollBody: false,
                        child: ErrorView(
                          message: strings.t(state.errorKey!),
                          onRetry: () => context.read<HomeCubit>().load(),
                        ),
                      )
                    else ...[
                      SliverToBoxAdapter(
                        child: HeroCarousel(
                          movies: state.trending.take(6).toList(),
                        ),
                      ),
                      SliverToBoxAdapter(child: _GenreStrip()),
                      SliverToBoxAdapter(
                        child: MovieRow(
                          title: strings.t('now_playing'),
                          movies: state.nowPlaying,
                          onSeeAll: () => _openList(
                            context,
                            strings.t('now_playing'),
                            (repo) => repo.nowPlaying(),
                          ),
                        ),
                      ),
                      SliverToBoxAdapter(
                        child: MovieRow(
                          title: strings.t('trending'),
                          movies: state.trending,
                          onSeeAll: () => _openList(
                            context,
                            strings.t('trending'),
                            (repo) => repo.trending(),
                          ),
                        ),
                      ),
                      SliverToBoxAdapter(
                        child: MovieRow(
                          title: strings.t('top_rated'),
                          movies: state.topRated,
                          onSeeAll: () => _openList(
                            context,
                            strings.t('top_rated'),
                            (repo) => repo.topRated(),
                          ),
                        ),
                      ),
                      SliverToBoxAdapter(
                        child: MovieRow(
                          title: strings.t('upcoming'),
                          movies: state.upcoming,
                          onSeeAll: () => _openList(
                            context,
                            strings.t('upcoming'),
                            (repo) => repo.upcoming(),
                          ),
                        ),
                      ),
                      SliverToBoxAdapter(
                        child: MovieRow(
                          title: strings.t('popular'),
                          movies: state.popular,
                          onSeeAll: () => _openList(
                            context,
                            strings.t('popular'),
                            (repo) => repo.popular(),
                          ),
                        ),
                      ),
                    ],
                    const SliverToBoxAdapter(child: SizedBox(height: 110)),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  void _openList(
    BuildContext context,
    String title,
    Future<List<Movie>> Function(MovieRepository) load,
  ) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => MovieListScreen(title: title, loader: load),
      ),
    );
  }
}

class _GenreStrip extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final strings = context.strings;
    return SizedBox(
      height: 64,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 0),
        itemCount: kMovieGenres.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final genre = kMovieGenres[index];
          return PressScale(
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => GenreScreen(genre: genre)),
            ),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
              decoration: BoxDecoration(
                color: AppColors.sky.withValues(alpha: 0.10),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: AppColors.sky.withValues(alpha: 0.28),
                ),
              ),
              child: Text(
                genre.label(strings.isArabic),
                style: const TextStyle(
                  color: AppColors.skySoft,
                  fontWeight: FontWeight.w600,
                  fontSize: 13,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _CircleIcon extends StatelessWidget {
  const _CircleIcon({required this.icon, required this.onTap});

  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return PressScale(
      onTap: onTap,
      child: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: dark ? AppColors.navyElevated : AppColors.lightSurface,
          shape: BoxShape.circle,
          border: Border.all(
            color: dark ? AppColors.stroke : AppColors.lightStroke,
          ),
        ),
        child: Icon(icon, size: 19),
      ),
    );
  }
}

class _ChatButton extends StatelessWidget {
  const _ChatButton();

  @override
  Widget build(BuildContext context) {
    return PressScale(
      onTap: () => Navigator.of(
        context,
      ).push(MaterialPageRoute(builder: (_) => const ChatScreen())),
      child: Container(
        width: 58,
        height: 58,
        decoration: BoxDecoration(
          gradient: AppColors.brandGradient,
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: AppColors.sky.withValues(alpha: 0.45),
              blurRadius: 22,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: const Icon(
          Icons.auto_awesome_rounded,
          color: AppColors.ink,
          size: 26,
        ),
      ),
    );
  }
}

class _HomeSkeleton extends StatelessWidget {
  const _HomeSkeleton();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.fromLTRB(20, 10, 20, 0),
          child: SkeletonBox(height: 320, radius: 26),
        ),
        const SizedBox(height: 26),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Row(
            children: const [SkeletonBox(width: 120, height: 18, radius: 8)],
          ),
        ),
        const SizedBox(height: 14),
        SizedBox(
          height: 240,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 20),
            itemCount: 3,
            separatorBuilder: (_, __) => const SizedBox(width: 14),
            itemBuilder: (_, __) => const SkeletonBox(width: 132, height: 198),
          ),
        ),
      ],
    );
  }
}
