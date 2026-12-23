import 'dart:io';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';

/// The Firebase project of this build. People sign in with it, and it sends the
/// alerts. The values come from `--dart-define`. None of them is a secret.
abstract final class FirebaseSettings {
  static const _apiKey = String.fromEnvironment('FIREBASE_API_KEY');
  static const _sender = String.fromEnvironment('FIREBASE_SENDER_ID');
  static const _project = String.fromEnvironment('FIREBASE_PROJECT_ID');
  static const _android = String.fromEnvironment('FIREBASE_ANDROID_APP_ID');
  static const _ios = String.fromEnvironment('FIREBASE_IOS_APP_ID');

  /// `localhost:9099` signs in with the Firebase emulator, without a project.
  static const emulator = String.fromEnvironment('FIREBASE_AUTH_EMULATOR');

  static const googleIosClientId = String.fromEnvironment(
    'GOOGLE_IOS_CLIENT_ID',
  );
  static const googleServerClientId = String.fromEnvironment(
    'GOOGLE_SERVER_CLIENT_ID',
  );
  static const appleSignIn = bool.fromEnvironment('APPLE_SIGN_IN');

  /// Why this build must not start, or null.
  static String? problem({required bool strict}) => problemWith(
    values: const {
      'FIREBASE_API_KEY': _apiKey,
      'FIREBASE_SENDER_ID': _sender,
      'FIREBASE_PROJECT_ID': _project,
    },
    appId: Platform.isIOS
        ? const MapEntry('FIREBASE_IOS_APP_ID', _ios)
        : const MapEntry('FIREBASE_ANDROID_APP_ID', _android),
    emulator: emulator,
    strict: strict,
  );

  static String? problemWith({
    required Map<String, String> values,
    required MapEntry<String, String> appId,
    required String emulator,
    required bool strict,
  }) {
    if (emulator.isNotEmpty) {
      return strict
          ? 'FIREBASE_AUTH_EMULATOR works only in a development build.'
          : null;
    }
    final missing = [
      for (final MapEntry(:key, :value) in [...values.entries, appId])
        if (value.isEmpty) key,
    ];
    return missing.isEmpty
        ? null
        : 'Nobody can sign in with this build. It has no '
              '${missing.join(', ')}. README.md says where to find them.';
  }

  static Future<void> start() async {
    await Firebase.initializeApp(options: _options);
    if (emulator.isEmpty) return;
    final [host, port] = emulator.split(':');
    await FirebaseAuth.instance.useAuthEmulator(host, int.parse(port));
  }

  static FirebaseOptions get _options {
    const bundle = 'com.weekset.weekset';
    if (emulator.isNotEmpty) {
      // The phone checks only that these look right.
      return FirebaseOptions(
        apiKey: 'AIzaSy${'0' * 33}',
        appId:
            '1:1234567890:${Platform.isIOS ? 'ios' : 'android'}:0123456789abcdef',
        messagingSenderId: '1234567890',
        projectId: 'demo-weekset',
        iosBundleId: bundle,
      );
    }
    return FirebaseOptions(
      apiKey: _apiKey,
      appId: Platform.isIOS ? _ios : _android,
      messagingSenderId: _sender,
      projectId: _project,
      iosBundleId: bundle,
    );
  }
}
