import 'package:flutter/material.dart';

import '../../core/l10n/app_strings.dart';
import '../../core/theme/app_colors.dart';
import '../../data/auth_service.dart';
import '../../data/library_service.dart';
import '../../widgets/gradient_background.dart';
import '../../widgets/movie_row.dart';
import '../../widgets/press_scale.dart';
import '../../widgets/state_views.dart';
import '../../widgets/user_avatar.dart';
import '../settings/edit_profile_screen.dart';
import '../settings/settings_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  Map<String, dynamic>? _profile;
  int _tab = 0;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    final data = await AuthService.instance.fetchProfile();
    if (!mounted) return;
    setState(() => _profile = data);
    await LibraryService.instance.syncFromRemote();
  }

  String get _name {
    final fromProfile = _profile?['name'] as String?;
    if (fromProfile != null && fromProfile.trim().isNotEmpty)
      return fromProfile.trim();
    final user = AuthService.instance.currentUser;
    return user?.displayName ?? user?.email?.split('@').first ?? '';
  }

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;
    final user = AuthService.instance.currentUser;

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: GradientBackground(
        glow: false,
        child: SafeArea(
          bottom: false,
          child: AnimatedBuilder(
            animation: LibraryService.instance,
            builder: (context, _) {
              final library = LibraryService.instance;
              final lists = [
                library.watchlist,
                library.favourites,
                library.history,
              ];
              final movies = lists[_tab];

              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 12, 12, 4),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            strings.t('profile'),
                            style: Theme.of(context).textTheme.headlineMedium,
                          ),
                        ),
                        PressScale(
                          onTap: () async {
                            await Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => const SettingsScreen(),
                              ),
                            );
                            _loadProfile();
                          },
                          child: Container(
                            width: 42,
                            height: 42,
                            decoration: BoxDecoration(
                              color: AppColors.navyElevated,
                              shape: BoxShape.circle,
                              border: Border.all(color: AppColors.stroke),
                            ),
                            child: const Icon(
                              Icons.settings_outlined,
                              size: 19,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            AppColors.sky.withValues(alpha: 0.14),
                            AppColors.cyan.withValues(alpha: 0.05),
                          ],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(22),
                        border: Border.all(
                          color: AppColors.sky.withValues(alpha: 0.25),
                        ),
                      ),
                      child: Row(
                        children: [
                          UserAvatar(
                            path: _profile?['user_avatar'] as String?,
                            name: _name,
                            size: 62,
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  _name.isEmpty
                                      ? strings.t('not_signed_in')
                                      : _name,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: Theme.of(context).textTheme.titleMedium
                                      ?.copyWith(fontSize: 17),
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  user?.email ?? strings.t('sign_in_to_sync'),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: Theme.of(context).textTheme.bodySmall,
                                ),
                                if (user != null && !user.emailVerified)
                                  Padding(
                                    padding: const EdgeInsets.only(top: 4),
                                    child: Text(
                                      strings.t('verify_email'),
                                      style: const TextStyle(
                                        color: AppColors.gold,
                                        fontSize: 11.5,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                          IconButton(
                            onPressed: () async {
                              await Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) => EditProfileScreen(
                                    name: _name,
                                    phone:
                                        (_profile?['phone'] as String?) ?? '',
                                    about:
                                        (_profile?['about_me'] as String?) ??
                                        '',
                                    avatarPath:
                                        _profile?['user_avatar'] as String?,
                                  ),
                                ),
                              );
                              _loadProfile();
                            },
                            icon: const Icon(Icons.edit_outlined, size: 19),
                          ),
                        ],
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 18, 20, 0),
                    child: Row(
                      children: [
                        _Stat(
                          label: strings.t('watchlist'),
                          value: library.watchlistCount,
                          icon: Icons.bookmark_border_rounded,
                        ),
                        const SizedBox(width: 10),
                        _Stat(
                          label: strings.t('favourites'),
                          value: library.favouritesCount,
                          icon: Icons.favorite_border_rounded,
                        ),
                        const SizedBox(width: 10),
                        _Stat(
                          label: strings.t('history'),
                          value: library.historyCount,
                          icon: Icons.history_rounded,
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 20, 20, 6),
                    child: Row(
                      children: [
                        for (var index = 0; index < 3; index++)
                          Padding(
                            padding: const EdgeInsetsDirectional.only(end: 8),
                            child: PressScale(
                              onTap: () => setState(() => _tab = index),
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 200),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 8,
                                ),
                                decoration: BoxDecoration(
                                  color: _tab == index
                                      ? AppColors.sky.withValues(alpha: 0.16)
                                      : Colors.transparent,
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: _tab == index
                                        ? AppColors.sky.withValues(alpha: 0.45)
                                        : AppColors.stroke,
                                  ),
                                ),
                                child: Text(
                                  strings.t(
                                    [
                                      'watchlist',
                                      'favourites',
                                      'history',
                                    ][index],
                                  ),
                                  style: TextStyle(
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w600,
                                    color: _tab == index ? AppColors.sky : null,
                                  ),
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: movies.isEmpty
                        ? EmptyState(
                            icon: _emptyIcon,
                            title: strings.t(_emptyTitleKey),
                            body: strings.t(_emptyBodyKey),
                          )
                        : RefreshIndicator(
                            onRefresh: () =>
                                LibraryService.instance.syncFromRemote(),
                            child: MovieGrid(movies: movies),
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

  IconData get _emptyIcon => switch (_tab) {
    0 => Icons.bookmark_border_rounded,
    1 => Icons.favorite_border_rounded,
    _ => Icons.history_rounded,
  };

  String get _emptyTitleKey => switch (_tab) {
    0 => 'empty_watchlist',
    1 => 'empty_favourites',
    _ => 'empty_history',
  };

  String get _emptyBodyKey => switch (_tab) {
    0 => 'empty_watchlist_hint',
    1 => 'empty_favourites_hint',
    _ => 'empty_history_hint',
  };
}

class _Stat extends StatelessWidget {
  const _Stat({required this.label, required this.value, required this.icon});

  final String label;
  final int value;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color: AppColors.navyElevated,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.stroke),
        ),
        child: Column(
          children: [
            Icon(icon, size: 18, color: AppColors.sky),
            const SizedBox(height: 6),
            Text(
              '$value',
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(fontSize: 17),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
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
