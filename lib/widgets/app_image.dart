import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../core/theme/app_colors.dart';
import 'shimmer.dart';

/// Network image with a shimmer placeholder and a graceful fallback tile.
class AppImage extends StatelessWidget {
  const AppImage({
    super.key,
    required this.url,
    this.fit = BoxFit.cover,
    this.radius = 0,
    this.fallbackIcon = Icons.movie_outlined,
    this.width,
    this.height,
  });

  final String url;
  final BoxFit fit;
  final double radius;
  final IconData fallbackIcon;
  final double? width;
  final double? height;

  /// Tests set these to local images so screenshots do not depend on network.
  static ImageProvider? debugImageProvider;
  static List<ImageProvider>? debugImageProviders;

  /// Exact url -> image mapping, so a preview shows the real poster for each
  /// title rather than a generic placeholder.
  static Map<String, ImageProvider>? debugImageUrlMap;

  /// Urls requested since the last reset, so a preview can precache only what
  /// the current screen shows.
  static final Set<String> requestedUrls = <String>{};

  /// Skips the on-disk cache manager and loads straight from the network. Only
  /// used by the live preview harness, where the cache manager has no platform
  /// storage available.
  static bool bypassCacheManager = false;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final fallback = Container(
      width: width,
      height: height,
      color: dark ? AppColors.navyElevated : AppColors.lightElevated,
      alignment: Alignment.center,
      child: Icon(
        fallbackIcon,
        color: dark ? AppColors.stroke : AppColors.lightStroke,
        size: 34,
      ),
    );

    if (debugImageUrlMap != null && url.isNotEmpty) requestedUrls.add(url);
    final urlMap = debugImageUrlMap;
    final debugProviders = debugImageProviders;
    final debugProvider = (urlMap != null && urlMap.containsKey(url))
        ? urlMap[url]
        : debugProviders == null || debugProviders.isEmpty
        ? debugImageProvider
        : debugProviders[url.hashCode.abs() % debugProviders.length];

    Widget image;
    if (debugProvider != null) {
      image = Image(
        image: debugProvider,
        fit: fit,
        width: width,
        height: height,
      );
    } else if (url.isEmpty) {
      image = fallback;
    } else if (bypassCacheManager) {
      image = Image.network(
        url,
        fit: fit,
        width: width,
        height: height,
        loadingBuilder: (context, child, progress) => progress == null
            ? child
            : Shimmer(
                radius: radius,
                child: SizedBox(width: width, height: height),
              ),
        errorBuilder: (context, _, __) => fallback,
      );
    } else {
      image = CachedNetworkImage(
        imageUrl: url,
        fit: fit,
        width: width,
        height: height,
        fadeInDuration: const Duration(milliseconds: 260),
        placeholder: (context, _) => Shimmer(
          radius: radius,
          child: SizedBox(width: width, height: height),
        ),
        errorWidget: (context, _, __) => fallback,
      );
    }

    if (radius <= 0) return image;
    return ClipRRect(borderRadius: BorderRadius.circular(radius), child: image);
  }
}
