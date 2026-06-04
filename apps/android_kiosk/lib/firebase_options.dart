// Run `flutterfire configure` from apps/android_kiosk to replace this file.
import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, TargetPlatform;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      default:
        throw UnsupportedError('Android kiosk targets Android only.');
    }
  }

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyAR3Q4zcqjky2Iu_6pR67BfhA9RWeJlnio',
    appId: '1:730609765700:android:1329e6da65189c5bd6db11',
    messagingSenderId: '730609765700',
    projectId: 'kiosk-d6c2d',
    storageBucket: 'kiosk-d6c2d.firebasestorage.app',
  );

}