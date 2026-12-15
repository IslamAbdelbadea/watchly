import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/config/app_config.dart';
import '../../core/di.dart';
import '../../core/l10n/app_strings.dart';
import '../../core/l10n/genres.dart';
import '../../core/navigation.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/api_error.dart';
import '../../core/utils/formatters.dart';
import '../../data/library_service.dart';
import '../../data/models/movie.dart';
import '../../data/models/movie_details.dart';
import '../../data/movie_repository.dart';
import '../../widgets/app_image.dart';
import '../../widgets/movie_row.dart';
import '../../widgets/press_scale.dart';
import '../../widgets/shimmer.dart';

class MovieDetailsScreen extends StatefulWidget {
  const MovieDetailsScreen({super.key, required this.movie, this.repository});

  final Movie movie;
  final MovieRepository? repository;

  @override
  State<MovieDetailsScreen> createState() => _MovieDetailsScreenState();
}

class _MovieDetailsScreenState extends State<MovieDetailsScreen> {
  MovieDetails? _details;
  String? _errorKey;
  bool _overviewExpanded = false;

  @override
  void initState() {
    super.initState();
    LibraryService.instance.recordView(widget.movie);
    _load();
  }

  Future<void> _load() async {
    setState(() => _errorKey = null);
    try {
      final details = await (widget.repository ?? appRepository).details(
        widget.movie.id,
      );
      if (mounted) setState(() => _details = details);
    } catch (error) {
      if (mounted) setState(() => _errorKey = apiErrorKey(error));
    }
  }

  Movie get _movie => _details?.movie ?? widget.movie;

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;
    final movie = _movie;
    final details = _details;

