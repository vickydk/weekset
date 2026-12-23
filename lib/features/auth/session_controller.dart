import 'package:flutter/foundation.dart';

import 'auth_api.dart';
import 'token_store.dart';

enum Gate { loading, offline, welcome, locked, suspended, shell }

/// Decides welcome, locked, suspended, or a role shell from /v1/me.
class SessionController extends ChangeNotifier {
  SessionController({required this.api, required this.tokens}) {
    api.onExpired = _renew;
  }

  final AuthApi api;
  final TokenStore tokens;

  Gate gate = Gate.loading;
  Profile? profile;
  String? error;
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
    await tokens.clear();
    gate = Gate.welcome;
    notifyListeners();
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
    error = null;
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
    error = null;
    try {
      final session = await api.login(email: email, password: password);
      await _keep(session);
      _open(session.profile);
    } on AuthException catch (err) {
      error = err.message;
      notifyListeners();
      rethrow;
    }
  }

  Future<void> signOut() async {
    final refresh = _refresh;
    await tokens.clear();
    _refresh = null;
    accessToken = null;
    profile = null;
    gate = Gate.welcome;
    notifyListeners();
    if (refresh != null) {
      try {
        await api.logout(refresh);
      } on AuthException {
        // Local sign-out already happened.
      }
    }
  }

  Future<void> adopt(AuthSession session) async {
    error = null;
    await _keep(session);
    _open(session.profile);
  }

  String? inviteCode;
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

  Future<void> inviteManager(String email, List<String> branchIds) async {
    final access = accessToken;
    if (access == null) return;
    inviteCode = await api.inviteManager(
      accessToken: access,
      email: email,
      branchIds: branchIds,
    );
    notifyListeners();
  }

  /// Returns the error to show, or null when the code opened a center.
  Future<String?> acceptCode(String code) async {
    final access = accessToken;
    if (access == null) return 'invite is not valid';
    try {
      await api.acceptInvite(code);
      profile = await api.me(access);
    } on AuthException catch (err) {
      return err.message;
    }
    _open(profile!);
    if (gate != Gate.shell) return 'invite is not valid';
    return null;
  }

  /// Connects this client to the PT. Throws an [AuthException] when the API
  /// refuses the invite.
  Future<void> joinTrainer(String token) async {
    await api.acceptTrainerInvite(accessToken: accessToken ?? '', token: token);
    _open(await api.me(accessToken ?? ''));
  }

  Future<void> addBranch(String name) async {
    final access = accessToken;
    if (access == null) return;
    await api.addBranch(accessToken: access, name: name);
    profile = await api.me(access);
    _open(profile!);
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
