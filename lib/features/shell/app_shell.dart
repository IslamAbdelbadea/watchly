import 'dart:ui';

import 'package:flutter/material.dart';

import '../../core/l10n/app_strings.dart';
import '../../core/theme/app_colors.dart';
import '../browse/browse_screen.dart';
import '../../data/movie_repository.dart';
import '../home/home_screen.dart';
import '../profile/profile_screen.dart';
import '../search/search_screen.dart';

/// Main frame with the four tabs and the floating glass navigation bar.
class AppShell extends StatefulWidget {
  const AppShell({super.key, this.repository});

  final MovieRepository? repository;

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _index = 0;

  void _goTo(int index) {
    if (_index == index) return;
    setState(() => _index = index);
  }

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final strings = context.strings;

    final tabs = [
      HomeScreen(
        onOpenSearch: () => _goTo(1),
        onOpenProfile: () => _goTo(3),
        repository: widget.repository,
      ),
      SearchScreen(repository: widget.repository),
      BrowseScreen(repository: widget.repository),
      const ProfileScreen(),
    ];

    return Scaffold(
      extendBody: true,
      body: IndexedStack(index: _index, children: tabs),
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(24),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
            child: Container(
              height: 66,
              padding: const EdgeInsets.symmetric(horizontal: 8),
              decoration: BoxDecoration(
                color: (dark ? AppColors.navyElevated : AppColors.lightSurface)
                    .withValues(alpha: 0.82),
                borderRadius: BorderRadius.circular(24),
                border: Border.all(
                  color: (dark ? AppColors.stroke : AppColors.lightStroke)
                      .withValues(alpha: 0.8),
                ),
              ),
              child: Row(
                children: [
                  _NavItem(
                    icon: Icons.home_rounded,
                    outlineIcon: Icons.home_outlined,
                    label: strings.t('home'),
                    selected: _index == 0,
                    onTap: () => _goTo(0),
                  ),
                  _NavItem(
                    icon: Icons.search_rounded,
                    outlineIcon: Icons.search_rounded,
                    label: strings.t('search'),
                    selected: _index == 1,
                    onTap: () => _goTo(1),
                  ),
                  _NavItem(
                    icon: Icons.grid_view_rounded,
                    outlineIcon: Icons.grid_view_outlined,
                    label: strings.t('browse'),
                    selected: _index == 2,
                    onTap: () => _goTo(2),
                  ),
                  _NavItem(
                    icon: Icons.person_rounded,
                    outlineIcon: Icons.person_outline_rounded,
                    label: strings.t('profile'),
                    selected: _index == 3,
                    onTap: () => _goTo(3),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.icon,
    required this.outlineIcon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final IconData outlineIcon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final activeColor = dark ? AppColors.sky : AppColors.lightPrimary;
    final idleColor = dark ? AppColors.textLow : AppColors.lightTextLow;

    return Expanded(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 260),
          curve: Curves.easeOutCubic,
          margin: const EdgeInsets.symmetric(vertical: 9),
          decoration: BoxDecoration(
            color: selected
                ? activeColor.withValues(alpha: 0.14)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                selected ? icon : outlineIcon,
                size: 22,
                color: selected ? activeColor : idleColor,
              ),
              const SizedBox(height: 3),
              AnimatedDefaultTextStyle(
                duration: const Duration(milliseconds: 200),
                style: TextStyle(
                  fontFamily: Theme.of(context).textTheme.bodySmall?.fontFamily,
                  fontSize: 10.5,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                  color: selected ? activeColor : idleColor,
                ),
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