    return Scaffold(
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          SliverAppBar(
            pinned: true,
            expandedHeight: 330,
            backgroundColor: Theme.of(context).scaffoldBackgroundColor,
            leading: Padding(
              padding: const EdgeInsets.all(8),
              child: PressScale(
                onTap: () => Navigator.of(context).maybePop(),
                child: Container(
                  decoration: BoxDecoration(
                    color: const Color(0x99050A15),
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white24),
                  ),
                  child: const Icon(
                    Icons.arrow_back_rounded,
                    color: Colors.white,
                    size: 20,
                  ),
                ),
              ),
            ),
            flexibleSpace: FlexibleSpaceBar(
              collapseMode: CollapseMode.parallax,
              background: Stack(
                fit: StackFit.expand,
                children: [
                  Hero(
                    tag: 'backdrop-${movie.id}',
                    child: AppImage(
                      url: AppConfig.backdropUrl(movie.backdropPath),
                    ),
                  ),
                  const DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Color(0x33050A15),
                          Color(0x00050A15),
                          Color(0xFF050A15),
                        ],
                        stops: [0, 0.4, 1],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Transform.translate(
                    offset: const Offset(0, -34),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        SizedBox(
                          width: 104,
                          child: AspectRatio(
                            aspectRatio: 2 / 3,
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(16),
                              child: Hero(
                                tag: 'poster-${movie.id}',
                                child: AppImage(
                                  url: AppConfig.posterUrl(movie.posterPath),
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.only(bottom: 6),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  movie.title,
                                  style: Theme.of(context)
                                      .textTheme
                                      .headlineSmall
                                      ?.copyWith(fontSize: 22, height: 1.2),
                                ),
                                const SizedBox(height: 8),
                                Row(
                                  children: [
                                    if (movie.voteAverage > 0) ...[
                                      const Icon(
                                        Icons.star_rounded,
                                        size: 16,
                                        color: AppColors.gold,
                                      ),
                                      const SizedBox(width: 4),
                                      Text(
                                        Fmt.rating(movie.voteAverage),
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w700,
                                          fontSize: 13,
                                        ),
                                      ),
                                      if (movie.voteCount > 0) ...[
                                        const SizedBox(width: 6),
                                        Text(
                                          '(${Fmt.compactNumber(movie.voteCount)})',
                                          style: Theme.of(
                                            context,
                                          ).textTheme.bodySmall,
                                        ),
                                      ],
                                      const SizedBox(width: 10),
                                    ],
                                    if (movie.year > 0)
                                      Text(
                                        '${movie.year}',
                                        style: Theme.of(
                                          context,
                                        ).textTheme.bodySmall,
                                      ),
                                    if (details?.runtime != null &&
                                        details!.runtime! > 0) ...[
                                      const SizedBox(width: 8),
                                      Text(
                                        Fmt.runtime(
                                          details.runtime,
                                          strings.isArabic,
                                        ),
                                        style: Theme.of(
                                          context,
                                        ).textTheme.bodySmall,
                                      ),
                                    ],
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Transform.translate(
                    offset: const Offset(0, -14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _ActionRow(movie: movie, trailer: details?.trailer),
                        const SizedBox(height: 20),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            for (final id in movie.genreIds)
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 7,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.sky.withValues(alpha: 0.10),
                                  borderRadius: BorderRadius.circular(10),
                                  border: Border.all(
                                    color: AppColors.sky.withValues(
                                      alpha: 0.25,
                                    ),
                                  ),
                                ),
                                child: Text(
                                  genreLabel(id, strings.isArabic),
                                  style: const TextStyle(
                                    color: AppColors.skySoft,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                          ],
                        ),
                        if (_errorKey != null) ...[
                          const SizedBox(height: 16),
                          Text(
                            strings.t(_errorKey!),
                            style: const TextStyle(
                              color: AppColors.danger,
                              fontSize: 13,
                            ),
                          ),
                        ],
                        if (movie.overview.trim().isNotEmpty) ...[
                          const SizedBox(height: 24),
                          Text(
                            strings.t('overview'),
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          const SizedBox(height: 8),
                          AnimatedSize(
                            duration: const Duration(milliseconds: 220),
                            alignment: Alignment.topCenter,
                            child: Text(
                              movie.overview,
                              maxLines: _overviewExpanded ? null : 4,
                              overflow: _overviewExpanded
                                  ? TextOverflow.visible
                                  : TextOverflow.ellipsis,
                              style: Theme.of(context).textTheme.bodyMedium
                                  ?.copyWith(
                                    color: AppColors.textLow,
                                    height: 1.6,
                                  ),
                            ),
                          ),
                          if (movie.overview.length > 180)
                            Padding(
                              padding: const EdgeInsets.only(top: 6),
                              child: GestureDetector(
                                onTap: () => setState(
                                  () => _overviewExpanded = !_overviewExpanded,
                                ),
                                child: Text(
                                  strings.t(
                                    _overviewExpanded
                                        ? 'read_less'
                                        : 'read_more',
                                  ),
                                  style: const TextStyle(
                                    color: AppColors.sky,
                                    fontWeight: FontWeight.w700,
                                    fontSize: 13,
                                  ),
                                ),
                              ),
                            ),
                        ],
                        if (details == null && _errorKey == null) ...[
                          const SizedBox(height: 26),
                          const SkeletonBox(height: 14, radius: 7),
                          const SizedBox(height: 10),
                          const SkeletonBox(height: 14, radius: 7),
                          const SizedBox(height: 26),
                          const SkeletonBox(height: 92, radius: 18),
                        ],
                        if (details != null) ...[
                          if (details.providers.isEmpty)
                            _EmptyProviders()
                          else
                            _WatchProvidersBlock(providers: details.providers),
                          if (details.cast.isNotEmpty) ...[
                            const SizedBox(height: 26),
                            Text(
                              strings.t('cast'),
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                            const SizedBox(height: 12),
                            SizedBox(
                              height: 132,
                              child: ListView.separated(
                                scrollDirection: Axis.horizontal,
                                itemCount: details.cast.length,
                                separatorBuilder: (_, __) =>
                                    const SizedBox(width: 12),
                                itemBuilder: (context, index) =>
                                    _CastCard(member: details.cast[index]),
                              ),
                            ),
                          ],
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (details != null)
            SliverToBoxAdapter(
              child: Builder(
                builder: (context) {
                  final more =
                      <Movie>[...details.recommendations, ...details.similar]
                          .where((m) => m.id != movie.id)
                          .fold<List<Movie>>([], (acc, m) {
                            if (acc.any((seen) => seen.id == m.id)) return acc;
                            acc.add(m);
                            return acc;
                          });
                  if (more.isEmpty) return const SizedBox(height: 120);
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 110),
                    child: MovieRow(
                      title: strings.t('more_like_this'),
                      movies: more,
                    ),
                  );
                },
              ),
            )
          else
            const SliverToBoxAdapter(child: SizedBox(height: 120)),
        ],
      ),
    );
  }
}

class _ActionRow extends StatelessWidget {
  const _ActionRow({required this.movie, required this.trailer});

  final Movie movie;
  final Video? trailer;

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;
    return AnimatedBuilder(
      animation: LibraryService.instance,
      builder: (context, _) {
        final library = LibraryService.instance;
        final inWatchlist = library.inWatchlist(movie.id);
        final inFavourites = library.inFavourites(movie.id);

        return Row(
          children: [
            Expanded(
              child: PressScale(
                onTap: trailer == null
                    ? null
                    : () => openTrailer(context, trailer!.key, movie.title),
                child: Container(
                  height: 50,
                  decoration: BoxDecoration(
                    gradient: trailer == null ? null : AppColors.brandGradient,
                    color: trailer == null ? AppColors.navyHigh : null,
                    borderRadius: BorderRadius.circular(15),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.play_arrow_rounded,
                        size: 24,
                        color: trailer == null
                            ? AppColors.textLow
                            : AppColors.ink,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        trailer == null
                            ? strings.t('no_trailer')
                            : strings.t('watch_trailer'),
                        style: TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 14,
                          color: trailer == null
                              ? AppColors.textLow
                              : AppColors.ink,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(width: 10),
            _SquareAction(
              icon: inWatchlist
                  ? Icons.bookmark_rounded
                  : Icons.bookmark_border_rounded,
              active: inWatchlist,
              onTap: () async {
                final added = await library.toggleWatchlist(movie);
                if (!context.mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      strings.t(
                        added ? 'added_to_watchlist' : 'removed_from_watchlist',
                      ),
                    ),
                    duration: const Duration(seconds: 2),
                  ),
                );
              },
            ),
            const SizedBox(width: 10),
            _SquareAction(
              icon: inFavourites
                  ? Icons.favorite_rounded
                  : Icons.favorite_border_rounded,
              active: inFavourites,
              onTap: () async {
                final added = await library.toggleFavourite(movie);
                if (!context.mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      strings.t(
                        added
                            ? 'added_to_favourites'
                            : 'removed_from_favourites',
                      ),
                    ),
                    duration: const Duration(seconds: 2),
                  ),
                );
              },
            ),
          ],
        );
      },
    );
  }
}

class _SquareAction extends StatelessWidget {
  const _SquareAction({
    required this.icon,
    required this.onTap,
    this.active = false,
  });

  final IconData icon;
  final VoidCallback onTap;
  final bool active;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return PressScale(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: 50,
        height: 50,
        decoration: BoxDecoration(
          color: active
              ? AppColors.sky.withValues(alpha: 0.18)
              : (dark ? AppColors.navyElevated : AppColors.lightSurface),
          borderRadius: BorderRadius.circular(15),
          border: Border.all(
            color: active
                ? AppColors.sky.withValues(alpha: 0.6)
                : (dark ? AppColors.stroke : AppColors.lightStroke),
          ),
        ),
        child: Icon(icon, size: 21, color: active ? AppColors.sky : null),
      ),
    );
  }
}

class _WatchProvidersBlock extends StatelessWidget {
  const _WatchProvidersBlock({required this.providers});

  final WatchProviders providers;

  Future<void> _open() async {
    if (providers.link.isEmpty) return;
    await launchUrl(
      Uri.parse(providers.link),
      mode: LaunchMode.externalApplication,
    );
  }

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 26),
        Row(
          children: [
            Text(
              strings.t('where_to_watch'),
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const Spacer(),
            Text(
              strings.t('watch_providers_hint'),
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
        const SizedBox(height: 12),
        if (providers.stream.isNotEmpty) ...[
          _providerLine(context, strings.t('stream'), providers.stream),
          const SizedBox(height: 12),
        ],
        if (providers.rent.isNotEmpty) ...[
          _providerLine(context, strings.t('rent'), providers.rent),
          const SizedBox(height: 12),
        ],
        if (providers.buy.isNotEmpty)
          _providerLine(context, strings.t('buy'), providers.buy),
      ],
    );
  }

  Widget _providerLine(
    BuildContext context,
    String label,
    List<Provider> list,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: Theme.of(context).textTheme.bodySmall),
        const SizedBox(height: 8),
        SizedBox(
          height: 58,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: list.length,
            separatorBuilder: (_, __) => const SizedBox(width: 10),
            itemBuilder: (context, index) {
              final provider = list[index];
              return PressScale(
                onTap: _open,
                child: Container(
                  width: 58,
                  height: 58,
                  decoration: BoxDecoration(
                    color: AppColors.navyElevated,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.stroke),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: AppImage(
                    url: AppConfig.imageUrl(provider.logoPath, size: 'w92'),
                    fallbackIcon: Icons.live_tv_rounded,
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _EmptyProviders extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final strings = context.strings;
    return Padding(
      padding: const EdgeInsets.only(top: 26),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.sky.withValues(alpha: 0.06),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.sky.withValues(alpha: 0.18)),
        ),
        child: Row(
          children: [
            const Icon(Icons.live_tv_rounded, size: 18, color: AppColors.sky),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                strings.t('watch_providers_empty'),
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CastCard extends StatelessWidget {
  const _CastCard({required this.member});

  final CastMember member;

  @override
  Widget build(BuildContext context) {
    return PressScale(
      onTap: () => openPerson(context, member.id, member.name),
      child: SizedBox(
        width: 78,
        child: Column(
          children: [
            ClipOval(
              child: SizedBox(
                width: 68,
                height: 68,
                child: AppImage(
                  url: AppConfig.profileUrl(member.profilePath),
                  fallbackIcon: Icons.person_outline_rounded,
                ),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              member.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: Theme.of(
                context,
              ).textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w600),
            ),
            if (member.character.isNotEmpty)
              Text(
                member.character,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: Theme.of(
                  context,
                ).textTheme.bodySmall?.copyWith(fontSize: 10.5),
              ),
          ],
        ),
      ),
    );
  }
}
