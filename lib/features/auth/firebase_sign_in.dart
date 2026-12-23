import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';

import '../../core/firebase/firebase_settings.dart';
import 'auth_api.dart';
import 'sign_in.dart';

/// Firebase keeps the passwords, and the session on this phone.
class FirebaseSignIn implements SignIn {
  FirebaseSignIn({FirebaseAuth? auth, GoogleSignIn? google})
    : _auth = auth ?? FirebaseAuth.instance,
      _google = google ?? GoogleSignIn.instance;

  final FirebaseAuth _auth;
  final GoogleSignIn _google;
  Future<void>? _googleReady;

  static bool get _isIos => defaultTargetPlatform == TargetPlatform.iOS;

  @override
  bool get hasGoogle =>
      FirebaseSettings.googleServerClientId.isNotEmpty &&
      (!_isIos || FirebaseSettings.googleIosClientId.isNotEmpty);

  // Apple asks for its own button wherever another company has one.
  @override
  bool get hasApple => _isIos && FirebaseSettings.appleSignIn;

  @override
  SignedInPerson? get current => _person(_auth.currentUser);

  @override
  Future<SignedInPerson?> restore() async =>
      _person(await _auth.authStateChanges().first);

  @override
  Future<bool> google() => _window(() async {
    await (_googleReady ??= _google.initialize(
      clientId: _isIos ? FirebaseSettings.googleIosClientId : null,
      serverClientId: FirebaseSettings.googleServerClientId,
    ));
    final account = await _google.authenticate();
    final idToken = account.authentication.idToken;
    if (idToken == null) {
      throw const AuthException(
        'Google sent no ID token',
        status: 400,
        code: 'sign_in_failed',
      );
    }
    await _auth.signInWithCredential(
      GoogleAuthProvider.credential(idToken: idToken),
    );
  });

  @override
  Future<bool> apple() => _window(
    () => _auth.signInWithProvider(
      AppleAuthProvider()
        ..addScope('email')
        ..addScope('name'),
    ),
  );

  @override
  Future<void> email(String email, String password) => _try(
    () => _auth.signInWithEmailAndPassword(email: email, password: password),
  );

  @override
  Future<void> register(String email, String password) => _try(
    () =>
        _auth.createUserWithEmailAndPassword(email: email, password: password),
  );

  @override
  Future<void> changePassword(String current, String next) => _try(() async {
    final user = _auth.currentUser;
    if (user == null) throw const AuthException('signed out', status: 401);
    await user.reauthenticateWithCredential(
      EmailAuthProvider.credential(email: user.email ?? '', password: current),
    );
    await user.updatePassword(next);
  });

  @override
  Future<void> sendReset(String email, String language) => _try(() async {
    await _auth.setLanguageCode(language);
    try {
      await _auth.sendPasswordResetEmail(email: email);
    } on FirebaseAuthException catch (err) {
      // Nobody learns here who has an account.
      if (err.code != 'user-not-found') rethrow;
    }
  });

  @override
  Future<void> signOut() async {
    try {
      // The next person on this phone chooses their own Google account.
      if (_googleReady != null) await _google.signOut();
    } on Object {
      // Leaving Weekset does not depend on Google.
    }
    await _auth.signOut();
  }

  @override
  Future<String?> token({bool fresh = false}) async {
    try {
      return await _auth.currentUser?.getIdToken(fresh);
    } on FirebaseAuthException catch (err) {
      if (_ended.contains(err.code)) return null;
      throw _failure(err);
    }
  }

  /// Firebase closed the session: a new password, or a deleted account.
  static const _ended = {
    'user-token-expired',
    'user-token-revoked',
    'invalid-user-token',
    'user-disabled',
    'user-not-found',
  };

  SignedInPerson? _person(User? user) => user == null
      ? null
      : SignedInPerson(
          id: user.uid,
          email: (user.email ?? '').toLowerCase(),
          name: user.displayName ?? '',
          hasPassword: user.providerData.any(
            (row) => row.providerId == 'password',
          ),
        );

  /// Runs Google's or Apple's own window.
  Future<bool> _window(Future<void> Function() job) async {
    try {
      await _try(job);
      return true;
    } on _Closed {
      return false;
    }
  }

  Future<void> _try(Future<void> Function() job) async {
    try {
      await job();
    } on GoogleSignInException catch (err) {
      if (err.code == GoogleSignInExceptionCode.canceled) throw const _Closed();
      throw AuthException(err.code.name, status: 400, code: 'sign_in_failed');
    } on FirebaseAuthException catch (err) {
      throw _failure(err);
    }
  }

  static Exception _failure(FirebaseAuthException err) => switch (err.code) {
    'network-request-failed' => const AuthException('no connection'),
    'canceled' ||
    'cancelled' ||
    'web-context-canceled' ||
    'web-context-cancelled' => const _Closed(),
    'invalid-credential' ||
    'invalid-login-credentials' ||
    'wrong-password' ||
    'user-not-found' => const AuthException(
      'wrong password',
      status: 400,
      code: 'wrong_password',
    ),
    'email-already-in-use' => const AuthException(
      'email in use',
      status: 409,
      code: 'email_in_use',
    ),
    'account-exists-with-different-credential' => const AuthException(
      'another sign-in',
      status: 409,
      code: 'other_sign_in',
    ),
    'invalid-email' => const AuthException(
      'email',
      status: 400,
      code: 'invalid_email',
    ),
    'weak-password' ||
    'password-does-not-meet-requirements' => const AuthException(
      'password',
      status: 400,
      code: 'weak_password',
    ),
    'too-many-requests' => const AuthException(
      'too many',
      status: 429,
      code: 'rate_limited',
    ),
    'user-disabled' => const AuthException('disabled', status: 403),
    // The code names the cause for a developer. It holds nothing personal.
    final code => AuthException(code, status: 400, code: 'sign_in_failed'),
  };
}

/// The person closed the window. That is no error.
class _Closed implements Exception {
  const _Closed();
}
