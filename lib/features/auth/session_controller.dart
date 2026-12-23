import 'package:flutter/foundation.dart';

import '../client/domain/trainer_invite.dart';
import 'auth_api.dart';
import 'sign_in.dart';
import '../../core/storage/local_store.dart';
import '../session_log/drafts.dart';
import '../../core/desk.dart';

/// [newcomer] is signed in and has not chosen a role yet.
enum Gate { loading, offline, welcome, newcomer, locked, suspended, shell }

/// A new account with an email and a password.
typedef EmailAccount = ({String email, String password});

/// Decides welcome, locked, suspended, or a role shell from the account.
class SessionController extends ChangeNotifier {
  SessionController({
    required this.api,
    required this.signIn,
    LocalStore? store,
  }) : store = store ?? MemoryLocalStore() {
    api
      ..idToken = signIn.token
      ..onEnded = _forget;
  }

  final AuthApi api;
  final SignIn signIn;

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

  /// Somebody who signed in and only needs a role and a name.
  SignedInPerson? get newcomer =>
      gate == Gate.newcomer ? signIn.current : null;

  Future<void> restore() async {
    if (gate != Gate.loading) {
      gate = Gate.loading;
      notifyListeners();
    }
    try {
      if (await signIn.restore() == null) {
        gate = Gate.welcome;
        notifyListeners();
        return;
      }
      await _enter();
    } on AuthException catch (err) {
      // A refused sign-in already went back to the first page.
      if (err.status != 401) _offline();
    } on Object {
      _offline();
    }
  }

  /// The API did not answer. The person stays signed in and can try again.
  void _offline() {
    gate = Gate.offline;
    notifyListeners();
  }

  /// Opens the account of the signed-in person, or asks a new one for a role.
  Future<void> _enter() async {
    try {
      _open(await api.login());
    } on AuthException catch (err) {
      if (err.code != 'no_account') rethrow;
      profile = null;
      gate = Gate.newcomer;
      notifyListeners();
    }
  }

  /// Ends the session on this phone. The API already refused it.
  Future<void> _forget() async {
    if (gate == Gate.welcome && signIn.current == null) return;
    await _leave();
    // Unsent logs stay for the same person. Alerts must not.
    await _quietly(onForgotten);
  }

  Future<void> _leave() async {
    await signIn.signOut();
    profile = null;
    selectedCenterId = null;
    selectedBranchId = null;
    gate = Gate.welcome;
    notifyListeners();
  }

  static Future<void> _quietly(Future<void> Function()? job) async {
    try {
      await job?.call().timeout(const Duration(seconds: 5));
    } on Object {
      // Leaving never waits for a signal.
    }
  }

  Future<void> login({required String email, required String password}) async {
    await signIn.email(email, password);
    await _enter();
  }

  Future<void> continueWithGoogle() async {
    if (await signIn.google()) await _enter();
  }

  Future<void> continueWithApple() async {
    if (await signIn.apple()) await _enter();
  }

  Future<void> register({
    required String displayName,
    required String accountType,
    EmailAccount? account,
  }) => _create(
    account,
    () => api.signup(displayName: displayName, accountType: accountType),
  );

  Future<void> openWorkspace({
    required String displayName,
    required String workplaceName,
    required String timezone,
    EmailAccount? account,
  }) => _create(
    account,
    () => api.openWorkspace(
      displayName: displayName,
      workplaceName: workplaceName,
      timezone: timezone,
    ),
  );

  Future<void> openCenter({
    required String displayName,
    required String centerName,
    required String branchName,
    required String timezone,
    EmailAccount? account,
  }) => _create(
    account,
    () => api.openCenter(
      displayName: displayName,
      centerName: centerName,
      branchName: branchName,
      timezone: timezone,
    ),
  );

  /// An account has two halves: the sign-in, and the role in Weekset. When the
  /// second one fails, the next try finds the first and goes on from there.
  Future<void> _create(
    EmailAccount? account,
    Future<Profile> Function() job,
  ) async {
    if (account != null) {
      final now = signIn.current;
      final same = now != null && now.email == account.email.toLowerCase();
      if (!same) {
        if (now != null) await signIn.signOut();
        await signIn.register(account.email, account.password);
      }
    }
    try {
      _open(await job());
    } on AuthException catch (err) {
      // The first try arrived, and only its answer was lost.
      if (err.code != 'already_registered') rethrow;
      _open(await api.login());
    }
  }

  /// Ends the session here. Drafts of this person go with it.
  Future<void> signOut() async {
    await _quietly(onSignOut);
    await dropDrafts(store);
    await _leave();
  }

  /// Other phones have to log in again. This one stays signed in.
  Future<void> changePassword(String current, String next) =>
      signIn.changePassword(current, next);

  /// Reads the name and the memberships again.
  Future<void> reload() async => _open(await api.me());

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
    await api.acceptTrainerInvite(from.token);
    invite = null;
    final next = await api.me();
    for (final row in next.memberships) {
      if (row.centerName == from.workplaceName) {
        selectedCenterId = row.fitnessCenterId;
        await store.write(trainerKey(row.fitnessCenterId), from.trainerName);
      }
    }
    _open(next);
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
