import 'package:flutter/material.dart';

import '../../core/l10n/app_strings.dart';
import '../../core/theme/app_colors.dart';
import '../../data/local/app_prefs.dart';
import '../../widgets/brand_mark.dart';
import '../../widgets/gradient_background.dart';
import '../../widgets/press_scale.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key, required this.onDone});

  final VoidCallback onDone;

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _controller = PageController();
  int _page = 0;

  static const _pages = [
    _OnboardPage(
      icon: Icons.local_movies_rounded,
      titleKey: 'onboarding_1_title',
      bodyKey: 'onboarding_1_body',
    ),
    _OnboardPage(
      icon: Icons.play_circle_fill_rounded,
      titleKey: 'onboarding_2_title',
      bodyKey: 'onboarding_2_body',
    ),
    _OnboardPage(
      icon: Icons.live_tv_rounded,
      titleKey: 'onboarding_3_title',
      bodyKey: 'onboarding_3_body',
    ),
    _OnboardPage(
      icon: Icons.auto_awesome_rounded,
      titleKey: 'onboarding_4_title',
      bodyKey: 'onboarding_4_body',
    ),
  ];

  Future<void> _finish() async {
    await AppPrefs.instance.setBool(AppPrefs.onboardingKey, true);
    widget.onDone();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;
    final text = Theme.of(context).textTheme;
    final isLast = _page == _pages.length - 1;

    return Scaffold(
      body: GradientBackground(
        child: SafeArea(
          child: Column(
            children: [
              Align(
                alignment: AlignmentDirectional.centerEnd,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
                  child: TextButton(
                    onPressed: _finish,
                    child: Text(strings.t('onboarding_skip')),
                  ),
                ),
              ),
              Expanded(
                child: PageView.builder(
                  controller: _controller,
                  itemCount: _pages.length,
                  onPageChanged: (index) => setState(() => _page = index),
                  itemBuilder: (context, index) {
                    final page = _pages[index];
                    return Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 32),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          TweenAnimationBuilder<double>(
                            key: ValueKey(index),
                            tween: Tween(begin: 0.85, end: 1),
                            duration: const Duration(milliseconds: 480),
                            curve: Curves.easeOutBack,
                            builder: (context, value, child) =>
                                Transform.scale(scale: value, child: child),
                            child: Container(
                              width: 190,
                              height: 190,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                gradient: RadialGradient(
                                  colors: [
                                    AppColors.sky.withValues(alpha: 0.22),
                                    AppColors.sky.withValues(alpha: 0.02),
                                  ],
                                ),
                                border: Border.all(
                                  color: AppColors.sky.withValues(alpha: 0.25),
                                ),
                              ),
                              child: Icon(
                                page.icon,
                                size: 78,
                                color: AppColors.sky,
                              ),
                            ),
                          ),
                          const SizedBox(height: 44),
                          Text(
                            strings.t(page.titleKey),
                            textAlign: TextAlign.center,
                            style: text.headlineMedium,
                          ),
                          const SizedBox(height: 12),
                          Text(
                            strings.t(page.bodyKey),
                            textAlign: TextAlign.center,
                            style: text.bodyMedium?.copyWith(
                              color: AppColors.textLow,
                              height: 1.55,
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 0, 24, 28),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(_pages.length, (index) {
                        final active = index == _page;
                        return AnimatedContainer(
                          duration: const Duration(milliseconds: 240),
                          margin: const EdgeInsets.symmetric(horizontal: 4),
                          width: active ? 24 : 7,
                          height: 7,
                          decoration: BoxDecoration(
                            color: active ? AppColors.sky : AppColors.stroke,
                            borderRadius: BorderRadius.circular(4),
                          ),
                        );
                      }),
                    ),
                    const SizedBox(height: 26),
                    PressScale(
                      onTap: () {
                        if (isLast) {
                          _finish();
                        } else {
                          _controller.nextPage(
                            duration: const Duration(milliseconds: 320),
                            curve: Curves.easeOutCubic,
                          );
                        }
                      },
                      child: Container(
                        height: 56,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          gradient: AppColors.brandGradient,
                          borderRadius: BorderRadius.circular(18),
                        ),
                        child: Text(
                          strings.t(
                            isLast ? 'onboarding_start' : 'onboarding_next',
                          ),
                          style: const TextStyle(
                            color: AppColors.ink,
                            fontWeight: FontWeight.w800,
                            fontSize: 16,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 18),
                    const BrandMark(size: 26, radius: 8),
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

class _OnboardPage {
  const _OnboardPage({
    required this.icon,
    required this.titleKey,
    required this.bodyKey,
  });

  final IconData icon;
  final String titleKey;
  final String bodyKey;
}
