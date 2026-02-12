import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart' show kIsWeb;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      return web;
    }
    throw UnsupportedError('This platform is not supported.');
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: "AIzaSyDC_COP5p9hDPSf0TRXVmoWN0Nt30pVhPA",
    authDomain: "project2-d6ecb.firebaseapp.com",
    projectId: "project2-d6ecb",
    storageBucket: "project2-d6ecb.firebasestorage.app",
    messagingSenderId: "203164760078",
    appId: "1:203164760078:web:821d448e166808b5f2645f",
  );
}
