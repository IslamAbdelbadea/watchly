import 'package:flutter/material.dart';
import 'package:flutter_cache_manager/flutter_cache_manager.dart';

import '../../core/di.dart';
import '../../core/l10n/app_strings.dart';
import '../../core/theme/app_colors.dart';
import '../../data/auth_service.dart';
import '../../data/local/search_history_store.dart';
import '../../data/local/settings_controller.dart';
import '../../widgets/gradient_background.dart';
import '../../widgets/press_scale.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final _password = TextEditingController();
  bool _busy = false;

  @override
  void dispose() {
    _password.dispose();
    super.dispose();
  }

  void _toast(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), duration: const Duration(seconds: 2)),
    );
  }

  Future<void> _clearCache() async {
    await DefaultCacheManager().emptyCache();
    PaintingBinding.instance.imageCache.clear();
    PaintingBinding.instance.imageCache.clearLiveImages();
    appRepository.invalidate();
    if (mounted) _toast(context.t('cache_cleared'));
  }

  Future<void> _deleteAccount() async {
    final strings = context.strings;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(strings.t('delete_account')),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              strings.t('delete_account_warning'),
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: 14),
            TextField(
              controller: _password,
              obscureText: true,
              decoration: InputDecoration(
                labelText: strings.t('delete_account_confirm'),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(strings.t('cancel')),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(
              strings.t('delete'),
              style: const TextStyle(color: AppColors.danger),
            ),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    setState(() => _busy = true);
    try {
      await AuthService.instance.deleteAccount(_password.text);
      if (mounted) Navigator.of(context).popUntil((route) => route.isFirst);
    } catch (error) {
      if (mounted) {
        setState(() => _busy = false);
        _toast(context.t(authErrorKey(error)));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;
    final settings = SettingsController.instance;

    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(title: Text(strings.t('settings'))),
      body: GradientBackground(
        glow: false,
        child: SafeArea(
          top: false,
          child: ListenableBuilder(
            listenable: settings,
            builder: (context, _) {
              return ListView(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 40),
                children: [
                  _SectionTitle(strings.t('appearance')),
                  _Card(
                    child: Column(
                      children: [
                        _Segmented<ThemeMode>(
                          label: strings.t('theme'),
                          value: settings.themeMode,
                          options: {
                            ThemeMode.system: strings.t('system'),
                            ThemeMode.dark: strings.t('dark'),
                            ThemeMode.light: strings.t('light'),
                          },
                          onChanged: settings.setThemeMode,
                        ),
                        const Divider(height: 26),
                        _Segmented<String>(
                          label: strings.t('language'),
                          value: settings.locale.languageCode,
                          options: const {'en': 'English', 'ar': 'العربية'},
                          onChanged: (code) {
                            settings.setLocale(Locale(code));
                            configureRepositoryFromSettings();
                          },
                        ),
                      ],
                    ),
                  ),
                  _SectionTitle(
                    strings.t('region'),
                    hint: strings.t('region_hint'),
                  ),
                  _Card(
                    child: Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final region in kRegions)
                          PressScale(
                            onTap: () {
                              settings.setRegion(region.code);
                              configureRepositoryFromSettings();
                            },
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 9,
                              ),
                              decoration: BoxDecoration(
                                color: settings.region == region.code
                                    ? AppColors.sky.withValues(alpha: 0.16)
                                    : Colors.transparent,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: settings.region == region.code
                                      ? AppColors.sky.withValues(alpha: 0.5)
                                      : AppColors.stroke,
                                ),
                              ),
                              child: Text(
                                region.label(strings.isArabic),
                                style: TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w600,
                                  color: settings.region == region.code
                                      ? AppColors.sky
                                      : null,
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                  _SectionTitle(strings.t('storage')),
                  _Card(
                    child: Column(
                      children: [
                        _RowAction(
                          icon: Icons.search_off_rounded,
                          label: strings.t('clear_search_history'),
                          onTap: () {
                            SearchHistoryStore.instance.clear();
                            _toast(strings.t('search_history_cleared'));
                          },
                        ),
                        const Divider(height: 20),
                        _RowAction(
                          icon: Icons.cleaning_services_outlined,
                          label: strings.t('clear_cache'),
                          onTap: _clearCache,
                        ),
                      ],
                    ),
                  ),
                  _SectionTitle(strings.t('about_app')),
                  _Card(
                    child: Column(
                      children: [
                        _RowAction(
                          icon: Icons.info_outline_rounded,
                          label: strings.t('version'),
                          trailing: const Text(
                            '2.0.0',
                            style: TextStyle(fontSize: 12.5),
                          ),
                        ),
                        const Divider(height: 20),
                        _RowAction(
                          icon: Icons.movie_outlined,
                          label: 'TMDB',
                          trailing: Text(
                            'themoviedb.org',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 26),
                  OutlinedButton.icon(
                    onPressed: _busy
                        ? null
                        : () async {
                            await AuthService.instance.signOut();
                            if (mounted)
                              Navigator.of(
                                context,
                              ).popUntil((route) => route.isFirst);
                          },
                    icon: const Icon(Icons.logout_rounded, size: 18),
                    label: Text(strings.t('sign_out')),
                  ),
                  const SizedBox(height: 12),
                  TextButton(
                    onPressed: _busy ? null : _deleteAccount,
                    child: Text(
                      strings.t('delete_account'),
                      style: const TextStyle(color: AppColors.danger),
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

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.title, {this.hint});

  final String title;
  final String? hint;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 20, 4, 10),
      child: Row(
        children: [
          Text(
            title,
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
              color: AppColors.textLow,
              letterSpacing: 0.3,
            ),
          ),
          if (hint != null) ...[
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                hint!,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(
                  context,
                ).textTheme.bodySmall?.copyWith(fontSize: 10.5),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _Card extends StatelessWidget {
  const _Card({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.navyElevated,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.stroke),
      ),
      child: child,
    );
  }
}

class _Segmented<T> extends StatelessWidget {
  const _Segmented({
    required this.label,
    required this.value,
    required this.options,
    required this.onChanged,
  });

  final String label;
  final T value;
  final Map<T, String> options;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: Theme.of(context).textTheme.bodyMedium),
        const SizedBox(height: 10),
        Row(
          children: [
            for (final entry in options.entries)
              Expanded(
                child: Padding(
                  padding: const EdgeInsetsDirectional.only(end: 8),
                  child: PressScale(
                    onTap: () => onChanged(entry.key),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: value == entry.key
                            ? AppColors.sky.withValues(alpha: 0.18)
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: value == entry.key
                              ? AppColors.sky.withValues(alpha: 0.6)
                              : AppColors.stroke,
                        ),
                      ),
                      child: Text(
                        entry.value,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                          color: value == entry.key ? AppColors.sky : null,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }
}

class _RowAction extends StatelessWidget {
  const _RowAction({
    required this.icon,
    required this.label,
    this.onTap,
    this.trailing,
  });

  final IconData icon;
  final String label;
  final VoidCallback? onTap;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return PressScale(
      onTap: onTap,
      scale: 0.99,
      child: Row(
        children: [
          Icon(icon, size: 18, color: AppColors.textLow),
          const SizedBox(width: 12),
          Expanded(
            child: Text(label, style: Theme.of(context).textTheme.bodyMedium),
          ),
          if (trailing != null) trailing!,
          if (onTap != null) const Icon(Icons.chevron_right_rounded, size: 18),
        ],
      ),
    );
  }
}
