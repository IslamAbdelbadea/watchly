// Renders the app over recorded live TMDB responses and the real poster
// images, then writes screenshots to /downloads/live.
//
//   dart run --define=TMDB_API_KEY=<key> tool/record_live.dart
//   flutter test --dart-define=TMDB_API_KEY=test_key test/live_render_test.dart
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:watchly/core/config/app_config.dart';
import 'package:watchly/core/l10n/app_strings.dart';
import 'package:watchly/core/theme/app_theme.dart';
import 'package:watchly/data/library_service.dart';
import 'package:watchly/data/local/app_prefs.dart';
import 'package:watchly/data/local/search_history_store.dart';
import 'package:watchly/data/local/settings_controller.dart';
import 'package:watchly/data/models/movie.dart';
import 'package:watchly/data/movie_repository.dart';
import 'package:watchly/data/tmdb_api.dart';
import 'package:watchly/features/browse/browse_screen.dart';
import 'package:watchly/features/details/movie_details_screen.dart';
import 'package:watchly/features/home/home_screen.dart';
import 'package:watchly/features/person/person_screen.dart';
import 'package:watchly/features/search/search_screen.dart';
import 'package:watchly/widgets/app_image.dart';

const _dir = '/tmp/live';
const _phone = Size(390, 844);
final _captureKey = GlobalKey();

Map<String, dynamic> _read(String name) =>
    jsonDecode(File('$_dir/$name.json').readAsStringSync())
        as Map<String, dynamic>;

bool _ar(http.Request request) =>
    (request.url.queryParameters['language'] ?? 'en').startsWith('ar');

http.Client _liveClient() {
  return MockClient((request) async {
    final path = request.url.path;
    final suffix = _ar(request) ? '_ar' : '';
    String name;
    if (path.contains('/watch/providers')) {
      name = 'providers';
    } else if (path.startsWith('/3/person/')) {
      name = 'person';
    } else if (path.startsWith('/3/movie/') &&
        !path.contains('now_playing') &&
        !path.contains('upcoming') &&
        !path.contains('popular') &&
        !path.contains('top_rated')) {
      name = 'details';
    } else if (path.contains('/search/')) {
      name = 'search';
    } else if (path.contains('/discover/')) {
      name = 'discover';
    } else if (path.contains('now_playing')) {
      name = 'now_playing$suffix';
    } else if (path.contains('upcoming')) {
      name = 'upcoming$suffix';
    } else if (path.contains('popular')) {
      name = 'popular$suffix';
    } else if (path.contains('top_rated')) {
      name = 'top_rated$suffix';
    } else {
      name = 'trending$suffix';
    }
    final file = File('$_dir/$name.json');
    if (!file.existsSync()) return http.Response('{"results":[]}', 200);
    return http.Response.bytes(
      file.readAsBytesSync(),
      200,
      headers: const {'content-type': 'application/json; charset=utf-8'},
    );
  });
}

Future<void> _loadFonts() async {
  for (final entry in {
    'Manrope': ['400', '500', '600', '700', '800'],
    'Cairo': ['400', '600', '700'],
  }.entries) {
    final loader = FontLoader(entry.key);
    for (final weight in entry.value) {
      loader.addFont(rootBundle.load('assets/fonts/${entry.key}-$weight.ttf'));
    }
    await loader.load();
  }
  final root = Platform.environment['FLUTTER_ROOT'] ?? '/downloads/fl/flutter';
  final icons = File(
    '$root/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf',
  );
  if (icons.existsSync()) {
    final loader = FontLoader('MaterialIcons')
      ..addFont(Future.value(ByteData.sublistView(icons.readAsBytesSync())));
    await loader.load();
  }
}

Future<void> _loadRealImages() async {
  final map =
      jsonDecode(File('$_dir/images.json').readAsStringSync())
          as Map<String, dynamic>;
  final providers = <String, ImageProvider>{};
  for (final entry in map.entries) {
    final file = File(entry.value as String);
    if (file.existsSync())
      providers[entry.key] = MemoryImage(file.readAsBytesSync());
  }
  for (final entry in Map<String, ImageProvider>.from(providers).entries) {
    if (entry.key.contains('/w500/')) {
      providers[entry.key.replaceFirst('/w500/', '/w780/')] = entry.value;
    }
  }
  AppImage.debugImageUrlMap = providers;
  // Fallback for urls that were not recorded (provider logos, etc.) so no
  // widget reaches the on-disk cache manager, which needs platform plugins.
  AppImage.debugImageProviders = providers.values.take(8).toList();
}

