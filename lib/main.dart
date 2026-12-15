import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'app.dart';
import 'data/library_service.dart';
import 'data/local/app_prefs.dart';
import 'data/local/search_history_store.dart';
import 'data/local/settings_controller.dart';
import 'core/di.dart';
import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await AppPrefs.init();

  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  } catch (error) {
    // The browsing experience works without Firebase; accounts do not.
    debugPrint('Firebase init failed: $error');
  }

  SettingsController.instance.load();
  SearchHistoryStore.instance.load();
  LibraryService.instance.load();
  configureRepositoryFromSettings();

  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  runApp(const WatchlyApp());
}
