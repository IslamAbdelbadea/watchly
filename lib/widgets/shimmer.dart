import 'package:flutter/material.dart';

import '../core/theme/app_colors.dart';

/// A light sweeping highlight used for skeletons.
class Shimmer extends StatefulWidget {
  const Shimmer({
    super.key,
    required this.child,
    this.baseColor,
    this.highlightColor,
    this.radius = 18,
  });

  final Widget child;
  final Color? baseColor;
  final Color? highlightColor;
  final double radius;

  @override
  State<Shimmer> createState() => _ShimmerState();
}

class _ShimmerState extends State<Shimmer> with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1400),
  )..repeat();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final base =
        widget.baseColor ??
        (dark ? AppColors.navyElevated : AppColors.lightElevated);
    final highlight =
        widget.highlightColor ??
        (dark ? AppColors.navyHigh : const Color(0xFFF7FBFF));

    return ClipRRect(
      borderRadius: BorderRadius.circular(widget.radius),
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          return ShaderMask(
            blendMode: BlendMode.srcATop,
            shaderCallback: (bounds) {
              final slide = _controller.value * 3 - 1;
              return LinearGradient(
                colors: [base, highlight, base],
                stops: const [0.2, 0.5, 0.8],
                begin: Alignment(-1 + slide, -1),
                end: Alignment(1 + slide, 1),
              ).createShader(bounds);
            },
            child: child,
          );
        },
        child: Container(color: base, child: widget.child),
      ),
    );
  }
}

/// Placeholder block used by skeletons.
class SkeletonBox extends StatelessWidget {
  const SkeletonBox({super.key, this.width, this.height, this.radius = 18});

  final double? width;
  final double? height;
  final double radius;

  @override
  Widget build(BuildContext context) {
    return Shimmer(
      radius: radius,
      child: SizedBox(width: width, height: height ?? 16),
    );
  }
}
