import 'package:flutter/material.dart';

import '../data/models/movie.dart';
import '../features/details/movie_details_screen.dart';
import '../features/details/trailer_screen.dart';
import '../features/person/person_screen.dart';

/// Shared navigation helpers so cards can open screens without every caller
/// wiring the same routes.
Future<void> openMovie(BuildContext context, Movie movie) {
  return Navigator.of(context).push(
    PageRouteBuilder(
      transitionDuration: const Duration(milliseconds: 320),
      reverseTransitionDuration: const Duration(milliseconds: 260),
      pageBuilder: (_, __, ___) => MovieDetailsScreen(movie: movie),
      transitionsBuilder: (context, animation, secondary, child) {
        final curved = CurvedAnimation(
          parent: animation,
          curve: Curves.easeOutCubic,
        );
        return FadeTransition(
          opacity: curved,
          child: SlideTransition(
            position: Tween(
              begin: const Offset(0, 0.03),
              end: Offset.zero,
            ).animate(curved),
            child: child,
          ),
        );
      },
    ),
  );
}

Future<void> openPerson(BuildContext context, int personId, String name) {
  return Navigator.of(context).push(
    MaterialPageRoute(
      builder: (_) => PersonScreen(personId: personId, name: name),
    ),
  );
}

Future<void> openTrailer(BuildContext context, String videoKey, String title) {
  return Navigator.of(context).push(
    MaterialPageRoute(
      fullscreenDialog: true,
      builder: (_) => TrailerScreen(videoKey: videoKey, title: title),
    ),
  );
}
