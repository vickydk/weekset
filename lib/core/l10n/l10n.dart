import 'package:flutter/widgets.dart';

import '../../features/auth/auth_api.dart';
import '../../l10n/app_localizations.dart';
import '../format/dates.dart';

export '../../l10n/app_localizations.dart';
export '../format/dates.dart';

extension L10n on BuildContext {
  /// The words of the app. English when a test shows a widget on its own.
  AppLocalizations get l10n =>
      AppLocalizations.of(this) ?? lookupAppLocalizations(const Locale('en'));

  Dates get dates => Dates(l10n.localeName);
}

/// The words for a refused or failed call, chosen from the code and never from
/// the API's message or an exception.
String errorText(AppLocalizations l10n, Object error) {
  if (error is! AuthException || error.status == null) return l10n.errOffline;
  return switch (error.code) {
    'hour_booked' => l10n.errHourBooked,
    'no_free_dates' => l10n.errNoFreeDates,
    'not_waiting' || 'not_confirmed' || 'conflict' => l10n.errChanged,
    'account_not_waiting' => l10n.errAccountNotWaiting,
    'cannot_cancel' => l10n.errCannotCancel,
    'cannot_move' => l10n.errCannotMove,
    'move_waiting' => l10n.errMoveWaiting,
    'move_closed' => l10n.errMoveClosed,
    'session_started' => l10n.errSessionStarted,
    'session_not_started' => l10n.errSessionNotStarted,
    'cannot_waive' => l10n.errCannotWaive,
    'not_covered' => l10n.errNotCovered,
    'has_sessions' => l10n.errHasSessions,
    'choice_missing' => l10n.errChoiceMissing,
    'log_exists' || 'log_changed' => l10n.errLogChanged,
    'solo_logged' => l10n.errSoloLogged,
    'solo_closed' => l10n.errSoloClosed,
    'balance_started' => l10n.errBalanceStarted,
    'balance_not_started' => l10n.errBalanceNotStarted,
    'email_in_use' => l10n.errEmailInUse,
    'client_account_only' => l10n.errClientOnly,
    'already_in_center' => l10n.errAlreadyJoined,
    'invite_invalid' ||
    'invite_expired' ||
    'invite_used' => l10n.errInviteInvalid,
    'other_sign_in' => l10n.errOtherSignIn,
    'email_needed' => l10n.errEmailNeeded,
    'invalid_email' => l10n.checkEmail,
    'weak_password' => l10n.passwordTooShort,
    'rate_limited' => l10n.errTooMany,
    'membership_suspended' => l10n.errSuspended,
    'not_found' => l10n.errNotFound,
    'validation_error' || 'invalid_request' => l10n.errCheckFields,
    _ =>
      error.status == 401
          ? l10n.errSignInAgain
          : error.status == 403
          ? l10n.errNotAllowed
          : l10n.errTryAgain,
  };
}
