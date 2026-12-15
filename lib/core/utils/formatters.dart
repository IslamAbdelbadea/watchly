/// Small formatting helpers used across the UI.
class Fmt {
  const Fmt._();

  static String runtime(int? minutes, bool isArabic) {
    if (minutes == null || minutes <= 0) return '';
    final h = minutes ~/ 60;
    final m = minutes % 60;
    if (isArabic) {
      if (h == 0) return '$m د';
      if (m == 0) return '$h س';
      return '$h س $m د';
    }
    if (h == 0) return '${m}m';
    if (m == 0) return '${h}h';
    return '${h}h ${m}m';
  }

  static String year(String? date) {
    if (date == null || date.isEmpty) return '';
    return date.length >= 4 ? date.substring(0, 4) : date;
  }

  static String rating(double value) =>
      value <= 0 ? '—' : value.toStringAsFixed(1);

  static String compactNumber(int value) {
    if (value >= 1000000) return '${(value / 1000000).toStringAsFixed(1)}M';
    if (value >= 1000) return '${(value / 1000).toStringAsFixed(1)}K';
    return '$value';
  }

  static String money(int? value) {
    if (value == null || value <= 0) return '—';
    if (value >= 1000000000)
      return '\$${(value / 1000000000).toStringAsFixed(1)}B';
    if (value >= 1000000) return '\$${(value / 1000000).toStringAsFixed(1)}M';
    if (value >= 1000) return '\$${(value / 1000).toStringAsFixed(0)}K';
    return '\$$value';
  }

  /// "2 January 2024" style release date, locale aware enough for two languages.
  static String releaseDate(String? date, bool isArabic) {
    if (date == null || date.isEmpty) return '';
    final parsed = DateTime.tryParse(date);
    if (parsed == null) return date;
    if (isArabic) return '${parsed.day}/${parsed.month}/${parsed.year}';
    const months = [
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December',
    ];
    return '${parsed.day} ${months[parsed.month - 1]} ${parsed.year}';
  }
}