Widget _app(Widget home, {bool arabic = false}) => RepaintBoundary(
  key: _captureKey,
  child: MaterialApp(
    debugShowCheckedModeBanner: false,
    theme: AppTheme.build(brightness: Brightness.light, isArabic: arabic),
    darkTheme: AppTheme.build(brightness: Brightness.dark, isArabic: arabic),
    themeMode: ThemeMode.dark,
    locale: Locale(arabic ? 'ar' : 'en'),
    supportedLocales: AppStrings.supportedLocales,
    localizationsDelegates: const [
      AppStrings.delegate,
      GlobalMaterialLocalizations.delegate,
      GlobalWidgetsLocalizations.delegate,
      GlobalCupertinoLocalizations.delegate,
    ],
    home: home,
  ),
);

Future<void> _capture(WidgetTester tester, String name) async {
  await expectLater(
    find.byType(MaterialApp),
    matchesGoldenFile('goldens_live/$name.png'),
  );
}

final bool liveRecordingPresent = File('/tmp/live/details.json').existsSync();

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
    await _loadRealImages();
  });

  setUp(() {
    repository = MovieRepository(api: TmdbApi(client: _liveClient()));
  });

  Future<void> pump(
    WidgetTester tester,
    Widget screen, {
    bool arabic = false,
  }) async {
    repository.isArabic = arabic;
    tester.view.physicalSize = _phone * 2.0;
    tester.view.devicePixelRatio = 2.0;
    addTearDown(tester.view.reset);
    AppImage.requestedUrls.clear();
    await tester.pumpWidget(_app(screen, arabic: arabic));
    await tester.pump();
    final context = tester.element(find.byType(MaterialApp));
    final map = AppImage.debugImageUrlMap!;
    final needed = AppImage.requestedUrls
        .map((url) => map[url])
        .whereType<ImageProvider>()
        .toList();
    await tester.runAsync(() async {
      for (final provider in needed) {
        await precacheImage(provider, context);
      }
    });
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 900));
  }

  final skip = !liveRecordingPresent;

  Future<void> precacheVisible(WidgetTester tester) async {
    final context = tester.element(find.byType(MaterialApp));
    final map = AppImage.debugImageUrlMap!;
    final needed = AppImage.requestedUrls
        .map((url) => map[url])
        .whereType<ImageProvider>()
        .toList();
    await tester.runAsync(() async {
      for (final provider in needed) {
        await precacheImage(provider, context);
      }
    });
    await tester.pump();
  }

  testWidgets('live home en', skip: skip, (tester) async {
    await pump(
      tester,
      HomeScreen(
        onOpenSearch: () {},
        onOpenProfile: () {},
        repository: repository,
      ),
    );
    await _capture(tester, '01_home_en');
  });

  testWidgets('live search en', skip: skip, (tester) async {
    await pump(tester, SearchScreen(repository: repository));
    await tester.enterText(find.byType(TextField).first, 'batman');
    await tester.pump(const Duration(milliseconds: 700));
    await tester.pump(const Duration(milliseconds: 700));
    await precacheVisible(tester);
    await tester.pump(const Duration(milliseconds: 400));
    await _capture(tester, '02_search_en');
  });

  testWidgets('live details en', skip: skip, (tester) async {
    await pump(
      tester,
      MovieDetailsScreen(
        movie: const Movie(id: 693134, title: 'Dune: Part Two'),
        repository: repository,
      ),
    );
    await _capture(tester, '03_details_en');
  });

  testWidgets('live browse en', skip: skip, (tester) async {
    await pump(tester, BrowseScreen(repository: repository));
    await _capture(tester, '04_browse_en');
  });

  testWidgets('live home ar', skip: skip, (tester) async {
    await pump(
      tester,
      HomeScreen(
        onOpenSearch: () {},
        onOpenProfile: () {},
        repository: repository,
      ),
      arabic: true,
    );
    await _capture(tester, '05_home_ar');
  });

  testWidgets('live person en', skip: skip, (tester) async {
    await pump(
      tester,
      PersonScreen(
        personId: 1190668,
        name: 'Timothée Chalamet',
        repository: repository,
      ),
    );
    await _capture(tester, '06_person_en');
  });
}
