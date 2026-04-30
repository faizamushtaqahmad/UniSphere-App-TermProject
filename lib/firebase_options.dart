import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) return web;
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      case TargetPlatform.iOS:
        return ios;
      case TargetPlatform.windows:
        return web; // windows uses web config
      default:
        return android;
    }
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyCwf-VESz529npiYZOh_5UVD9CCk6vbaH0',
    appId: '1:75504775599:web:d3b04b320d7b166d717f5a',
    messagingSenderId: '75504775599',
    projectId: 'unisphere-8418a',
    authDomain: 'unisphere-8418a.firebaseapp.com',
    storageBucket: 'unisphere-8418a.firebasestorage.app',
    measurementId: 'G-M9T5Q7R7TQ',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyCC28Fw78gKnbKf3LBSSX16l6tUsyYgJvE',
    appId: '1:75504775599:android:4351ae2098b717ab717f5a',
    messagingSenderId: '75504775599',
    projectId: 'unisphere-8418a',
    storageBucket: 'unisphere-8418a.firebasestorage.app',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyCwf-VESz529npiYZOh_5UVD9CCk6vbaH0',
    appId: '1:75504775599:web:d3b04b320d7b166d717f5a',
    messagingSenderId: '75504775599',
    projectId: 'unisphere-8418a',
    storageBucket: 'unisphere-8418a.firebasestorage.app',
    iosBundleId: 'com.example.unisphereFlutter',
  );
}
