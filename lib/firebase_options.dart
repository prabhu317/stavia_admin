import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show TargetPlatform, defaultTargetPlatform, kIsWeb;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      return android;
    }
    throw UnsupportedError(
      'Push notifications are only set up for Android in the admin app.',
    );
  }

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyAOegWep4qthIa1C0XyXJxYPQ_h9LepRVw',
    appId: '1:265920659445:android:a25ddd69b47c595547eabc',
    messagingSenderId: '265920659445',
    projectId: 'stavia-living',
    storageBucket: 'stavia-living.firebasestorage.app',
  );
}
