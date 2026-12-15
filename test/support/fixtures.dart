import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

/// Canned TMDB responses so the whole data path (client -> model -> UI) can be
/// exercised without network access. Arabic requests get Arabic titles, which
/// is what TMDB does for `language=ar`.
class _Fixture {
  const _Fixture(
    this.id,
    this.title,
    this.titleAr,
    this.year,
    this.rating,
    this.poster,
    this.genres,
    this.overview,
  );

  final int id;
  final String title;
  final String titleAr;
  final int year;
  final double rating;
  final String poster;
  final List<int> genres;
  final String overview;
}

const _fixtures = [
  _Fixture(
    1,
    'Dune: Part Two',
    'كثيب: الجزء الثاني',
    2024,
    8.2,
    '/p1.jpg',
    [878, 12],
    'Paul Atreides unites with the Fremen to wage war against the House Harkonnen.',
  ),
  _Fixture(2, 'Oppenheimer', 'أوبنهايمر', 2023, 8.1, '/p2.jpg', [
    18,
    36,
  ], 'The story of the American scientist who built the first atomic bomb.'),
  _Fixture(3, 'The Batman', 'باتمان', 2022, 7.7, '/p3.jpg', [
    80,
    9648,
  ], 'A masked vigilante hunts a serial killer stalking Gotham.'),
  _Fixture(
    4,
    'Interstellar',
    'بين النجوم',
    2014,
    8.4,
    '/p4.jpg',
    [878, 18],
    'Explorers travel through a wormhole in search of a new home for humanity.',
  ),
  _Fixture(
    5,
    'Spider-Man: Across the Spider-Verse',
    'سبايدرمان: عبر عالم العنكبوت',
    2023,
    8.4,
    '/p5.jpg',
    [16, 28],
    'Miles Morales meets a team of Spider-People and clashes over how to save the multiverse.',
  ),
  _Fixture(
    6,
    'A Very Long Movie Title That Should Truncate',
    'عنوان طويل جدًا للفيلم',
    2021,
    6.9,
    '/p6.jpg',
    [35, 10749],
    'A long title used to check how the cards handle overflow.',
  ),
  _Fixture(7, 'Arrival', 'الوصول', 2016, 7.6, '/p1.jpg', [
    878,
    18,
  ], 'A linguist works with the military to talk with alien visitors.'),
  _Fixture(8, 'Blade Runner 2049', 'بليد رانر 2049', 2017, 7.6, '/p2.jpg', [
    878,
    18,
  ], 'A young blade runner discovers a secret that could destabilise society.'),
];

Map<String, dynamic> _movieJson(_Fixture f, {required bool arabic}) => {
  'id': f.id,
  'title': arabic ? f.titleAr : f.title,
  'original_title': f.title,
  'overview': f.overview,
  'poster_path': f.poster,
  'backdrop_path': f.poster,
  'release_date': '${f.year}-03-14',
  'vote_average': f.rating,
  'vote_count': 8200,
  'genre_ids': f.genres,
  'original_language': 'en',
  'popularity': 900.0 - f.id,
};

Map<String, dynamic> _page(List<_Fixture> items, bool arabic) => {
  'page': 1,
  'results': items.map((f) => _movieJson(f, arabic: arabic)).toList(),
  'total_pages': 3,
  'total_results': items.length,
};

Map<String, dynamic> _details(_Fixture f, bool arabic) {
  final json = _movieJson(f, arabic: arabic);
  return {
    ...json,
    'runtime': 166,
    'tagline': 'Long live the fighters.',
    'status': 'Released',
    'budget': 190000000,
    'revenue': 714000000,
    'imdb_id': 'tt15239678',
    'genres': f.genres.map((id) => {'id': id, 'name': 'Genre $id'}).toList(),
    'credits': {
      'cast': [
        for (var i = 0; i < 8; i++)
          {
            'id': 100 + i,
            'name': [
              'Timothée Chalamet',
              'Zendaya',
              'Rebecca Ferguson',
              'Javier Bardem',
              'Austin Butler',
              'Florence Pugh',
              'Josh Brolin',
              'Stellan Skarsgård',
            ][i],
            'character': [
              'Paul Atreides',
              'Chani',
              'Lady Jessica',
              'Stilgar',
              'Feyd-Rautha',
              'Princess Irulan',
              'Gurney Halleck',
              'Baron Harkonnen',
            ][i],
            'profile_path': null,
            'order': i,
          },
      ],
    },
    'videos': {
      'results': [
        {
          'key': 'Way9Dexny3w',
          'name': 'Official Trailer',
          'site': 'YouTube',
          'type': 'Trailer',
          'official': true,
        },
      ],
    },
    'similar': {
      'results': _fixtures
          .where((o) => o.id != f.id)
          .take(6)
          .map((o) => _movieJson(o, arabic: arabic))
          .toList(),
    },
    'recommendations': {
      'results': _fixtures
          .where((o) => o.id != f.id)
          .skip(2)
          .take(4)
          .map((o) => _movieJson(o, arabic: arabic))
          .toList(),
    },
  };
}

