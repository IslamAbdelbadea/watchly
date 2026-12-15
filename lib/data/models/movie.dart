/// A film as it appears in lists, search results and the user's library.
///
/// The JSON shape matches TMDB's list payload so cached copies and live
/// responses parse through the same code path.
class Movie {
  const Movie({
    required this.id,
    required this.title,
    this.originalTitle = '',
    this.overview = '',
    this.posterPath,
    this.backdropPath,
    this.releaseDate = '',
    this.voteAverage = 0,
    this.voteCount = 0,
    this.genreIds = const [],
    this.originalLanguage = '',
    this.popularity = 0,
    this.character = '',
  });

  final int id;
  final String title;
  final String originalTitle;
  final String overview;
  final String? posterPath;
  final String? backdropPath;
  final String releaseDate;
  final double voteAverage;
  final int voteCount;
  final List<int> genreIds;
  final String originalLanguage;
  final double popularity;

  /// Role played, only filled for cast filmographies.
  final String character;

  factory Movie.fromJson(Map<String, dynamic> json) {
    return Movie(
      id: (json['id'] as num?)?.toInt() ?? 0,
      title: (json['title'] ?? json['name'] ?? '') as String,
      originalTitle:
          (json['original_title'] ?? json['original_name'] ?? '') as String,
      overview: (json['overview'] ?? '') as String,
      posterPath: json['poster_path'] as String?,
      backdropPath: json['backdrop_path'] as String?,
      releaseDate:
          (json['release_date'] ?? json['first_air_date'] ?? '') as String,
      voteAverage: (json['vote_average'] as num?)?.toDouble() ?? 0,
      voteCount: (json['vote_count'] as num?)?.toInt() ?? 0,
      genreIds:
          ((json['genre_ids'] ?? json['genres']) as List?)
              ?.map(
                (g) => g is Map
                    ? (g['id'] as num?)?.toInt() ?? 0
                    : (g as num).toInt(),
              )
              .where((id) => id != 0)
              .toList() ??
          const [],
      originalLanguage: (json['original_language'] ?? '') as String,
      popularity: (json['popularity'] as num?)?.toDouble() ?? 0,
      character: (json['character'] ?? '') as String,
    );
  }

  /// Same key names as TMDB so [Movie.fromJson] can read cached copies.
  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'original_title': originalTitle,
    'overview': overview,
    'poster_path': posterPath,
    'backdrop_path': backdropPath,
    'release_date': releaseDate,
    'vote_average': voteAverage,
    'vote_count': voteCount,
    'genre_ids': genreIds,
    'original_language': originalLanguage,
    'popularity': popularity,
    if (character.isNotEmpty) 'character': character,
  };

  Movie copyWith({String? character}) => Movie(
    id: id,
    title: title,
    originalTitle: originalTitle,
    overview: overview,
    posterPath: posterPath,
    backdropPath: backdropPath,
    releaseDate: releaseDate,
    voteAverage: voteAverage,
    voteCount: voteCount,
    genreIds: genreIds,
    originalLanguage: originalLanguage,
    popularity: popularity,
    character: character ?? this.character,
  );

  int get year {
    if (releaseDate.length < 4) return 0;
    return int.tryParse(releaseDate.substring(0, 4)) ?? 0;
  }

  bool get hasPoster => posterPath != null && posterPath!.isNotEmpty;
  bool get hasBackdrop => backdropPath != null && backdropPath!.isNotEmpty;
}
