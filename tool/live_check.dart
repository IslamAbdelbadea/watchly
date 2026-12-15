// Live smoke test of the TMDB client and models, no Flutter needed:
//   dart run --define=TMDB_API_KEY=<key> tool/live_check.dart
import 'package:watchly/data/movie_repository.dart';

Future<void> main() async {
  final repo = MovieRepository();
  final trending = await repo.trending();
  print('trending: ${trending.length} films, first="${trending.first.title}" (${trending.first.year}) rating=${trending.first.voteAverage}');

  final nowPlaying = await repo.nowPlaying();
  print('now playing: ${nowPlaying.length}, newest first: ${nowPlaying.take(3).map((m) => m.releaseDate).join(", ")}');

  final topRated = await repo.topRated();
  print('top rated: ${topRated.length}, first="${topRated.first.title}" ${topRated.first.voteAverage}');

  final search = await repo.search('batman');
  print('search "batman": ${search.movies.length} films, ${search.people.length} people, first="${search.movies.first.title}"');

  final details = await repo.details(693134);
  print('details 693134: "${details.movie.title}" runtime=${details.runtime} cast=${details.cast.length} trailer=${details.trailer?.key} providers(stream=${details.providers.stream.length}, rent=${details.providers.rent.length}, buy=${details.providers.buy.length})');

  final person = await repo.person(1190668);
  print('person 1190668: "${person.name}" credits=${person.credits.length}');

  final arabic = MovieRepository()..isArabic = true;
  final arTrending = await arabic.trending();
  print('arabic trending: ${arTrending.length}, first="${arTrending.first.title}"');
}
