import 'package:flutter/material.dart';

import '../../core/widgets/confirm_dialog.dart';
import '../../core/widgets/status_chip.dart';
import '../auth/auth_api.dart';
import '../auth/session_controller.dart';

/// What a PT can do with a booked session, next to writing the log.
enum SessionAction {
  cancel('Cancel session', 'cancel'),
  noShow('No-show', 'no-show'),
  waive('Do not count it', 'waive');

  const SessionAction(this.label, this.path);

  final String label;

  /// The last part of the API address.
  final String path;
}

/// The actions that fit the session now. The API checks them again with its
/// own clock.
List<SessionAction> actionsFor({
  required SessionStatus status,
  required String startsAt,
  required bool counts,
  DateTime? now,
}) {
  final starts = DateTime.tryParse(startsAt);
  final started =
      starts != null && !starts.isAfter((now ?? DateTime.now()).toUtc());
  return switch (status) {
    SessionStatus.confirmed => [
      if (started) SessionAction.noShow,
      SessionAction.cancel,
    ],
    SessionStatus.noShow ||
    SessionStatus.lateCancelled => [if (counts) SessionAction.waive],
    _ => const [],
  };
}

/// Asks first, sends the action, and says when it was refused. The caller
/// reloads afterwards.
Future<void> runSessionAction(
  BuildContext context, {
  required SessionController session,
  required String bookingId,
  required String clientName,
  required SessionAction action,
}) async {
  final messenger = ScaffoldMessenger.of(context);
  void say(String text) =>
      messenger.showSnackBar(SnackBar(content: Text(text)));
  try {
    final message = switch (action) {
      SessionAction.cancel =>
        '$clientName is told in the app. It does not count.',
      SessionAction.waive =>
        'If it used a session, $clientName gets that session back.',
      SessionAction.noShow =>
        (await session.api.sessionPolicy(
              accessToken: session.accessToken ?? '',
              centerId: session.centerHeader,
            )).noShowCounts
            ? 'With your rules, this session counts.'
            : 'With your rules, this session does not count.',
    };
    if (!context.mounted) return;
    final sure = await showDialog<bool>(
      context: context,
      builder: (context) => ConfirmDialog(
        title: switch (action) {
          SessionAction.cancel => 'Cancel this session?',
          SessionAction.noShow => '$clientName did not come?',
          SessionAction.waive => 'Do not count this session?',
        },
        message: message,
        confirm: action.label,
      ),
    );
    if (sure != true) return;
    await session.api.decideBooking(
      accessToken: session.accessToken ?? '',
      id: bookingId,
      action: action.path,
      centerId: session.centerHeader,
    );
  } on AuthException catch (err) {
    say(
      err.status == 409
          ? 'This session changed. Here is the latest.'
          : 'Not saved. Try again.',
    );
  } on Object {
    say('Not saved. Check the connection and try again.');
  }
}
