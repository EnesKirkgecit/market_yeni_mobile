import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart'
    show TargetPlatform, defaultTargetPlatform, kIsWeb;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      return web;
    }

    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      case TargetPlatform.iOS:
      case TargetPlatform.linux:
      case TargetPlatform.macOS:
      case TargetPlatform.windows:
        return web;
      case TargetPlatform.fuchsia:
        throw UnsupportedError('Fuchsia icin Firebase secenegi tanimli degil.');
    }
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyDWUIkFVdnkrTvuDkABNgR0qXq7m4aJeBc',
    appId: '1:69608081124:web:4d35e1f8151155819fcef1',
    messagingSenderId: '69608081124',
    projectId: 'marketyeni-d7ee2',
    authDomain: 'marketyeni-d7ee2.firebaseapp.com',
    storageBucket: 'marketyeni-d7ee2.firebasestorage.app',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyAQE6HTxfIFnxImoG6Knu-2KSMbPZqi25c',
    appId: '1:69608081124:android:0ff47e4eea5a17b19fcef1',
    messagingSenderId: '69608081124',
    projectId: 'marketyeni-d7ee2',
    storageBucket: 'marketyeni-d7ee2.firebasestorage.app',
  );
}
