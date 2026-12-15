import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'app_colors.dart';

class AppTheme {
  const AppTheme._();

  static ThemeData build({
    required Brightness brightness,
    required bool isArabic,
  }) {
    final dark = brightness == Brightness.dark;
    final family = isArabic ? 'Cairo' : 'Manrope';
    final fallback = isArabic
        ? const <String>['Manrope']
        : const <String>['Cairo'];

    final scheme =
        ColorScheme.fromSeed(
          seedColor: AppColors.sky,
          brightness: brightness,
        ).copyWith(
          primary: dark ? AppColors.sky : AppColors.lightPrimary,
          onPrimary: dark ? AppColors.ink : Colors.white,
          secondary: dark ? AppColors.cyan : AppColors.skyDeep,
          onSecondary: dark ? AppColors.ink : Colors.white,
          surface: dark ? AppColors.navy : AppColors.lightSurface,
          onSurface: dark ? AppColors.textHigh : AppColors.lightTextHigh,
          error: AppColors.danger,
        );

    final base = dark
        ? Typography.material2021().white
        : Typography.material2021().black;
    final textTheme = base
        .apply(
          fontFamily: family,
          fontFamilyFallback: fallback,
          bodyColor: dark ? AppColors.textHigh : AppColors.lightTextHigh,
          displayColor: dark ? AppColors.textHigh : AppColors.lightTextHigh,
        )
        .copyWith(
          displaySmall: base.displaySmall?.copyWith(
            fontFamily: family,
            fontFamilyFallback: fallback,
            fontWeight: FontWeight.w800,
            letterSpacing: -1,
            fontSize: 34,
            height: 1.15,
          ),
          headlineMedium: base.headlineMedium?.copyWith(
            fontFamily: family,
            fontFamilyFallback: fallback,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.6,
            fontSize: 26,
            height: 1.2,
          ),
          headlineSmall: base.headlineSmall?.copyWith(
            fontFamily: family,
            fontFamilyFallback: fallback,
            fontWeight: FontWeight.w700,
            fontSize: 21,
            letterSpacing: -0.3,
          ),
          titleMedium: base.titleMedium?.copyWith(
            fontFamily: family,
            fontFamilyFallback: fallback,
            fontWeight: FontWeight.w700,
            fontSize: 16,
          ),
          titleSmall: base.titleSmall?.copyWith(
            fontFamily: family,
            fontFamilyFallback: fallback,
            fontWeight: FontWeight.w600,
            fontSize: 14,
          ),
          bodyMedium: base.bodyMedium?.copyWith(
            fontFamily: family,
            fontFamilyFallback: fallback,
            fontSize: 14,
            height: 1.45,
          ),
          bodySmall: base.bodySmall?.copyWith(
            fontFamily: family,
            fontFamilyFallback: fallback,
            fontSize: 12.5,
            height: 1.4,
            color: dark ? AppColors.textLow : AppColors.lightTextLow,
          ),
          labelLarge: base.labelLarge?.copyWith(
            fontFamily: family,
            fontFamilyFallback: fallback,
            fontWeight: FontWeight.w700,
            fontSize: 14,
            letterSpacing: 0.2,
          ),
        );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      fontFamily: family,
      fontFamilyFallback: fallback,
      textTheme: textTheme,
      scaffoldBackgroundColor: dark ? AppColors.ink : AppColors.lightBg,
      canvasColor: dark ? AppColors.ink : AppColors.lightBg,
      splashFactory: InkSparkle.splashFactory,
      dividerColor: dark ? AppColors.stroke : AppColors.lightStroke,
      iconTheme: IconThemeData(
        color: dark ? AppColors.textHigh : AppColors.lightTextHigh,
        size: 22,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: dark ? AppColors.ink : AppColors.lightBg,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        centerTitle: false,
        iconTheme: IconThemeData(
          color: dark ? AppColors.textHigh : AppColors.lightTextHigh,
        ),
        titleTextStyle: textTheme.headlineSmall,
        systemOverlayStyle: dark
            ? SystemUiOverlayStyle.light
            : SystemUiOverlayStyle.dark,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: dark ? AppColors.navyElevated : AppColors.lightElevated,
        hintStyle: textTheme.bodyMedium?.copyWith(
          color: dark ? AppColors.textLow : AppColors.lightTextLow,
        ),
        labelStyle: textTheme.bodyMedium?.copyWith(
          color: dark ? AppColors.textLow : AppColors.lightTextLow,
        ),
        prefixIconColor: dark ? AppColors.textLow : AppColors.lightTextLow,
        suffixIconColor: dark ? AppColors.textLow : AppColors.lightTextLow,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 18,
          vertical: 16,
        ),
        border: _border(dark ? AppColors.stroke : AppColors.lightStroke),
        enabledBorder: _border(dark ? AppColors.stroke : AppColors.lightStroke),
        focusedBorder: _border(
          dark ? AppColors.sky : AppColors.lightPrimary,
          width: 1.6,
        ),
        errorBorder: _border(AppColors.danger),
        focusedErrorBorder: _border(AppColors.danger, width: 1.6),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: dark ? AppColors.sky : AppColors.lightPrimary,
          foregroundColor: dark ? AppColors.ink : Colors.white,
          minimumSize: const Size(0, 54),
          textStyle: textTheme.labelLarge,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: dark ? AppColors.textHigh : AppColors.lightTextHigh,
          minimumSize: const Size(0, 54),
          side: BorderSide(
            color: dark ? AppColors.stroke : AppColors.lightStroke,
          ),
          textStyle: textTheme.labelLarge,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: dark ? AppColors.sky : AppColors.lightPrimary,
          textStyle: textTheme.labelLarge,
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: dark ? AppColors.navyHigh : AppColors.lightTextHigh,
        contentTextStyle: textTheme.bodyMedium?.copyWith(
          color: dark ? AppColors.textHigh : Colors.white,
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        insetPadding: const EdgeInsets.all(16),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: dark ? AppColors.navy : AppColors.lightSurface,
        surfaceTintColor: Colors.transparent,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: dark ? AppColors.navyElevated : AppColors.lightSurface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: dark ? AppColors.sky : AppColors.lightPrimary,
      ),
    );
  }

  static OutlineInputBorder _border(Color color, {double width = 1}) {
    return OutlineInputBorder(
      borderRadius: BorderRadius.circular(16),
      borderSide: BorderSide(color: color, width: width),
    );
  }
}
