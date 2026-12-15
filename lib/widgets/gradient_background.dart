import 'package:flutter/material.dart';

import '../core/theme/app_colors.dart';

/// App background: a deep navy base with two soft sky-blue glows.
class GradientBackground extends StatelessWidget {
  const GradientBackground({super.key, required this.child, this.glow = true});

  final Widget child;
  final bool glow;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      color: dark ? AppColors.ink : AppColors.lightBg,
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: dark
              ? const RadialGradient(
                  center: Alignment(0.85, 0.1),
                  radius: 1.25,
                  colors: [Color(0x2A38BDF8), Color(0x00050A15)],
                )
              : const RadialGradient(
                  center: Alignment(0.85, 0.1),
                  radius: 1.35,
                  colors: [Color(0x220284C7), Color(0x00F4F8FF)],
                ),
        ),
        child: glow
            ? Stack(
                children: [
                  Positioned(
                    top: 60,
                    left: -80,
                    child: _Glow(
                      color: dark ? AppColors.skyDeep : AppColors.sky,
                      size: 260,
                      opacity: dark ? 0.16 : 0.10,
                    ),
                  ),
                  Positioned(
                    bottom: -160,
                    right: -100,
                    child: _Glow(
                      color: dark ? AppColors.cyan : AppColors.skySoft,
                      size: 300,
                      opacity: dark ? 0.10 : 0.08,
                    ),
                  ),
                  child,
                ],
              )
            : child,
      ),
    );
  }
}

class _Glow extends StatelessWidget {
  const _Glow({required this.color, required this.size, required this.opacity});

  final Color color;
  final double size;
  final double opacity;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(
            colors: [
              color.withValues(alpha: opacity),
              color.withValues(alpha: 0),
            ],
          ),
        ),
      ),
    );
  }
}
