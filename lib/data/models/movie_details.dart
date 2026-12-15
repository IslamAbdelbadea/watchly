import 'movie.dart';

class CastMember {
  const CastMember({
    required this.id,
    required this.name,
    this.character = '',
    this.profilePath,
    this.order = 0,
  });

  final int id;
  final String name;
  final String character;
  final String? profilePath;
  final int order;

  factory CastMember.fromJson(Map<String, dynamic> json) => CastMember(
    id: (json['id'] as num?)?.toInt() ?? 0,
    name: (json['name'] ?? '') as String,
    character: (json['character'] ?? '') as String,
    profilePath: json['profile_path'] as String?,
    order: (json['order'] as num?)?.toInt() ?? 0,
  );
}

class Video {
  const Video({
    required this.key,
    required this.name,
    this.site = 'YouTube',
    this.type = 'Trailer',
    this.official = false,
  });

  final String key;
  final String name;
  final String site;
  final String type;
  final bool official;

  bool get isYouTube => site.toLowerCase() == 'youtube';

  factory Video.fromJson(Map<String, dynamic> json) => Video(
    key: (json['key'] ?? '') as String,
    name: (json['name'] ?? '') as String,
    site: (json['site'] ?? 'YouTube') as String,
    type: (json['type'] ?? 'Trailer') as String,
    official: json['official'] == true,
  );
}

class Provider {
  const Provider({required this.id, required this.name, this.logoPath});

  final int id;
  final String name;
  final String? logoPath;

  factory Provider.fromJson(Map<String, dynamic> json) => Provider(
    id: (json['provider_id'] as num?)?.toInt() ?? 0,
    name: (json['provider_name'] ?? '') as String,
    logoPath: json['logo_path'] as String?,
  );
}

class WatchProviders {
  const WatchProviders({
    this.link = '',
    this.stream = const [],
    this.rent = const [],
    this.buy = const [],
  });

  final String link;
  final List<Provider> stream;
  final List<Provider> rent;
  final List<Provider> buy;

  bool get isEmpty => stream.isEmpty && rent.isEmpty && buy.isEmpty;

  static const WatchProviders empty = WatchProviders();

  factory WatchProviders.fromJson(Map<String, dynamic> json, String region) {
    final results = json['results'];
    if (results is! Map) return WatchProviders.empty;
    final forRegion = results[region] ?? results['US'];
    if (forRegion is! Map) return WatchProviders.empty;

    List<Provider> parse(String key) {
      final list = forRegion[key];
      if (list is! List) return const [];
      return list
          .whereType<Map>()
          .map((item) => Provider.fromJson(Map<String, dynamic>.from(item)))
          .toList();
    }

    return WatchProviders(
      link: (forRegion['link'] ?? '') as String,
      stream: parse('flatrate'),
      rent: parse('rent'),
      buy: parse('buy'),
    );
  }
}

class MovieDetails {
  const MovieDetails({
    required this.movie,
    this.runtime,
    this.tagline = '',
    this.status = '',
    this.budget,
    this.revenue,
    this.imdbId,
    this.cast = const [],
    this.videos = const [],
    this.similar = const [],
    this.recommendations = const [],
    this.providers = WatchProviders.empty,
  });

  final Movie movie;
  final int? runtime;
  final String tagline;
  final String status;
  final int? budget;
  final int? revenue;
  final String? imdbId;
  final List<CastMember> cast;
  final List<Video> videos;
  final List<Movie> similar;
  final List<Movie> recommendations;
  final WatchProviders providers;

  /// First official YouTube trailer, falling back to any YouTube clip.
  Video? get trailer {
    for (final video in videos) {
      if (video.isYouTube && video.type == 'Trailer' && video.official)
        return video;
    }
    for (final video in videos) {
      if (video.isYouTube && video.type == 'Trailer') return video;
    }
    for (final video in videos) {
      if (video.isYouTube) return video;
    }
    return null;
  }

  MovieDetails withProviders(WatchProviders value) => MovieDetails(
    movie: movie,
    runtime: runtime,
    tagline: tagline,
    status: status,
    budget: budget,
    revenue: revenue,
    imdbId: imdbId,
    cast: cast,
    videos: videos,
    similar: similar,
    recommendations: recommendations,
    providers: value,
  );

  factory MovieDetails.fromJson(Map<String, dynamic> json) {
    final credits = json['credits'];
    final videos = json['videos'];
    final similar = json['similar'];
    final recommendations = json['recommendations'];

    List<Movie> movies(Object? node) {
      if (node is! Map) return const [];
      final results = node['results'];
      if (results is! List) return const [];
      return results
          .whereType<Map>()
          .map((item) => Movie.fromJson(Map<String, dynamic>.from(item)))
          .where((movie) => movie.id != 0)
          .toList();
    }

    return MovieDetails(
      movie: Movie.fromJson(json),
      runtime: (json['runtime'] as num?)?.toInt(),
      tagline: (json['tagline'] ?? '') as String,
      status: (json['status'] ?? '') as String,
      budget: (json['budget'] as num?)?.toInt(),
      revenue: (json['revenue'] as num?)?.toInt(),
      imdbId: json['imdb_id'] as String?,
      cast: credits is Map && credits['cast'] is List
          ? (credits['cast'] as List)
                .whereType<Map>()
                .map(
                  (item) =>
                      CastMember.fromJson(Map<String, dynamic>.from(item)),
                )
                .take(20)
                .toList()
          : const [],
      videos: videos is Map && videos['results'] is List
          ? (videos['results'] as List)
                .whereType<Map>()
                .map((item) => Video.fromJson(Map<String, dynamic>.from(item)))
                .toList()
          : const [],
      similar: movies(similar),
      recommendations: movies(recommendations),
    );
  }
}
