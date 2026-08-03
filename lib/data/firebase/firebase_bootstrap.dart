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
      initError = 'Firebase not configured — using local storage.';
      debugPrint(initError);
      return;
    }

    try {
      await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
      ready = true;
      initError = null;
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
