import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:watchly/core/l10n/app_strings.dart';
import 'package:watchly/core/theme/app_theme.dart';
import 'package:watchly/data/library_service.dart';
import 'package:watchly/data/local/app_prefs.dart';
import 'package:watchly/data/local/search_history_store.dart';
import 'package:watchly/data/local/settings_controller.dart';
import 'package:watchly/data/models/movie.dart';
import 'package:watchly/data/movie_repository.dart';
import 'package:watchly/data/tmdb_api.dart';
import 'package:watchly/features/auth/login_screen.dart';
import 'package:watchly/features/browse/browse_screen.dart';
import 'package:watchly/features/chat/chat_screen.dart';
import 'package:watchly/features/details/movie_details_screen.dart';
import 'package:watchly/features/home/home_screen.dart';
import 'package:watchly/features/onboarding/onboarding_screen.dart';
import 'package:watchly/features/person/person_screen.dart';
import 'package:watchly/features/profile/profile_screen.dart';
import 'package:watchly/features/search/search_screen.dart';
import 'package:watchly/features/settings/settings_screen.dart';
import 'package:watchly/features/shell/app_shell.dart';
import 'package:watchly/widgets/app_image.dart';

import 'support/fixtures.dart';

const _phone = Size(390, 844);

Future<void> _loadFonts() async {
  final families = <String, List<String>>{
    'Manrope': ['400', '500', '600', '700', '800'],
    'Cairo': ['400', '600', '700'],
  };
  for (final entry in families.entries) {
    final loader = FontLoader(entry.key);
    for (final weight in entry.value) {
      loader.addFont(rootBundle.load('assets/fonts/${entry.key}-$weight.ttf'));
    }
    await loader.load();
  }
  // Material icons ship with the SDK, not the app bundle.
  final root = Platform.environment['FLUTTER_ROOT'] ?? '/downloads/fl/flutter';
  final icons = File(
    root + '/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf',
  );
  if (icons.existsSync()) {
    final loader = FontLoader('MaterialIcons')
      ..addFont(Future.value(ByteData.sublistView(icons.readAsBytesSync())));
    await loader.load();
  }
}

Future<void> _loadPosters() async {
  final providers = <ImageProvider>[];
  for (var i = 1; i <= 6; i++) {
    final file = File('test/fixtures/posters/poster$i.png');
    providers.add(MemoryImage(await file.readAsBytes()));
  }
  AppImage.debugImageProviders = providers;
}

Widget _app(Widget home, {bool arabic = false, bool dark = true}) {
  return MaterialApp(
    debugShowCheckedModeBanner: false,
    theme: AppTheme.build(brightness: Brightness.light, isArabic: arabic),
    darkTheme: AppTheme.build(brightness: Brightness.dark, isArabic: arabic),
    themeMode: dark ? ThemeMode.dark : ThemeMode.light,
    locale: Locale(arabic ? 'ar' : 'en'),
    supportedLocales: AppStrings.supportedLocales,
    localizationsDelegates: const [
      AppStrings.delegate,
      GlobalMaterialLocalizations.delegate,
      GlobalWidgetsLocalizations.delegate,
      GlobalCupertinoLocalizations.delegate,
    ],
    home: home,
  );
}

