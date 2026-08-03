// Fill this via FlutterFire (`flutterfire configure`) or paste values from
// Firebase Console → Project settings → Your apps.
// Until real values replace REPLACE_ME, the app stays in local-only mode.
import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

class DefaultFirebaseOptions {
  /// True only when real Firebase config is present (not REPLACE_ME placeholders).
  static bool get isConfigured {
    final options = _optionsForCurrentPlatformOrNull();
    if (options == null) return false;
    return !_isPlaceholder(options);
  }

  static bool _isPlaceholder(FirebaseOptions options) {
    return options.apiKey.contains('REPLACE_ME') ||
        options.appId.contains('REPLACE_ME') ||
        options.projectId.contains('REPLACE_ME') ||
        options.messagingSenderId.contains('REPLACE_ME');
  }

  static FirebaseOptions? _optionsForCurrentPlatformOrNull() {
    if (kIsWeb) return web;
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      case TargetPlatform.iOS:
        return ios;
      case TargetPlatform.macOS:
        return macos;
      default:
        // Linux desktop demos have no Firebase target in this MVP.
        return null;
    }
  }

  static FirebaseOptions get currentPlatform {
    final options = _optionsForCurrentPlatformOrNull();
    if (options == null) {
      throw UnsupportedError(
        'DefaultFirebaseOptions are not supported for this platform.',
      );
    }
    return options;
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'REPLACE_ME',
    appId: 'REPLACE_ME',
    messagingSenderId: 'REPLACE_ME',
    projectId: 'REPLACE_ME',
    authDomain: 'REPLACE_ME.firebaseapp.com',
    storageBucket: 'REPLACE_ME.appspot.com',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'REPLACE_ME',
    appId: '1:REPLACE_ME:android:REPLACE_ME',
    messagingSenderId: 'REPLACE_ME',
    projectId: 'REPLACE_ME',
    storageBucket: 'REPLACE_ME.appspot.com',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'REPLACE_ME',
    appId: '1:REPLACE_ME:ios:REPLACE_ME',
    messagingSenderId: 'REPLACE_ME',
    projectId: 'REPLACE_ME',
    storageBucket: 'REPLACE_ME.appspot.com',
    iosBundleId: 'com.habbit.habbit',
  );

  // Optional: same as web/ios values if you later enable macOS.
  static const FirebaseOptions macos = FirebaseOptions(
    apiKey: 'REPLACE_ME',
    appId: '1:REPLACE_ME:ios:REPLACE_ME',
    messagingSenderId: 'REPLACE_ME',
    projectId: 'REPLACE_ME',
    storageBucket: 'REPLACE_ME.appspot.com',
    iosBundleId: 'com.habbit.habbit',
  );
}
