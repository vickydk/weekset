import 'package:flutter/foundation.dart';

import '../features/auth/auth_api.dart';
import '../features/reminders/reminders.dart';
import 'network/backend.dart';
import 'storage/app_settings.dart';
import 'storage/local_store.dart';

/// What every signed-in page works with.
class Desk {
  Desk({
    required this.api,
    required this.store,
    required this.settings,
    required this.person,
    required this.membership,
    this.reminders = const NoReminders(),
    this.account = const AccountActions(),
    Changes? changes,
    DateTime Function()? now,
  }) : changes = changes ?? Changes(),
       now = now ?? DateTime.now;

  final Backend api;
  final LocalStore store;
  final AppSettings settings;
  final Profile person;
  final Membership membership;
  final Reminders reminders;
  final AccountActions account;
  final DateTime Function() now;

  /// Rings after something changed, so the tabs under a page load again.
  final Changes changes;

  String get centerName => membership.centerName;

  String get branchName {
    final own = membership.branchName;
    if (own != null && own.isNotEmpty) return own;
    return membership.branches.isEmpty ? '' : membership.branches.first.name;
  }

  /// "HARBOR CLUB · DOWNTOWN" for staff.
  String get place =>
      {centerName, if (branchName.isNotEmpty) branchName}.join(' · ');
}

class Changes extends ChangeNotifier {
  void ring() => notifyListeners();
}

/// What reaches past one page: the session on this phone.
class AccountActions {
  const AccountActions({
    this.signOut,
    this.reload,
    this.changePassword,
    this.selectCenter,
    this.selectBranch,
  });

  final Future<void> Function()? signOut;

  /// Reads the name and the memberships again.
  final Future<void> Function()? reload;

  /// Null for somebody who signs in only with Google or Apple.
  final Future<void> Function(String current, String next)? changePassword;
  final void Function(String id)? selectCenter;
  final void Function(String id)? selectBranch;
}

/// "Alex" from "Alex Rivera".
String firstName(String name) => name.trim().split(RegExp(r'\s+')).first;

/// Where this phone remembers the trainer, for a week without a session.
String trainerKey(String centerId) => 'seen.trainer.$centerId';
