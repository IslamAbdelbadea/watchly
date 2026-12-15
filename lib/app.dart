import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'core/di.dart';
import 'core/l10n/app_strings.dart';
import 'data/local/settings_controller.dart';
import 'features/splash/splash_screen.dart';

class WatchlyApp extends StatefulWidget {
  const WatchlyApp({super.key});

  @override
  State<WatchlyApp> createState() => _WatchlyAppState();
}

class _WatchlyAppState extends State<WatchlyApp> {
  final SettingsController _settings = SettingsController.instance;

  @override
  void initState() {
    super.initState();
    _settings.addListener(_onSettingsChanged);
  }

  void _onSettingsChanged() {
    configureRepositoryFromSettings();
    setState(() {});
  }

  @override
  void dispose() {
    _settings.removeListener(_onSettingsChanged);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Watchly',
      debugShowCheckedModeBanner: false,
      theme: _settings.themeFor(Brightness.light),
      darkTheme: _settings.themeFor(Brightness.dark),
      themeMode: _settings.themeMode,
      locale: _settings.locale,
      supportedLocales: AppStrings.supportedLocales,
      localizationsDelegates: const [
        AppStrings.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      builder: (context, child) {
        // Keeps text from ballooning on large accessibility scales.
        final scale = MediaQuery.textScalerOf(
          context,
        ).clamp(maxScaleFactor: 1.3);
        return MediaQuery(
          data: MediaQuery.of(context).copyWith(textScaler: scale),
          child: child ?? const SizedBox.shrink(),
        );
      },
      home: const SplashScreen(),
    );
  }
}
