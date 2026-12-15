import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/config/app_config.dart';
import '../../core/di.dart';
import '../../core/l10n/app_strings.dart';
import '../../core/l10n/genres.dart';
import '../../core/navigation.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/debouncer.dart';
import '../../data/local/search_history_store.dart';
import '../../data/models/person.dart';
import '../../data/movie_repository.dart';
import '../../widgets/app_image.dart';
import '../../widgets/gradient_background.dart';
import '../../widgets/poster_card.dart';
import '../../widgets/press_scale.dart';
import '../../widgets/shimmer.dart';
import '../../widgets/state_views.dart';
import '../browse/genre_screen.dart';
import 'search_cubit.dart';

class SearchScreen extends StatelessWidget {
  const SearchScreen({super.key, this.repository});

  final MovieRepository? repository;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => SearchCubit(repository ?? appRepository),
      child: const _SearchView(),
    );
  }
}

class _SearchView extends StatefulWidget {
  const _SearchView();

  @override
  State<_SearchView> createState() => _SearchViewState();
}

class _SearchViewState extends State<_SearchView> {
  final TextEditingController _controller = TextEditingController();
  final Debouncer _debouncer = Debouncer();

  @override
  void dispose() {
    _controller.dispose();
    _debouncer.dispose();
    super.dispose();
  }

  void _onChanged(String value) {
    setState(() {});
    _debouncer.run(() => context.read<SearchCubit>().search(value));
  }

  void _submit(String value) {
    if (value.trim().isEmpty) return;
    SearchHistoryStore.instance.add(value);
    _debouncer.cancel();
    context.read<SearchCubit>().search(value);
  }