Map<String, dynamic> _providers() => {
  'id': 1,
  'results': {
    'EG': {
      'link': 'https://www.themoviedb.org/movie/1/watch?locale=EG',
      'flatrate': [
        {
          'provider_id': 8,
          'provider_name': 'Netflix',
          'logo_path': '/netflix.png',
        },
        {
          'provider_id': 119,
          'provider_name': 'Prime Video',
          'logo_path': '/prime.png',
        },
        {
          'provider_id': 1899,
          'provider_name': 'HBO Max',
          'logo_path': '/hbo.png',
        },
      ],
      'rent': [
        {
          'provider_id': 2,
          'provider_name': 'Apple TV',
          'logo_path': '/apple.png',
        },
      ],
      'buy': [
        {
          'provider_id': 2,
          'provider_name': 'Apple TV',
          'logo_path': '/apple.png',
        },
      ],
    },
  },
};

Map<String, dynamic> _person(int id) => {
  'id': id,
  'name': 'Denis Villeneuve',
  'biography':
      'Denis Villeneuve is a Canadian filmmaker. He has received various accolades, including a Canadian Screen Award, and nominations for an Academy Award and a BAFTA.',
  'profile_path': null,
  'birthday': '1967-10-03',
  'place_of_birth': 'Trois-Rivières, Quebec, Canada',
  'known_for_department': 'Directing',
  'movie_credits': {
    'cast': _fixtures.map((f) => _movieJson(f, arabic: false)).toList(),
  },
};

http.Client buildMockClient() {
  return MockClient((request) async {
    final path = request.url.path;
    final arabic = (request.url.queryParameters['language'] ?? 'en').startsWith(
      'ar',
    );

    if (path.contains('/watch/providers')) {
      return http.Response(jsonEncode(_providers()), 200, headers: _headers);
    }
    if (path.startsWith('/3/person/')) {
      return http.Response(jsonEncode(_person(101)), 200, headers: _headers);
    }
    if (path.startsWith('/3/movie/') &&
        !path.contains('now_playing') &&
        !path.contains('upcoming') &&
        !path.contains('popular') &&
        !path.contains('top_rated')) {
      final id = int.tryParse(path.split('/').last) ?? 1;
      final fixture = _fixtures.firstWhere(
        (f) => f.id == id,
        orElse: () => _fixtures.first,
      );
      return http.Response(
        jsonEncode(_details(fixture, arabic)),
        200,
        headers: _headers,
      );
    }
    if (path.contains('/search/multi')) {
      final query = (request.url.queryParameters['query'] ?? '').toLowerCase();
      final movies = _fixtures
          .where((f) => f.title.toLowerCase().contains(query))
          .toList();
      return http.Response(
        jsonEncode({
          'results': [
            for (final f in movies)
              {..._movieJson(f, arabic: arabic), 'media_type': 'movie'},
            {
              'id': 101,
              'name': 'Denis Villeneuve',
              'profile_path': null,
              'media_type': 'person',
              'known_for_department': 'Directing',
            },
          ],
        }),
        200,
        headers: _headers,
      );
    }
    if (path.contains('/discover/movie')) {
      return http.Response(
        jsonEncode(_page(_fixtures, arabic)),
        200,
        headers: _headers,
      );
    }
    return http.Response(
      jsonEncode(_page(_fixtures, arabic)),
      200,
      headers: _headers,
    );
  });
}

const _headers = {'content-type': 'application/json; charset=utf-8'};
