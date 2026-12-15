// Firebase configuration for the Watchly project (watchly-49a88).
//
// Matches the two apps registered in that project:
//   Android  com.watchly.app
//   iOS      com.watchly.app
//
// Regenerate with `flutterfire configure --project watchly-49a88` if the
// Firebase apps change. The API keys here are client identifiers, not secrets;
// they ship inside the built app either way.
// ignore_for_file: type=lint
import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      throw UnsupportedError(
        'Watchly is not configured for the web. Add a web app in the Firebase '
        'console and run `flutterfire configure` to enable it.',
      );
    }
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      case TargetPlatform.iOS:
        return ios;
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions are not supported for this platform.',
        );
    }
  }

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyCc-itYXqwmWEWuusLcLR8YuJvr6Z1pr4o',
    appId: '1:64626438823:android:9ef1517f4e41c4b5aaa182',
    messagingSenderId: '64626438823',
    projectId: 'watchly-49a88',
    storageBucket: 'watchly-49a88.firebasestorage.app',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyBP06sNFynt94Do8ANAfc90rq_8haRKYqI',
    appId: '1:64626438823:ios:b11f0d154bcee773aaa182',
    messagingSenderId: '64626438823',
    projectId: 'watchly-49a88',
    storageBucket: 'watchly-49a88.firebasestorage.app',
    iosBundleId: 'com.watchly.app',
  );
}
