# Watchly

A Flutter app for finding something to watch: browse TMDB by genre, search by title, and open a film for its trailer, cast, rating and where to watch it.
The chat assistant recommends films from a mood, genre or keyword, using a movie index bundled with the app.

## Features

- **Browse by genre** - the real TMDB genre list, with sort by popularity, newest, rating or title.
- **Home feed** - a featured carousel plus rows for in cinemas, trending, top rated, coming soon and popular.
- **Search** - films and people in one search, with a recent-searches list you can delete item by item or clear from settings.
- **Movie details** - poster, rating, runtime, synopsis, cast, similar films, and a trailer that plays inside the app.
- **Recommender chat** - ask for a genre, a mood, or a film you liked. Suggestions come from the bundled movie index and its similarity data, scored on the device.
- **Voice input** - dictate a chat message instead of typing it.
- **Email/password accounts** - sign up, sign in and reset a password with Firebase Auth.
- **Watchlist, history and favourites** - stored on the device and synced to the signed-in user's Firestore document.
- **Saved chat history** - conversations are stored per user in Firestore.
- **Local caching** - movie responses and images are cached with `flutter_cache_manager`.
- **Where to watch** - streaming, rent and buy providers for your region (TMDB/JustWatch), with a link to open them.
- **Cast pages** - tap an actor to see their filmography.
- **Arabic support** - the interface and the chat work in Arabic and English, with full right-to-left layout.
- **Theme and language** - dark and light themes plus a language switch in settings, both remembered between launches.

## Built with

- Flutter and Dart
- `flutter_bloc` for state management
- Firebase Auth and Cloud Firestore
- The TMDB API for movie data
- A bundled movie index and similarity table in `assets/model_ai/` for the recommender

## How to run

Requires Flutter 3.35 or newer (Dart 3.8).

```
flutter pub get
flutter run --dart-define=TMDB_API_KEY=your_key
```

A TMDB API key is required: browsing and search return no data without one. Get a key from themoviedb.org.
The key is passed at build time only and is never stored in the repository. To keep it out of your shell history, put it in an untracked `env.json` as `{"TMDB_API_KEY": "..."}` and run with `--dart-define-from-file=env.json`.

## Tests

`test/design_gallery_test.dart` renders the main screens against canned TMDB responses and writes the images in `test/goldens/`. Run it with a dummy key:

```
flutter test --update-goldens --dart-define=TMDB_API_KEY=test_key
```

## Preview

<img src="test/goldens/01_shell_home_dark_en.png" alt="Home" width="240"> <img src="test/goldens/07_details_dark_en.png" alt="Film details" width="240"> <img src="test/goldens/06_browse_dark_en.png" alt="Browse" width="240">

<img src="test/goldens/02_home_dark_ar.png" alt="Home in Arabic" width="240"> <img src="test/goldens/14_chat_dark_en.png" alt="Assistant" width="240"> <img src="test/goldens/03_home_light_en.png" alt="Light theme" width="240">

## About

Watchly began as my individual graduation project for the Artificial Intelligence specialization at the Arab Open University, Egypt; that original app lives at STREAMIX-Movie-App. This repository is the rebuilt app.
