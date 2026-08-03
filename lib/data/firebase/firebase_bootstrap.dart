import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

import 'firebase_options.dart';

class FirebaseBootstrap {
  FirebaseBootstrap._();

  static bool ready = false;
  static String? initError;

  static Future<void> init() async {
    if (!DefaultFirebaseOptions.isConfigured) {
      ready = false;
      initError =
          'Firebase keys are still REPLACE_ME (or unsupported platform). '
          'Paste real config into lib/data/firebase/firebase_options.dart — using local storage.';
      debugPrint(initError);
      return;
    }

    try {
      await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

      final auth = FirebaseAuth.instance;
      if (auth.currentUser == null) {
        await auth.signInAnonymously();
      }

      ready = true;
      initError = null;
      debugPrint('Firebase ready — cloud sync enabled for ${auth.currentUser?.uid}.');
    } catch (e, st) {
      ready = false;
      initError = e.toString();
      debugPrint('Firebase init failed: $e\n$st');
    }
  }

  static Future<User?> ensureAnonymousUser() async {
    if (!ready) return null;
    final auth = FirebaseAuth.instance;
    final existing = auth.currentUser;
    if (existing != null) return existing;
    final credential = await auth.signInAnonymously();
    return credential.user;
  }
}
