import 'package:flutter/material.dart';

import '../core/theme/app_colors.dart';
import 'app_image.dart';

/// Avatar choices shipped with the app. Kept from the previous version so
/// existing profiles that stored one of these paths still resolve.
const List<String> kAvatarAssets = [
  'assets/images/gamer(1).png',
  'assets/images/gamer2.png',
  'assets/images/gamer3.png',
  'assets/images/gamer4.png',
  'assets/images/gamer5.png',
  'assets/images/gamer6.png',
  'assets/images/gamer7.png',
  'assets/images/gamer8.png',
  'assets/images/gamer9.png',
];

class UserAvatar extends StatelessWidget {
  const UserAvatar({
    super.key,
    required this.path,
    required this.name,
    this.size = 64,
  });

  final String? path;
  final String name;
  final double size;

  @override
  Widget build(BuildContext context) {
    final avatarPath = path ?? '';
    final isNetwork = avatarPath.startsWith('http');
    final isAsset = avatarPath.startsWith('assets/') && !isNetwork;

    Widget child;
    if (isNetwork) {
      child = AppImage(url: avatarPath, fallbackIcon: Icons.person_rounded);
    } else if (isAsset) {
      child = Image.asset(
        avatarPath,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => _initials(context),
      );
    } else {
      child = _initials(context);
    }

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(
          color: AppColors.sky.withValues(alpha: 0.5),
          width: 1.6,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: child,
    );
  }

  Widget _initials(BuildContext context) {
    final initial = name.trim().isEmpty
        ? '?'
        : name.trim().characters.first.toUpperCase();
    return Container(
      decoration: const BoxDecoration(gradient: AppColors.brandGradient),
      alignment: Alignment.center,
      child: Text(
        initial,
        style: TextStyle(
          color: AppColors.ink,
          fontWeight: FontWeight.w800,
          fontSize: size * 0.4,
        ),
      ),
    );
  }
}
