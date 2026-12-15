// Records live TMDB responses and the images they reference, so the render
// harness can screenshot real data without opening sockets inside flutter_test.
//   dart run --define=TMDB_API_KEY=<key> tool/record_live.dart
import 'dart:convert';
import 'dart:io';

import 'package:watchly/core/config/app_config.dart';
import 'package:watchly/data/tmdb_api.dart';

const outDir = '/tmp/live';

Future<void> main() async {
  final dir = Directory(outDir);
  await dir.create(recursive: true);
  final images = Directory('$outDir/img');
  await images.create(recursive: true);

  final api = TmdbApi();
  final client = HttpClient();
  final imageMap = <String, String>{};

  Future<void> save(String name, Map<String, dynamic> json) async {
    await File('$outDir/$name.json').writeAsString(jsonEncode(json));
    // Collect every image path in the payload and download it.
    final paths = <String>[];
    void walk(Object? node) {
      if (node is Map) {
        for (final entry in node.entries) {
          if ((entry.key == 'poster_path' || entry.key == 'backdrop_path' || entry.key == 'profile_path' || entry.key == 'logo_path') &&
              entry.value is String) {
            paths.add(entry.value as String);
          } else {
            walk(entry.value);
          }
        }
      } else if (node is List) {
        for (final item in node) {
          walk(item);
        }
      }
    }

    walk(json);
    for (final path in paths.toSet()) {
      final url = AppConfig.imageUrl(path, size: 'w500');
      if (imageMap.containsKey(url)) continue;
      final file = File('$outDir/img/${path.replaceAll('/', '_').replaceAll('.', '_')}.jpg');
      try {
        final request = await client.getUrl(Uri.parse(url));
        final response = await request.close();
        if (response.statusCode == 200) {
          final bytes = await response.fold<List<int>>([], (all, chunk) => all..addAll(chunk));
          await file.writeAsBytes(bytes);
          imageMap[url] = file.path;
        }
      } catch (error) {
        stderr.writeln('image failed $url: $error');
      }
    }
    stdout.writeln('recorded $name');
  }

  Future<Map<String, dynamic>> get(String path, [Map<String, String>? query]) async {
    // TmdbApi keeps _get private; go through the public helpers by writing the
    // raw body through a tiny HTTP call instead.
    final uri = AppConfig.tmdbUri(path, query);
    final request = await client.getUrl(uri);
    final response = await request.close();
    final body = await response.transform(utf8.decoder).join();
    return jsonDecode(body) as Map<String, dynamic>;
  }

  final base = {'language': 'en-US', 'region': 'EG', 'include_adult': 'false'};
  await save('trending', await get('/trending/movie/day', base));
  await save('now_playing', await get('/movie/now_playing', base));
  await save('upcoming', await get('/movie/upcoming', base));
  await save('popular', await get('/movie/popular', base));
  await save('top_rated', await get('/movie/top_rated', base));
  await save('discover', await get('/discover/movie', {...base, 'with_genres': '28', 'sort_by': 'popularity.desc'}));
  await save('search', await get('/search/multi', {'query': 'batman', 'language': 'en-US'}));
  await save('details', await get('/movie/693134', {
    ...base,
    'append_to_response': 'credits,videos,similar,recommendations',
  }));
  await save('providers', await get('/movie/693134/watch/providers'));
  await save('person', await get('/person/1190668', {...base, 'append_to_response': 'movie_credits'}));
  await save('trending_ar', await get('/trending/movie/day', {'language': 'ar', 'region': 'EG'}));
  await save('now_playing_ar', await get('/movie/now_playing', {'language': 'ar', 'region': 'EG'}));
  await save('top_rated_ar', await get('/movie/top_rated', {'language': 'ar', 'region': 'EG'}));
  await save('popular_ar', await get('/movie/popular', {'language': 'ar', 'region': 'EG'}));
  await save('upcoming_ar', await get('/movie/upcoming', {'language': 'ar', 'region': 'EG'}));

  await File('$outDir/images.json').writeAsString(jsonEncode(imageMap));
  client.close();
  api.dispose();
  stdout.writeln('images: ${imageMap.length}');
}
