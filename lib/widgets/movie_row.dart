import 'package:flutter/material.dart';

import '../core/l10n/genres.dart';
import '../data/models/movie.dart';
import 'poster_card.dart';
import 'section_header.dart';
import 'shimmer.dart';

/// Horizontal carousel of posters with a section header.
class MovieRow extends StatelessWidget {
  const MovieRow({
    super.key,
    required this.title,
    required this.movies,
    this.onSeeAll,
    this.cardWidth = 132,
    this.loading = false,
    this.emptyLabel,
  });

  final String title;
  final List<Movie> movies;
  final VoidCallback? onSeeAll;
  final double cardWidth;
  final bool loading;
  final String? emptyLabel;

  @override
  Widget build(BuildContext context) {
    if (!loading && movies.isEmpty && emptyLabel == null) {
      return const SizedBox.shrink();
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(title: title, onSeeAll: onSeeAll),
        SizedBox(
          height: cardWidth * 1.5 + 70,
          child: loading
              ? _skeleton()
              : movies.isEmpty
              ? Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Text(
                    emptyLabel!,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                )
              : ListView.separated(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  itemCount: movies.length,
                  clipBehavior: Clip.none,
                  separatorBuilder: (_, __) => const SizedBox(width: 14),
                  itemBuilder: (context, index) =>
                      PosterCard(movie: movies[index], width: cardWidth),
                ),
        ),
      ],
    );
  }

  Widget _skeleton() {
    return ListView.separated(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 20),
      itemCount: 4,
      separatorBuilder: (_, __) => const SizedBox(width: 14),
      itemBuilder: (_, __) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SkeletonBox(width: cardWidth, height: cardWidth * 1.5),
          const SizedBox(height: 10),
          SkeletonBox(width: cardWidth * 0.8, height: 12, radius: 6),
          const SizedBox(height: 6),
          SkeletonBox(width: cardWidth * 0.5, height: 10, radius: 6),
        ],
      ),
    );
  }
}

/// Poster grid used by browse, search and profile.
class MovieGrid extends StatelessWidget {
  const MovieGrid({
    super.key,
    required this.movies,
    this.padding = const EdgeInsets.fromLTRB(20, 4, 20, 24),
    this.spacing = 14,
    this.childAspectRatio = 0.46,
  });

  final List<Movie> movies;
  final EdgeInsets padding;
  final double spacing;
  final double childAspectRatio;

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      padding: padding,
      physics: const AlwaysScrollableScrollPhysics(
        parent: BouncingScrollPhysics(),
      ),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        crossAxisSpacing: spacing,
        mainAxisSpacing: spacing + 4,
        childAspectRatio: childAspectRatio,
      ),
      itemCount: movies.length,
      itemBuilder: (context, index) =>
          PosterCard(movie: movies[index], width: double.infinity),
    );
  }
}

/// Label for a genre id, used by cards and filters.
String genreName(int id, bool isArabic) => genreLabel(id, isArabic);
