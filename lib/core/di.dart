import '../data/movie_repository.dart';
import '../data/local/settings_controller.dart';

/// Single repository instance shared by every screen. Screens accept an
/// optional repository so tests can inject fixtures.
final MovieRepository appRepository = MovieRepository();

void configureRepositoryFromSettings() {
  final settings = SettingsController.instance;
  appRepository
    ..isArabic = settings.isArabic
    ..region = settings.region;
}
