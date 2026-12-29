import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

/// Firebase configuration placeholder for HALA-MITRA.
///
/// Replace these placeholder values by running:
///   dart pub global activate flutterfire_cli
///   flutterfire configure
///
/// OR copy your Web App config from Firebase Console -> Project Settings.
/// While placeholders remain, the app automatically runs in clearly labelled
/// Demo Mode instead of crashing.
class DefaultFirebaseOptions {
  static const String _placeholder = 'YOUR_FIREBASE_API_KEY';

  /// Returns true only after real Firebase values have been added.
  static bool get isConfigured {
    final key = currentPlatform.apiKey;
    return key.isNotEmpty &&
        key != _placeholder &&
        !key.startsWith('YOUR_');
  }

  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      return web;
    }
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      default:
        return web;
    }
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyAIWYTRBv8b0WYwh4YP2JzocwoOUPDgF9Y',
    appId: '1:460811822474:web:89c40bb17d7e9129251473',
    messagingSenderId: '460811822474',
    projectId: 'hala-mitra',
    authDomain: 'hala-mitra.firebaseapp.com',
    storageBucket: 'hala-mitra.firebasestorage.app',
    measurementId: 'G-8VFXVNQ7L4',
  );
  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'YOUR_ANDROID_API_KEY',
    appId: 'YOUR_ANDROID_APP_ID',
    messagingSenderId: 'YOUR_MESSAGING_SENDER_ID',
    projectId: 'YOUR_FIREBASE_PROJECT_ID',
    storageBucket: 'YOUR_PROJECT_ID.firebasestorage.app',
  );
}
