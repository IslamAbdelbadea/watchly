import 'package:flutter/material.dart';

import '../core/theme/app_colors.dart';

/// The Watchly mark: a sky-blue gradient tile with a play glyph.
class BrandMark extends StatelessWidget {
  const BrandMark({super.key, this.size = 44, this.radius});

  final double size;
  final double? radius;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        gradient: AppColors.brandGradient,
        borderRadius: BorderRadius.circular(radius ?? size * 0.3),
        boxShadow: [
          BoxShadow(
            color: AppColors.sky.withValues(alpha: 0.35),
            blurRadius: size * 0.5,
            offset: Offset(0, size * 0.12),
          ),
        ],
      ),
      child: Icon(
        Icons.play_arrow_rounded,
        color: AppColors.ink,
        size: size * 0.62,
      ),
    );
  }
}
