import 'movie.dart';

class PersonDetails {
  const PersonDetails({
    required this.id,
    required this.name,
    this.biography = '',
    this.profilePath,
    this.birthday,
    this.placeOfBirth,
    this.knownFor = '',
    this.credits = const [],
  });

  final int id;
  final String name;
  final String biography;
  final String? profilePath;
  final String? birthday;
  final String? placeOfBirth;
  final String knownFor;

  /// Acting credits, most recent first.
  final List<Movie> credits;

  factory PersonDetails.fromJson(Map<String, dynamic> json) {
    final creditsNode = json['movie_credits'];
    List<Movie> credits = const [];
    if (creditsNode is Map && creditsNode['cast'] is List) {
      final list = (creditsNode['cast'] as List)
          .whereType<Map>()
          .map((item) => Movie.fromJson(Map<String, dynamic>.from(item)))
          .where((movie) => movie.id != 0 && movie.releaseDate.isNotEmpty)
          .toList();
      list.sort((a, b) => b.releaseDate.compareTo(a.releaseDate));
      credits = list;
    }

    return PersonDetails(
      id: (json['id'] as num?)?.toInt() ?? 0,
      name: (json['name'] ?? '') as String,
      biography: (json['biography'] ?? '') as String,
      profilePath: json['profile_path'] as String?,
      birthday: json['birthday'] as String?,
      placeOfBirth: json['place_of_birth'] as String?,
      knownFor: (json['known_for_department'] ?? '') as String,
      credits: credits,
    );
  }
}

/// A person shown in search results.
class PersonSummary {
  const PersonSummary({
    required this.id,
    required this.name,
    this.profilePath,
    this.knownFor = '',
  });

  final int id;
  final String name;
  final String? profilePath;
  final String knownFor;

  factory PersonSummary.fromJson(Map<String, dynamic> json) => PersonSummary(
    id: (json['id'] as num?)?.toInt() ?? 0,
    name: (json['name'] ?? '') as String,
    profilePath: json['profile_path'] as String?,
    knownFor: (json['known_for_department'] ?? '') as String,
  );
}
