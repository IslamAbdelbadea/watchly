import 'package:flutter/material.dart';

import '../../core/config/app_config.dart';
import '../../core/di.dart';
import '../../core/l10n/app_strings.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/api_error.dart';
import '../../data/models/person.dart';
import '../../data/movie_repository.dart';
import '../../widgets/app_image.dart';
import '../../widgets/gradient_background.dart';
import '../../widgets/poster_card.dart';
import '../../widgets/state_views.dart';

class PersonScreen extends StatefulWidget {
  const PersonScreen({
    super.key,
    required this.personId,
    required this.name,
    this.repository,
  });

  final int personId;
  final String name;
  final MovieRepository? repository;

  @override
  State<PersonScreen> createState() => _PersonScreenState();
}

class _PersonScreenState extends State<PersonScreen> {
  PersonDetails? _person;
  String? _errorKey;
  bool _bioExpanded = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _errorKey = null);
    try {
      final person = await (widget.repository ?? appRepository).person(
        widget.personId,
      );
      if (mounted) setState(() => _person = person);
    } catch (error) {
      if (mounted) setState(() => _errorKey = apiErrorKey(error));
    }
  }

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;
    final person = _person;

    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(title: Text(person?.name ?? widget.name)),
      body: GradientBackground(
        glow: false,
        child: SafeArea(
          top: false,
          child: Builder(
            builder: (context) {
              if (_errorKey != null) {
                return ErrorView(
                  message: strings.t(_errorKey!),
                  onRetry: _load,
                );
              }
              if (person == null) {
                return const Center(child: CircularProgressIndicator());
              }
              return CustomScrollView(
                physics: const BouncingScrollPhysics(),
                slivers: [
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 4, 20, 0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(22),
                                child: SizedBox(
                                  width: 112,
                                  height: 150,
                                  child: AppImage(
                                    url: AppConfig.imageUrl(
                                      person.profilePath,
                                      size: 'w342',
                                    ),
                                    fallbackIcon: Icons.person_outline_rounded,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      person.name,
                                      style: Theme.of(
                                        context,
                                      ).textTheme.headlineSmall,
                                    ),
                                    if (person.knownFor.isNotEmpty) ...[
                                      const SizedBox(height: 6),
                                      Text(
                                        '${strings.t('known_for')}: ${person.knownFor}',
                                        style: Theme.of(
                                          context,
                                        ).textTheme.bodySmall,
                                      ),
                                    ],
                                    if (person.birthday != null &&
                                        person.birthday!.isNotEmpty) ...[
                                      const SizedBox(height: 10),
                                      _InfoLine(
                                        icon: Icons.cake_outlined,
                                        text: person.birthday!,
                                      ),
                                    ],
                                    if (person.placeOfBirth != null &&
                                        person.placeOfBirth!.isNotEmpty)
                                      _InfoLine(
                                        icon: Icons.place_outlined,
                                        text: person.placeOfBirth!,
                                      ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          if (person.biography.isNotEmpty) ...[
                            const SizedBox(height: 22),
                            Text(
                              strings.t('biography'),
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                            const SizedBox(height: 8),
                            AnimatedSize(
                              duration: const Duration(milliseconds: 200),
                              alignment: Alignment.topCenter,
                              child: Text(
                                person.biography,
                                maxLines: _bioExpanded ? null : 5,
                                overflow: _bioExpanded
                                    ? TextOverflow.visible
                                    : TextOverflow.ellipsis,
                                style: Theme.of(context).textTheme.bodyMedium
                                    ?.copyWith(
                                      color: AppColors.textLow,
                                      height: 1.6,
                                    ),
                              ),
                            ),
                            if (person.biography.length > 240)
                              Padding(
                                padding: const EdgeInsets.only(top: 6),
                                child: GestureDetector(
                                  onTap: () => setState(
                                    () => _bioExpanded = !_bioExpanded,
                                  ),
                                  child: Text(
                                    strings.t(
                                      _bioExpanded ? 'read_less' : 'read_more',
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
                          const SizedBox(height: 22),
                          Text(
                            strings.t('filmography'),
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                        ],
                      ),
                    ),
                  ),
                  if (person.credits.isEmpty)
                    SliverToBoxAdapter(
                      child: EmptyState(
                        icon: Icons.movie_outlined,
                        title: strings.t('no_results'),
                      ),
                    )
                  else
                    SliverPadding(
                      padding: const EdgeInsets.fromLTRB(20, 14, 20, 30),
                      sliver: SliverGrid(
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 3,
                              crossAxisSpacing: 14,
                              mainAxisSpacing: 18,
                              childAspectRatio: 0.46,
                            ),
                        delegate: SliverChildBuilderDelegate(
                          (context, index) => PosterCard(
                            movie: person.credits[index],
                            width: double.infinity,
                          ),
                          childCount: person.credits.length,
                        ),
                      ),
                    ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _InfoLine extends StatelessWidget {
  const _InfoLine({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Row(
        children: [
          Icon(icon, size: 14, color: AppColors.textLow),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              text,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ),
        ],
      ),
    );
  }
}
