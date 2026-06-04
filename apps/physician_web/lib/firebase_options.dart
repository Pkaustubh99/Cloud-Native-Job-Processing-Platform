// Run `flutterfire configure` from each app directory to replace this file.
import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart' show kIsWeb;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (!kIsWeb) {
      throw UnsupportedError('Physician dashboard is web-only.');
    }
    return web;
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyBiQyW2_zuIjsVWtXrUltvXPVeGJY2qNHQ',
    appId: '1:730609765700:web:40dc59b6bc143450d6db11',
    messagingSenderId: '730609765700',
    projectId: 'kiosk-d6c2d',
    authDomain: 'kiosk-d6c2d.firebaseapp.com',
    storageBucket: 'kiosk-d6c2d.firebasestorage.app',
    measurementId: 'G-ZCR4X3WGZ6',
  );

}