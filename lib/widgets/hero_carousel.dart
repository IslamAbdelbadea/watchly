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

/// Large featured carousel with a parallax backdrop and animated page dots.
class HeroCarousel extends StatefulWidget {
  const HeroCarousel({super.key, required this.movies, this.height = 348});

  final List<Movie> movies;
  final double height;

  @override
  State<HeroCarousel> createState() => _HeroCarouselState();
}

class _HeroCarouselState extends State<HeroCarousel> {
  final PageController _controller = PageController(viewportFraction: 0.88);
  int _page = 0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.movies.isEmpty) return const SizedBox.shrink();
    final strings = context.strings;

    return SizedBox(
      height: widget.height,
      child: Stack(
        children: [
          PageView.builder(
            controller: _controller,
            padEnds: false,
            itemCount: widget.movies.length,
            onPageChanged: (index) => setState(() => _page = index),
            itemBuilder: (context, index) {
              final movie = widget.movies[index];
              return AnimatedBuilder(
                animation: _controller,
                builder: (context, child) {
                  var delta = 0.0;
                  if (_controller.position.haveDimensions) {
                    delta = (_controller.page ?? 0) - index;
                  } else {
                    delta = (_page - index).toDouble();
                  }
                  final scale = (1 - (delta.abs() * 0.06)).clamp(0.9, 1.0);
                  return Transform.scale(
                    scale: scale,
                    child: Transform.translate(
                      offset: Offset(delta * 14, 0),
                      child: child,
                    ),
                  );
                },
                child: _HeroCard(movie: movie),
              );
            },
          ),
          Positioned(
            bottom: 10,
            left: 0,
            right: 0,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(widget.movies.length.clamp(0, 6), (
                index,
              ) {
                final active = index == _page;
                return AnimatedContainer(
                  duration: const Duration(milliseconds: 240),
                  margin: const EdgeInsets.symmetric(horizontal: 3),
                  width: active ? 20 : 6,
                  height: 6,
                  decoration: BoxDecoration(
                    color: active
                        ? AppColors.sky
                        : (strings.isArabic ? Colors.white24 : Colors.white24),
                    borderRadius: BorderRadius.circular(3),
                  ),
                );
              }),
            ),
          ),
        ],
      ),
    );
  }
}

class _HeroCard extends StatelessWidget {
  const _HeroCard({required this.movie});

  final Movie movie;

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;
    final text = Theme.of(context).textTheme;

    return Padding(
      padding: const EdgeInsets.only(right: 14, bottom: 26),
      child: PressScale(
        scale: 0.98,
        onTap: () => openMovie(context, movie),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(26),
          child: Stack(
            fit: StackFit.expand,
            children: [
              Hero(
                tag: 'backdrop-${movie.id}',
                child: AppImage(url: AppConfig.backdropUrl(movie.backdropPath)),
              ),
              const DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Color(0x00050A15),
                      Color(0x99050A15),
                      Color(0xFF050A15),
                    ],
                    stops: [0.0, 0.55, 1.0],
                  ),
                ),
              ),
              Positioned(
                left: 18,
                right: 18,
                bottom: 18,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.sky.withValues(alpha: 0.18),
                        borderRadius: BorderRadius.circular(9),
                        border: Border.all(
                          color: AppColors.sky.withValues(alpha: 0.45),
                        ),
                      ),
                      child: Text(
                        strings.t('trending'),
                        style: const TextStyle(
                          color: AppColors.skySoft,
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.3,
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      movie.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: text.headlineMedium?.copyWith(
                        color: Colors.white,
                        fontSize: 24,
                      ),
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
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                              fontSize: 13,
                            ),
                          ),
                          const SizedBox(width: 10),
                        ],
                        if (movie.year > 0)
                          Text(
                            '${movie.year}',
                            style: const TextStyle(
                              color: Colors.white70,
                              fontSize: 13,
                            ),
                          ),
                        if (movie.genreIds.isNotEmpty) ...[
                          const SizedBox(width: 10),
                          Flexible(
                            child: Text(
                              genreLabel(
                                movie.genreIds.first,
                                strings.isArabic,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: Colors.white70,
                                fontSize: 13,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Expanded(
                          child: PressScale(
                            onTap: () => openMovie(context, movie),
                            child: Container(
                              height: 44,
                              decoration: BoxDecoration(
                                gradient: AppColors.brandGradient,
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  const Icon(
                                    Icons.play_arrow_rounded,
                                    size: 22,
                                    color: AppColors.ink,
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    strings.t('details'),
                                    style: const TextStyle(
                                      color: AppColors.ink,
                                      fontWeight: FontWeight.w800,
                                      fontSize: 14,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        _HeroIconButton(
                          icon: Icons.add_rounded,
                          onTap: () => openMovie(context, movie),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HeroIconButton extends StatelessWidget {
  const _HeroIconButton({required this.icon, this.onTap});

  final IconData icon;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return PressScale(
      onTap: onTap,
      child: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: Colors.white24),
        ),
        child: Icon(icon, color: Colors.white, size: 22),
      ),
    );
  }
}