void main() {
  late MovieRepository repository;

  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    SharedPreferences.setMockInitialValues({});
    await AppPrefs.init();
    SettingsController.instance.load();
    SearchHistoryStore.instance.load();
    LibraryService.instance.load();
    await _loadFonts();
    await _loadPosters();
  });

  setUp(() {
    repository = MovieRepository(api: TmdbApi(client: buildMockClient()));
  });

  Future<void> pumpScreen(
    WidgetTester tester,
    Widget screen, {
    bool arabic = false,
    bool dark = true,
    Duration settle = const Duration(milliseconds: 900),
  }) async {
    repository.isArabic = arabic;
    tester.view.physicalSize = _phone * 3;
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(_app(screen, arabic: arabic, dark: dark));
    await tester.pump();
    // Decode the fixture images so they paint in the golden.
    final context = tester.element(find.byType(MaterialApp));
    await tester.runAsync(() async {
      for (final provider
          in AppImage.debugImageProviders ?? const <ImageProvider>[]) {
        await precacheImage(provider, context);
      }
    });
    await tester.pump();
    await tester.pump(settle);
    await tester.pump(const Duration(milliseconds: 400));
  }

  const sample = Movie(
    id: 1,
    title: 'Dune: Part Two',
    posterPath: '/p1.jpg',
    backdropPath: '/p1.jpg',
    releaseDate: '2024-03-14',
    voteAverage: 8.2,
    voteCount: 8200,
    genreIds: [878, 12],
    overview:
        'Paul Atreides unites with the Fremont to wage war against the House Harkonnen.',
  );

  testWidgets('shell home dark en', (tester) async {
    await pumpScreen(tester, AppShell(repository: repository));
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/01_shell_home_dark_en.png'),
    );
  });

  testWidgets('home dark ar', (tester) async {
    await pumpScreen(
      tester,
      HomeScreen(
        onOpenSearch: () {},
        onOpenProfile: () {},
        repository: repository,
      ),
      arabic: true,
    );
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/02_home_dark_ar.png'),
    );
  });

  testWidgets('home light en', (tester) async {
    await pumpScreen(
      tester,
      HomeScreen(
        onOpenSearch: () {},
        onOpenProfile: () {},
        repository: repository,
      ),
      dark: false,
    );
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/03_home_light_en.png'),
    );
  });

  testWidgets('search empty', (tester) async {
    await pumpScreen(tester, SearchScreen(repository: repository));
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/04_search_empty_dark_en.png'),
    );
  });

  testWidgets('search results', (tester) async {
    await pumpScreen(tester, SearchScreen(repository: repository));
    await tester.enterText(find.byType(TextField).first, 'the');
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pump(const Duration(milliseconds: 600));
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/05_search_results_dark_en.png'),
    );
  });

  testWidgets('browse dark en', (tester) async {
    await pumpScreen(tester, BrowseScreen(repository: repository));
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/06_browse_dark_en.png'),
    );
  });

  testWidgets('details dark en', (tester) async {
    await pumpScreen(
      tester,
      MovieDetailsScreen(movie: sample, repository: repository),
    );
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/07_details_dark_en.png'),
    );
  });

  testWidgets('details dark ar', (tester) async {
    await pumpScreen(
      tester,
      MovieDetailsScreen(movie: sample, repository: repository),
      arabic: true,
    );
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/08_details_dark_ar.png'),
    );
  });

  testWidgets('person dark en', (tester) async {
    await pumpScreen(
      tester,
      PersonScreen(
        personId: 101,
        name: 'Denis Villeneuve',
        repository: repository,
      ),
    );
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/09_person_dark_en.png'),
    );
  });

  testWidgets('profile dark en', (tester) async {
    await pumpScreen(tester, const ProfileScreen());
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/10_profile_dark_en.png'),
    );
  });

  testWidgets('settings dark en', (tester) async {
    await pumpScreen(tester, const SettingsScreen());
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/11_settings_dark_en.png'),
    );
  });

  testWidgets('login dark en', (tester) async {
    await pumpScreen(tester, const LoginScreen());
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/12_login_dark_en.png'),
    );
  });

  testWidgets('onboarding dark en', (tester) async {
    await pumpScreen(tester, OnboardingScreen(onDone: () {}));
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/13_onboarding_dark_en.png'),
    );
  });

  testWidgets('chat dark en', (tester) async {
    await pumpScreen(
      tester,
      const ChatScreen(),
      settle: const Duration(seconds: 2),
    );
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/14_chat_dark_en.png'),
    );
  });
}
