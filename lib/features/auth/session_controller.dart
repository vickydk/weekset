import 'package:flutter/foundation.dart';

import '../client/domain/trainer_invite.dart';
import 'auth_api.dart';
import 'token_store.dart';
import '../../core/storage/local_store.dart';
import '../session_log/drafts.dart';
import '../../core/desk.dart';

enum Gate { loading, offline, welcome, locked, suspended, shell }

/// Decides welcome, locked, suspended, or a role shell from /v1/me.
class SessionController extends ChangeNotifier {
  SessionController({
    required this.api,
    required this.tokens,
    LocalStore? store,
  }) : store = store ?? MemoryLocalStore() {
    api.onExpired = _renew;
  }

  final AuthApi api;
  final TokenStore tokens;

  /// Drafts and choices on this phone.
  final LocalStore store;

  /// Stops alerts for this person. It runs while the session still works.
  Future<void> Function()? onSignOut;

  /// Stops alerts on this phone after the API ended the session.
  Future<void> Function()? onForgotten;

  /// A trainer's invite that waits for an account or for a yes.
  String? invite;

  void openInvite(String? token) {
    invite = token;
    notifyListeners();
  }

  Gate gate = Gate.loading;
  Profile? profile;
  String? _refresh;
  String? accessToken;
  Future<String?>? _renewing;

  Future<void> restore() async {
    if (gate != Gate.loading) {
      gate = Gate.loading;
      notifyListeners();
    }
    final stored = await tokens.read();
    if (stored == null) {
      gate = Gate.welcome;
      notifyListeners();
      return;
    }
    _refresh = stored.refresh;
    accessToken = stored.access;
    try {
      // An expired access token is renewed inside this call.
      _open(await api.me(stored.access));
    } on AuthException catch (err) {
      if (err.status != 401) return _offline();
      // The renewal was refused and already signed the person out, or it got
      // no answer and the session is kept.
      if (_refresh != null) _offline();
    } on Object {
      _offline();
    }
  }

  /// The API did not answer. The person stays signed in and can try again.
  void _offline() {
    gate = Gate.offline;
    notifyListeners();
  }

  /// Ends the session on this phone. The API already refused its tokens.
  Future<void> _forget() async {
    _refresh = null;
    accessToken = null;
    profile = null;
    selectedCenterId = null;
    selectedBranchId = null;
    await tokens.clear();
    gate = Gate.welcome;
    notifyListeners();
    // Unsent logs stay for the same person. Alerts must not.
    await _quietly(onForgotten);
  }

  static Future<void> _quietly(Future<void> Function()? job) async {
    try {
      await job?.call().timeout(const Duration(seconds: 5));
    } on Object {
      // Leaving never waits for a signal.
    }
  }

  /// Trades the refresh token for a new pair. A refresh token works once, and
  /// using it twice ends the session, so requests that expire together wait
  /// for the same renewal.
  Future<String?> _renew(String expired) {
    final current = accessToken;
    if (current != null && current != expired) return Future.value(current);
    return _renewing ??= _trade().whenComplete(() => _renewing = null);
  }

  Future<String?> _trade() async {
    final refresh = _refresh;
    if (refresh == null) return null;
    try {
      final session = await api.refresh(refresh);
      // The person signed out while the request was on its way.
      if (_refresh != refresh) return null;
      await _keep(session);
      profile = session.profile;
      return session.accessToken;
    } on AuthException catch (err) {
      if (err.status == 401 && _refresh == refresh) await _forget();
      return null;
    }
  }

  Future<void> register({
    required String email,
    required String password,
    required String displayName,
    required String accountType,
  }) async {
    final session = await api.register(
      email: email,
      password: password,
      displayName: displayName,
      accountType: accountType,
    );
    await _keep(session);
    _open(session.profile);
  }

  Future<void> login({required String email, required String password}) async {
    await adopt(await api.login(email: email, password: password));
  }

  /// Ends the session here first. Drafts of this person go with it.
  Future<void> signOut() async {
    final refresh = _refresh;
    await _quietly(onSignOut);
    await dropDrafts(store);
    await tokens.clear();
    _refresh = null;
    accessToken = null;
    profile = null;
    selectedCenterId = null;
    selectedBranchId = null;
    gate = Gate.welcome;
    notifyListeners();
    if (refresh != null) await _quietly(() => api.logout(refresh));
  }

  /// A new password ends every session, so this phone logs in again.
  Future<void> changePassword(String current, String next) async {
    final email = profile?.email ?? '';
    await api.call(
      'POST',
      '/v1/me/password',
      accessToken: accessToken ?? '',
      body: {'current_password': current, 'new_password': next},
    );
    await _keep(await api.login(email: email, password: next));
  }

  /// Reads the name and the memberships again.
  Future<void> reload() async => _open(await api.me(accessToken ?? ''));

  Future<void> adopt(AuthSession session) async {
    await _keep(session);
    _open(session.profile);
  }

  String? selectedCenterId;
  String? selectedBranchId;

  void selectCenter(String id) {
    selectedCenterId = id;
    notifyListeners();
  }

  /// The center header for a request. One active membership is used until the
  /// person picks another.
  String? get centerHeader {
    final current = profile;
    if (current == null) return null;
    final selected = selectedCenterId;
    if (selected != null) {
      for (final row in current.memberships) {
        if (row.fitnessCenterId == selected && row.status == 'active') {
          return row.fitnessCenterId;
        }
      }
    }
    return current.activeMembership?.fitnessCenterId;
  }

  void selectBranch(String id) {
    selectedBranchId = id;
    notifyListeners();
  }

  /// Joins a center with the code a manager gave.
  Future<void> acceptCode(String code) async {
    await api.acceptInvite(code);
    await reload();
    if (gate != Gate.shell) {
      throw const AuthException(
        'invite is not valid',
        status: 400,
        code: 'invite_invalid',
      );
    }
  }

  /// Connects this client to the trainer. Throws an [AuthException] when the
  /// API refuses the invite.
  Future<void> joinTrainer(TrainerInvite from) async {
    await api.acceptTrainerInvite(
      accessToken: accessToken ?? '',
      token: from.token,
    );
    invite = null;
    final next = await api.me(accessToken ?? '');
    for (final row in next.memberships) {
      if (row.centerName == from.workplaceName) {
        selectedCenterId = row.fitnessCenterId;
        await store.write(trainerKey(row.fitnessCenterId), from.trainerName);
      }
    }
    _open(next);
  }

  Future<void> _keep(AuthSession session) async {
    _refresh = session.refreshToken;
    accessToken = session.accessToken;
    await tokens.write(
      StoredTokens(access: session.accessToken, refresh: session.refreshToken),
    );
  }

  void _open(Profile next) {
    profile = next;
    if (!next.hasActiveMembership && next.onlySuspended) {
      gate = Gate.suspended;
    } else if (!next.hasActiveMembership) {
      gate = Gate.locked;
    } else {
      gate = Gate.shell;
    }
    notifyListeners();
  }
}
