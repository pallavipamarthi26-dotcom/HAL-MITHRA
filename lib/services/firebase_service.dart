import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import '../firebase_options.dart';

/// Handles safe Firebase initialization.
/// When Firebase credentials are still placeholders, the app stays in
/// clearly labelled Demo Mode instead of showing fake success messages.
class FirebaseService {
  FirebaseService._();

  static bool _isInitialized = false;
  static String _statusMessage = 'Firebase not configured yet (Demo Mode active)';

  static bool get isInitialized => _isInitialized;
  static String get statusMessage => _statusMessage;

  static Future<void> initialize() async {
    if (!DefaultFirebaseOptions.isConfigured) {
      _isInitialized = false;
      _statusMessage =
          'Firebase credentials are not configured yet. Running in Demo Mode.';
      return;
    }

    try {
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );
      _isInitialized = true;
      _statusMessage = 'Connected to Firebase project: '
          '${DefaultFirebaseOptions.currentPlatform.projectId}';
    } catch (e) {
      _isInitialized = false;
      _statusMessage = 'Firebase initialization failed: $e';
      debugPrint(_statusMessage);
    }
  }
}