  void _clear() {
    _controller.clear();
    _debouncer.cancel();
    context.read<SearchCubit>().clear();
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: GradientBackground(
        glow: false,
        child: SafeArea(
          bottom: false,
          child: BlocBuilder<SearchCubit, SearchState>(
            builder: (context, state) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 12, 20, 4),
                    child: Text(
                      strings.t('search'),
                      style: Theme.of(context).textTheme.headlineMedium,
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 10, 20, 8),
                    child: _SearchField(
                      controller: _controller,
                      onChanged: _onChanged,
                      onSubmitted: _submit,
                      onClear: _clear,
                    ),
                  ),
                  Expanded(
                    child: state.hasQuery
                        ? _results(context, state)
                        : _discovery(context, state),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _discovery(BuildContext context, SearchState state) {
    final strings = context.strings;
    return ListenableBuilder(
      listenable: SearchHistoryStore.instance,
      builder: (context, _) {
        final history = SearchHistoryStore.instance.items;
        return ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 120),
          children: [
            if (history.isNotEmpty) ...[
              Row(
                children: [
                  Expanded(
                    child: Text(
                      strings.t('search_history'),
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  ),
                  TextButton(
                    onPressed: () => SearchHistoryStore.instance.clear(),
                    child: Text(strings.t('clear_all')),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              for (final item in history)
                PressScale(
                  onTap: () {
                    _controller.text = item;
                    _submit(item);
                  },
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 9),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.history_rounded,
                          size: 18,
                          color: AppColors.textLow,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            item,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                        ),
                        IconButton(
                          visualDensity: VisualDensity.compact,
                          onPressed: () =>
                              SearchHistoryStore.instance.remove(item),
                          icon: const Icon(
                            Icons.close_rounded,
                            size: 16,
                            color: AppColors.textLow,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              const SizedBox(height: 18),
            ],
            Text(
              strings.t('search_empty_title'),
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 6),
            Text(
              strings.t('search_empty_hint'),
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: 22),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final genre in kMovieGenres)
                  PressScale(
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => GenreScreen(genre: genre),
                      ),
                    ),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 9,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.sky.withValues(alpha: 0.08),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: AppColors.sky.withValues(alpha: 0.22),
                        ),
                      ),
                      child: Text(
                        genre.label(strings.isArabic),
                        style: const TextStyle(
                          color: AppColors.skySoft,
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ],
        );
      },
    );
  }

  Widget _results(BuildContext context, SearchState state) {
    final strings = context.strings;
    if (state.loading) {
      return ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 120),
        children: const [
          SkeletonBox(width: 140, height: 20, radius: 8),
          SizedBox(height: 16),
          SkeletonBox(height: 180, radius: 18),
        ],
      );
    }
    if (state.errorKey != null) {
      return ErrorView(
        message: strings.t(state.errorKey!),
        onRetry: () => context.read<SearchCubit>().search(state.query),
      );
    }
    if (state.results.isEmpty) {
      return EmptyState(
        icon: Icons.search_off_rounded,
        title: strings.t('no_results'),
        body: strings.t('no_results_hint'),
      );
    }

    final showPeople =
        state.filter != SearchFilter.movies && state.results.people.isNotEmpty;
    final showMovies =
        state.filter != SearchFilter.people && state.results.movies.isNotEmpty;

    return CustomScrollView(
      physics: const BouncingScrollPhysics(),
      slivers: [
        SliverToBoxAdapter(child: _filterRow(context, state)),
        if (showPeople)
          SliverToBoxAdapter(
            child: SizedBox(
              height: 148,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.fromLTRB(20, 6, 20, 0),
                itemCount: state.results.people.length,
                separatorBuilder: (_, __) => const SizedBox(width: 14),
                itemBuilder: (context, index) =>
                    _PersonChip(person: state.results.people[index]),
              ),
            ),
          ),
        if (showMovies)
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 120),
            sliver: SliverGrid(
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                crossAxisSpacing: 14,
                mainAxisSpacing: 18,
                childAspectRatio: 0.46,
              ),
              delegate: SliverChildBuilderDelegate(
                (context, index) => PosterCard(
                  movie: state.results.movies[index],
                  width: double.infinity,
                ),
                childCount: state.results.movies.length,
              ),
            ),
          )
        else
          const SliverToBoxAdapter(child: SizedBox(height: 120)),
      ],
    );
  }

  Widget _filterRow(BuildContext context, SearchState state) {
    final strings = context.strings;
    final options = {
      SearchFilter.all: strings.t('all'),
      SearchFilter.movies: strings.t('movies'),
      SearchFilter.people: strings.t('people'),
    };
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 4),
      child: Row(
        children: [
          for (final entry in options.entries)
            Padding(
              padding: const EdgeInsetsDirectional.only(end: 8),
              child: PressScale(
                onTap: () => context.read<SearchCubit>().setFilter(entry.key),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 7,
                  ),
                  decoration: BoxDecoration(
                    color: state.filter == entry.key
                        ? AppColors.sky.withValues(alpha: 0.16)
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(11),
                    border: Border.all(
                      color: state.filter == entry.key
                          ? AppColors.sky.withValues(alpha: 0.5)
                          : Colors.transparent,
                    ),
                  ),
                  child: Text(
                    entry.value,
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                      color: state.filter == entry.key ? AppColors.sky : null,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _SearchField extends StatelessWidget {
  const _SearchField({
    required this.controller,
    required this.onChanged,
    required this.onSubmitted,
    required this.onClear,
  });

  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final ValueChanged<String> onSubmitted;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      decoration: BoxDecoration(
        color: dark ? AppColors.navyElevated : AppColors.lightSurface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: dark ? AppColors.stroke : AppColors.lightStroke,
        ),
      ),
      child: TextField(
        controller: controller,
        textInputAction: TextInputAction.search,
        onChanged: onChanged,
        onSubmitted: onSubmitted,
        style: Theme.of(context).textTheme.bodyMedium,
        decoration: InputDecoration(
          hintText: strings.t('search_hint'),
          filled: false,
          border: InputBorder.none,
          enabledBorder: InputBorder.none,
          focusedBorder: InputBorder.none,
          prefixIcon: const Icon(Icons.search_rounded, size: 20),
          suffixIcon: controller.text.isEmpty
              ? null
              : IconButton(
                  onPressed: onClear,
                  icon: const Icon(Icons.close_rounded, size: 18),
                ),
        ),
      ),
    );
  }
}

class _PersonChip extends StatelessWidget {
  const _PersonChip({required this.person});

  final PersonSummary person;

  @override
  Widget build(BuildContext context) {
    return PressScale(
      onTap: () => openPerson(context, person.id, person.name),
      child: SizedBox(
        width: 86,
        child: Column(
          children: [
            ClipOval(
              child: SizedBox(
                width: 76,
                height: 76,
                child: AppImage(
                  url: AppConfig.profileUrl(person.profilePath),
                  fallbackIcon: Icons.person_outline_rounded,
                ),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              person.name,
              maxLines: 2,
              textAlign: TextAlign.center,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }
}
