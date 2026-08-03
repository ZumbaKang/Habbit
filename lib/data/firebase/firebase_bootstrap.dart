import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

import '../../firebase_options.dart';

class FirebaseBootstrap {
  FirebaseBootstrap._();

  static bool ready = false;
  static String? initError;
  static String? projectId;

  static bool get hasRealConfig {
    try {
      final options = DefaultFirebaseOptions.currentPlatform;
      projectId = options.projectId;
      return !_isPlaceholder(options);
    } catch (e) {
      initError = e.toString();
      return false;
    }
  }

  static bool _isPlaceholder(FirebaseOptions options) {
    bool bad(String? value) =>
        value == null || value.isEmpty || value.contains('REPLACE_ME');
    return bad(options.apiKey) ||
        bad(options.appId) ||
        bad(options.projectId) ||
        bad(options.messagingSenderId);
  }

  static Future<void> init() async {
    debugPrint('══════════════════════════════════════');
    debugPrint('HABBIT FIREBASE CHECK');
    try {
      final probe = DefaultFirebaseOptions.currentPlatform;
      debugPrint('projectId: ${probe.projectId}');
      debugPrint('appId: ${probe.appId}');
      debugPrint('hasRealConfig: ${!_isPlaceholder(probe)}');
    } catch (e) {
      debugPrint('Could not read firebase_options.dart: $e');
    }
    debugPrint('══════════════════════════════════════');

    if (!hasRealConfig) {
      ready = false;
      initError ??=
          'No real Firebase keys found in lib/firebase_options.dart. '
          'Run `flutterfire configure` or paste your Web app config there. Using local storage.';
      debugPrint('HABBIT: $initError');
      return;
    }

    try {
      final options = DefaultFirebaseOptions.currentPlatform;
      projectId = options.projectId;
      await Firebase.initializeApp(options: options);

      final auth = FirebaseAuth.instance;
      if (auth.currentUser == null) {
        await auth.signInAnonymously();
      }

      ready = true;
      initError = null;
      debugPrint(
        'HABBIT: Firebase READY project=$projectId uid=${auth.currentUser?.uid}',
      );
    } catch (e, st) {
      ready = false;
      initError = e.toString();
      debugPrint('HABBIT: Firebase FAILED: $e\n$st');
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
