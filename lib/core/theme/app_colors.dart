import 'package:flutter/material.dart';

/// Deep sky-blue palette. The app is dark-first; the light theme keeps the
/// same accent so both modes feel like the same product.
class AppColors {
  const AppColors._();

  // Brand
  static const Color sky = Color(0xFF38BDF8);
  static const Color skyDeep = Color(0xFF0EA5E9);
  static const Color skySoft = Color(0xFF7DD3FC);
  static const Color cyan = Color(0xFF22D3EE);
  static const Color gold = Color(0xFFFBBF24);
  static const Color danger = Color(0xFFF87171);

  // Dark surfaces (navy with a blue cast)
  static const Color ink = Color(0xFF050A15);
  static const Color navy = Color(0xFF0A1224);
  static const Color navyElevated = Color(0xFF101D33);
  static const Color navyHigh = Color(0xFF16263F);
  static const Color stroke = Color(0xFF1D3049);
  static const Color textHigh = Color(0xFFEDF4FF);
  static const Color textLow = Color(0xFF93A8C6);

  // Light surfaces
  static const Color lightBg = Color(0xFFF4F8FF);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightElevated = Color(0xFFEAF2FE);
  static const Color lightStroke = Color(0xFFD6E4F7);
  static const Color lightTextHigh = Color(0xFF0A1224);
  static const Color lightTextLow = Color(0xFF5A7191);
  static const Color lightPrimary = Color(0xFF0284C7);

  static const LinearGradient brandGradient = LinearGradient(
    colors: [skySoft, sky, skyDeep],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient posterFade = LinearGradient(
    colors: [Color(0x00050A15), Color(0xE6050A15)],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    stops: [0.45, 1],
  );
}
