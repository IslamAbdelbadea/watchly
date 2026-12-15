import 'package:flutter/material.dart';

import '../core/config/app_config.dart';
import '../core/l10n/app_strings.dart';
import '../core/l10n/genres.dart';
import '../core/navigation.dart';
import '../core/theme/app_colors.dart';
import '../core/utils/formatters.dart';
import '../data/models/movie.dart';
import 'app_image.dart';
import 'press_scale.dart';

/// Poster tile used by grids, rows and search results.
class PosterCard extends StatelessWidget {
  const PosterCard({
    super.key,
    required this.movie,
    this.width = 132,
    this.showMeta = true,
    this.onTap,
    this.heroPrefix = 'poster',
  });

  final Movie movie;
  final double width;
  final bool showMeta;
  final VoidCallback? onTap;
  final String heroPrefix;

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;
    final text = Theme.of(context).textTheme;

    final poster = AspectRatio(
      aspectRatio: 2 / 3,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(18),
        child: Stack(
          fit: StackFit.expand,
          children: [
            Hero(
              tag: '$heroPrefix-${movie.id}',
              child: AppImage(
                url: AppConfig.posterUrl(movie.posterPath),
                fallbackIcon: Icons.movie_outlined,
              ),
            ),
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0x00000000), Color(0x66050A15)],
                  stops: [0.55, 1],
                ),
              ),
            ),
            if (movie.voteAverage > 0)
              Positioned(
                top: 8,
                left: 8,
                child: RatingChip(value: movie.voteAverage),
              ),
          ],
        ),
      ),
    );

    return PressScale(
      onTap: onTap ?? () => openMovie(context, movie),
      child: SizedBox(
        width: width,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            poster,
            if (showMeta) ...[
              const SizedBox(height: 10),
              SizedBox(
                height: 36,
                child: Text(
                  movie.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: text.titleSmall?.copyWith(height: 1.2, fontSize: 13),
                ),
              ),
              const SizedBox(height: 2),
              SizedBox(
                height: 16,
                child: Text(
                  [
                    if (movie.year > 0) '${movie.year}',
                    if (movie.genreIds.isNotEmpty)
                      genreLabel(movie.genreIds.first, strings.isArabic),
                  ].join(' · '),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: text.bodySmall?.copyWith(fontSize: 11.5),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Small dark pill with a gold star, readable on any poster.
class RatingChip extends StatelessWidget {
  const RatingChip({super.key, required this.value, this.compact = false});

  final double value;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 6 : 8,
        vertical: compact ? 3 : 4,
      ),
      decoration: BoxDecoration(
        color: const Color(0xCC050A15),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0x33FFFFFF)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.star_rounded, size: 13, color: AppColors.gold),
          const SizedBox(width: 3),
          Text(
            Fmt.rating(value),
            style: const TextStyle(
              color: Colors.white,
              fontSize: 11.5,
              fontWeight: FontWeight.w700,
              fontFamily: 'Manrope',
            ),
          ),
        ],
      ),
    );
  }
}

/// Wide list tile: poster on the left, details on the right.
class MovieListTile extends StatelessWidget {
  const MovieListTile({
    super.key,
    required this.movie,
    this.trailing,
    this.onTap,
  });

  final Movie movie;
  final Widget? trailing;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final strings = context.strings;
    return PressScale(
      onTap: onTap ?? () => openMovie(context, movie),
      scale: 0.98,
      child: Row(
        children: [
          SizedBox(
            width: 74,
            child: AspectRatio(
              aspectRatio: 2 / 3,
              child: AppImage(
                url: AppConfig.posterUrl(movie.posterPath),
                radius: 14,
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  movie.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: text.titleSmall,
                ),
                const SizedBox(height: 4),
                Text(
                  [
                    if (movie.year > 0) '${movie.year}',
                    if (movie.voteAverage > 0) Fmt.rating(movie.voteAverage),
                    if (movie.genreIds.isNotEmpty)
                      genreLabel(movie.genreIds.first, strings.isArabic),
                  ].join(' · '),
                  style: text.bodySmall,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          if (trailing != null) trailing!,
        ],
      ),
    );
  }
}
