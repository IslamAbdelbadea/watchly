/// TMDB movie genre ids with English and Arabic labels.
class GenreInfo {
  const GenreInfo(this.id, this.en, this.ar);

  final int id;
  final String en;
  final String ar;

  String label(bool isArabic) => isArabic ? ar : en;
}

const List<GenreInfo> kMovieGenres = [
  GenreInfo(28, 'Action', 'أكشن'),
  GenreInfo(12, 'Adventure', 'مغامرة'),
  GenreInfo(16, 'Animation', 'أنيميشن'),
  GenreInfo(35, 'Comedy', 'كوميدي'),
  GenreInfo(80, 'Crime', 'جريمة'),
  GenreInfo(99, 'Documentary', 'وثائقي'),
  GenreInfo(18, 'Drama', 'دراما'),
  GenreInfo(10751, 'Family', 'عائلي'),
  GenreInfo(14, 'Fantasy', 'فانتازيا'),
  GenreInfo(36, 'History', 'تاريخي'),
  GenreInfo(27, 'Horror', 'رعب'),
  GenreInfo(10402, 'Music', 'موسيقى'),
  GenreInfo(9648, 'Mystery', 'غموض'),
  GenreInfo(10749, 'Romance', 'رومانسي'),
  GenreInfo(878, 'Science Fiction', 'خيال علمي'),
  GenreInfo(53, 'Thriller', 'إثارة'),
  GenreInfo(10752, 'War', 'حرب'),
  GenreInfo(37, 'Western', 'غربي'),
];

const Map<int, GenreInfo> kGenresById = {
  28: GenreInfo(28, 'Action', 'أكشن'),
  12: GenreInfo(12, 'Adventure', 'مغامرة'),
  16: GenreInfo(16, 'Animation', 'أنيميشن'),
  35: GenreInfo(35, 'Comedy', 'كوميدي'),
  80: GenreInfo(80, 'Crime', 'جريمة'),
  99: GenreInfo(99, 'Documentary', 'وثائقي'),
  18: GenreInfo(18, 'Drama', 'دراما'),
  10751: GenreInfo(10751, 'Family', 'عائلي'),
  14: GenreInfo(14, 'Fantasy', 'فانتازيا'),
  36: GenreInfo(36, 'History', 'تاريخي'),
  27: GenreInfo(27, 'Horror', 'رعب'),
  10402: GenreInfo(10402, 'Music', 'موسيقى'),
  9648: GenreInfo(9648, 'Mystery', 'غموض'),
  10749: GenreInfo(10749, 'Romance', 'رومانسي'),
  878: GenreInfo(878, 'Science Fiction', 'خيال علمي'),
  10770: GenreInfo(10770, 'TV Movie', 'فيلم تلفزيوني'),
  53: GenreInfo(53, 'Thriller', 'إثارة'),
  10752: GenreInfo(10752, 'War', 'حرب'),
  37: GenreInfo(37, 'Western', 'غربي'),
};

String genreLabel(int id, bool isArabic) {
  final info = kGenresById[id];
  if (info != null) return info.label(isArabic);
  return isArabic ? 'غير معروف' : 'Unknown';
}
