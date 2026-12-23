// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get accountReady => 'Account ready';

  @override
  String get accountReadyLead =>
      'No center has invited you yet. There is no menu until a trainer, a manager or a center sends you a link or a code.';

  @override
  String get add => 'Add';

  @override
  String get addBalanceLater =>
      'You can set the balance after the client joins.';

  @override
  String get addClient => 'Add client';

  @override
  String get addClientLead =>
      'Name the client. You get a link to send to them.';

  @override
  String addCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Add $n sessions',
      one: 'Add 1 session',
    );
    return '$_temp0';
  }

  @override
  String get addExercise => 'Add exercise';

  @override
  String get addFirstExercise => 'Add first exercise';

  @override
  String get addFromLibrary => 'Add from library';

  @override
  String get addHours => 'Add hours';

  @override
  String get addSessions => 'Add sessions';

  @override
  String addSessionsLead(String left, String name) {
    return '$left now. $name sees this in the balance.';
  }

  @override
  String get addToDay => 'Add to this day';

  @override
  String get addToLog => 'Add to log';

  @override
  String get alertChanges => 'Changes';

  @override
  String get alertChangesSub => 'A session is moved, cancelled or covered';

  @override
  String get alertRequests => 'Requests';

  @override
  String get alertRequestsSub => 'A request, and the answer to it';

  @override
  String get alerts => 'Alerts';

  @override
  String get alertsLead => 'Choose which alerts your phone shows.';

  @override
  String get alertsLeadShort => 'Requests and changes';

  @override
  String get allSetsDone => 'All sets done';

  @override
  String get alreadyBooked => 'Already booked';

  @override
  String alreadyLogged(String name) {
    return '$name already logged it';
  }

  @override
  String get alreadyLoggedLead =>
      'Changing the plan does not change what was logged.';

  @override
  String answerBy(String when, String hour) {
    return 'Answer by $when, or $hour stays booked.';
  }

  @override
  String askAboutPain(String name) {
    return 'Ask $name about pain or limits before you start.';
  }

  @override
  String get askDelete => 'Ask to delete my account';

  @override
  String askFor(String hour) {
    return 'Ask for $hour';
  }

  @override
  String get askNewLink => 'Ask for a new link';

  @override
  String get askedFor => 'Asked for';

  @override
  String get askedLate =>
      'Asked after your cancel limit. Moving it does not use a session.';

  @override
  String asksFor(String hour) {
    return 'You asked for $hour';
  }

  @override
  String get assignDay => 'Assign this day';

  @override
  String assignLead(String name) {
    return 'Separate from a booked session. $name trains alone.';
  }

  @override
  String get assignSolo => 'Assign a solo day';

  @override
  String get back => 'Back';

  @override
  String get backToHours => 'Back to open hours';

  @override
  String get backToLogIn => 'Back to log in';

  @override
  String get backToPlan => 'Back to the plan';

  @override
  String get backToProfile => 'Back to profile';

  @override
  String get backToSchedule => 'Back to schedule';

  @override
  String get backToWeek => 'Back to this week';

  @override
  String get balance => 'Balance';

  @override
  String balanceGoes(int from, int to) {
    return 'Balance goes from $from to $to';
  }

  @override
  String bestLoad(String load) {
    return 'Best $load kg';
  }

  @override
  String bestOf(String name, String load) {
    return '$name, best $load kg';
  }

  @override
  String get bookedNow => 'Booked now';

  @override
  String get bookedSessions => 'Booked sessions';

  @override
  String byPerson(String day, String name) {
    return '$day, by $name';
  }

  @override
  String get canStillBook => 'You can still book';

  @override
  String get canWaiveLater => 'You can waive a missed session later.';

  @override
  String get cancel => 'Cancel';

  @override
  String get cancelAndUse => 'Cancel and use 1 session';

  @override
  String cancelFreeWaiting(String name) {
    return 'You asked to move in time, so cancelling is free until $name answers.';
  }

  @override
  String get cancelInvite => 'Cancel this invite';

  @override
  String get cancelRequest => 'Cancel request';

  @override
  String get cancelRequestLead =>
      'It is not confirmed yet, so it uses no session.';

  @override
  String get cancelRequestTitle => 'Cancel this request?';

  @override
  String get cancelSession => 'Cancel session';

  @override
  String cancelledLead(String when, String name) {
    return '$when is open again. $name gets a notice.';
  }

  @override
  String get centerCodeNeedsLogin =>
      'A code from a center needs your account. Log in to use it.';

  @override
  String get change => 'Change';

  @override
  String get changeDate => 'Change date';

  @override
  String get changeIt => 'Change it';

  @override
  String get changePassword => 'Change password';

  @override
  String get changePasswordLead =>
      'Your other phones are signed out within an hour.';

  @override
  String get changePlan => 'Change the plan';

  @override
  String checkAgain(String day) {
    return '$day. Is it still right?';
  }

  @override
  String get checkCount => 'Enter a number of sessions, up to 500.';

  @override
  String get checkEmail => 'Enter your email address.';

  @override
  String get checkEntry => 'Check the entry. Old entries always stay.';

  @override
  String get checkLoad => 'Enter a load in kg, such as 52.5.';

  @override
  String get checkReps => 'Enter reps from 1 to 100.';

  @override
  String get checkYourEmail => 'Check your email';

  @override
  String get chipComing => 'Coming';

  @override
  String get chipCover => 'Cover';

  @override
  String get chooseAnother => 'Choose another movement';

  @override
  String get chooseEntry => 'Tap the entry that is wrong';

  @override
  String get chooseHour => 'Choose an hour';

  @override
  String get chooseMovement => 'Choose this movement';

  @override
  String get chooseUse => 'Choose how you use Weekset.';

  @override
  String clientHas(String name, String left) {
    return '$name: $left';
  }

  @override
  String get clientName => 'Client name';

  @override
  String clientNowHas(String name, String left) {
    return '$name now: $left.';
  }

  @override
  String clientSentNote(String name) {
    return '$name sent a note';
  }

  @override
  String clientWrote(String note) {
    return 'Client: $note';
  }

  @override
  String get clients => 'Clients';

  @override
  String get clientsLead => 'The people you train.';

  @override
  String get close => 'Close';

  @override
  String get closedThisDate => 'Closed this date';

  @override
  String get confirm => 'Confirm';

  @override
  String get confirmAll => 'Confirm all';

  @override
  String get confirmMove => 'Confirm move';

  @override
  String get confirmOrDecline => 'Confirm or decline';

  @override
  String get continueLabel => 'Continue';

  @override
  String get continueWithApple => 'Continue with Apple';

  @override
  String get continueWithEmail => 'Continue with email';

  @override
  String get continueWithGoogle => 'Continue with Google';

  @override
  String get copied => 'Copied.';

  @override
  String get copyMessage => 'Copy the message';

  @override
  String get correctBalance => 'Correct the balance';

  @override
  String correctLead(String name) {
    return 'Old entries stay. $name sees the correction and your note.';
  }

  @override
  String get correctionHint => 'Mon 21 Dec was counted by mistake';

  @override
  String coverFor(String name) {
    return 'Cover for $name';
  }

  @override
  String coverLead(String name) {
    return '$name cannot come. Cancelling uses no session.';
  }

  @override
  String get coverMayNotRead => 'Cannot read your goal and limits';

  @override
  String get coverMayRead => 'Can read your goal and limits';

  @override
  String get coverOnce => 'You cover this one session';

  @override
  String coverSharedLead(String name) {
    return 'Cover for $name. Access ends 24 hours after the session.';
  }

  @override
  String coverTrains(String name) {
    return '$name trains you';
  }

  @override
  String get createAccount => 'Create account';

  @override
  String get createInvite => 'Create invite';

  @override
  String get currentPassword => 'Current password';

  @override
  String get dataAndDeletion => 'Data and account deletion';

  @override
  String datesLeftOut(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n dates were left out. Tap one to pick another hour.',
      one: '1 date was left out. Tap it to pick another hour.',
    );
    return '$_temp0';
  }

  @override
  String datesSent(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n dates sent',
      one: '1 date sent',
    );
    return '$_temp0';
  }

  @override
  String get dayHoursLead => 'These hours repeat every week.';

  @override
  String dayOpenCount(String day, int n) {
    return '$day, $n open';
  }

  @override
  String dayWith(String day, String name) {
    return '$day with $name.';
  }

  @override
  String get days => 'Days';

  @override
  String get decline => 'Decline';

  @override
  String get declineAll => 'Decline all';

  @override
  String get deleteLead => 'We remove your account after we check the request.';

  @override
  String get deleteSentLead =>
      'We will check it. Your account stays open until then.';

  @override
  String get deleteTitle => 'Delete your account?';

  @override
  String didClientTrain(String name) {
    return 'Did $name train?';
  }

  @override
  String didClientTrainLead(String name) {
    return 'The start time has passed. Fill in the session log, or mark that $name did not come.';
  }

  @override
  String get didNotLoad => 'This did not load';

  @override
  String get didTheyTrain => 'Did they train?';

  @override
  String get done => 'Done';

  @override
  String get doneBefore => 'Done before';

  @override
  String get dropRequest => 'Drop the request';

  @override
  String get duplicateSet => 'Duplicate last set';

  @override
  String get earlyCancel => 'Early cancel';

  @override
  String get editName => 'Edit name';

  @override
  String eitherUsesOne(int from, int to) {
    return 'Either choice uses 1 session, so $from becomes $to. You can waive a missed session later.';
  }

  @override
  String get email => 'Email';

  @override
  String emailStays(String email) {
    return 'Email stays $email.';
  }

  @override
  String get endAfterStart => 'The end must be after the start.';

  @override
  String get enterClientName => 'Enter the client\'s name.';

  @override
  String get enterCode => 'Enter your code.';

  @override
  String get enterName => 'Enter your name.';

  @override
  String get enterTimezone => 'Enter your timezone, such as Asia/Jakarta.';

  @override
  String get enterWorkplace => 'Enter the place where you train.';

  @override
  String get entry => 'Entry';

  @override
  String get errAlreadyJoined => 'You already joined here.';

  @override
  String get errBalanceNotStarted => 'Set the opening balance first.';

  @override
  String get errBalanceStarted =>
      'This balance has started already. Correct it instead.';

  @override
  String get errCannotCancel => 'This session cannot be cancelled anymore.';

  @override
  String get errCannotMove => 'This session cannot move. Pick another hour.';

  @override
  String get errCannotWaive =>
      'This session does not count, so there is nothing to waive.';

  @override
  String get errAccountNotWaiting =>
      'No account with this email can join in this role. Ask the person to register first.';

  @override
  String get errChanged => 'This changed meanwhile. Check it again.';

  @override
  String get errCheckFields =>
      'Something is not filled in right. Check it and try again.';

  @override
  String get errChoiceMissing => 'A client still needs a decision.';

  @override
  String get errClientOnly => 'Only a client account can join a trainer.';

  @override
  String get errEmailInUse =>
      'This email already has an account. Log in instead.';

  @override
  String get errEmailNeeded =>
      'This way of signing in shares no email. Use another one.';

  @override
  String get errHasSessions => 'There are still sessions booked.';

  @override
  String get errHourBooked => 'Someone booked this hour. Pick another one.';

  @override
  String get errInviteInvalid =>
      'This invite was used or has expired. Ask for a new one.';

  @override
  String get errLogChanged => 'This log was changed on another phone.';

  @override
  String get errMoveClosed => 'The time to answer has passed.';

  @override
  String get errMoveWaiting => 'A move already waits for an answer.';

  @override
  String get errNoFreeDates => 'Every date is booked or closed.';

  @override
  String get errNotAllowed => 'You cannot do this here.';

  @override
  String get errNotCovered => 'This session has no cover trainer anymore.';

  @override
  String get errNotFound => 'This is not here anymore.';

  @override
  String get errOffline => 'No connection. Try again when you have a signal.';

  @override
  String get errOtherSignIn => 'This email signs in another way. Use that one.';

  @override
  String get errSessionNotStarted => 'This session has not started yet.';

  @override
  String get errSessionStarted => 'This session has started already.';

  @override
  String get errSignInAgain => 'Log in again.';

  @override
  String get errSoloClosed =>
      'This day is closed. It could be changed until the end of the next day.';

  @override
  String get errSoloLogged => 'The client logged this day already.';

  @override
  String get errSuspended => 'Your access here is paused.';

  @override
  String get errTooMany => 'Too many tries. Wait a few minutes.';

  @override
  String get errTryAgain => 'That did not work. Try again.';

  @override
  String get exerciseName => 'Exercise';

  @override
  String get exercises => 'Exercises';

  @override
  String exercisesCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n exercises',
      one: '1 exercise',
    );
    return '$_temp0';
  }

  @override
  String exercisesDone(int done, int all) {
    return '$done of $all exercises done';
  }

  @override
  String get exercisesLead =>
      'The last load and the best load of each exercise.';

  @override
  String expiresIn(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Expires in $n days',
      one: 'Expires in 1 day',
    );
    return '$_temp0';
  }

  @override
  String get expiresToday => 'Expires today';

  @override
  String get expiresTomorrow => 'Expires tomorrow';

  @override
  String get finishDay => 'Finish this day';

  @override
  String get finishSession => 'Finish session';

  @override
  String get first => 'First';

  @override
  String get fixedWeek => 'Fixed week';

  @override
  String get fixedWeekAllSent =>
      'Your trainer confirms them. You see the answer in your updates.';

  @override
  String fixedWeekAsked(String days, String hour, int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n dates',
      one: '1 date',
    );
    return '$days at $hour. $_temp0 in 8 weeks.';
  }

  @override
  String fixedWeekDates(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Fixed week, $n dates',
      one: 'Fixed week, 1 date',
    );
    return '$_temp0';
  }

  @override
  String get fixedWeekHint =>
      'You can move or cancel one date. The other dates stay.';

  @override
  String fixedWeekLead(String hour) {
    return '$hour for the next 8 weeks. Your trainer confirms.';
  }

  @override
  String fixedWeekOn(String days, String hour) {
    return 'Fixed week: $days at $hour.';
  }

  @override
  String get forgotPassword => 'Forgot password?';

  @override
  String get freeUntil => 'Cancel for free until';

  @override
  String get from => 'From';

  @override
  String fromTo(String first, String last) {
    return '$first kg to $last kg';
  }

  @override
  String get getReminder => 'Get a reminder?';

  @override
  String get getReminderLead =>
      'One day before and two hours before each session. Only the hour and your trainer\'s name are shown.';

  @override
  String get goal => 'Goal';

  @override
  String get goalAndLimits => 'Goal and limits';

  @override
  String get goalHint => 'Squat 60 kg by April';

  @override
  String goalLeadClient(String name) {
    return 'For you and $name. A cover trainer needs your yes. You can skip it.';
  }

  @override
  String goalLeadTrainer(String name) {
    return 'For you and $name. A cover trainer needs a yes from $name.';
  }

  @override
  String goodAfternoon(String name) {
    return 'Good afternoon, $name';
  }

  @override
  String goodEvening(String name) {
    return 'Good evening, $name';
  }

  @override
  String goodMorning(String name) {
    return 'Good morning, $name';
  }

  @override
  String hasToConfirm(String name) {
    return '$name has to confirm';
  }

  @override
  String hasYourNote(String name) {
    return '$name has your note';
  }

  @override
  String get haveAccount => 'I already have an account';

  @override
  String get haveCode => 'I have a code';

  @override
  String get history => 'History';

  @override
  String get historyEmpty => 'Sessions appear after your trainer writes them.';

  @override
  String get hourIsOpen => 'This hour is open. Your trainer confirms it.';

  @override
  String hourIsYours(String hour) {
    return '$hour is yours';
  }

  @override
  String hoursBefore(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n hours before the start',
      one: '1 hour before the start',
      zero: 'Until the session starts',
    );
    return '$_temp0';
  }

  @override
  String get hoursOverlap => 'These hours overlap.';

  @override
  String get hoursPublished => 'Your hours are published.';

  @override
  String hoursShort(int n) {
    return '$n h';
  }

  @override
  String get imComing => 'I\'m coming';

  @override
  String get inOneWeek => 'In less than a week.';

  @override
  String inWeeks(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'In $n weeks.',
      one: 'In 1 week.',
    );
    return '$_temp0';
  }

  @override
  String get inviteCode => 'Invite link or code';

  @override
  String inviteMessage(String link) {
    return 'Join me on Weekset to book sessions and see your balance: $link';
  }

  @override
  String inviteMessageCode(String code) {
    return 'Join me on Weekset. Open the app, tap Create account, then Client, and paste this whole message: $code';
  }

  @override
  String get inviteReady => 'Invite ready';

  @override
  String inviteReadyLead(String name) {
    return 'Send it to $name. You see it only once.';
  }

  @override
  String get inviteUsed => 'This invite was already used, or it has expired.';

  @override
  String get inviteUsedNext =>
      'Message your trainer and ask for another invite. If you already joined, log in.';

  @override
  String get isConfirmed => 'Confirmed.';

  @override
  String get isDeclined => 'Declined.';

  @override
  String get isNew => 'New';

  @override
  String get isOff => 'Off';

  @override
  String get isOn => 'On';

  @override
  String get join => 'Join';

  @override
  String joinTrainer(String name) {
    return 'Join $name';
  }

  @override
  String joinTrainerConfirm(String name) {
    return '$name invited you. Join to book sessions and see your balance.';
  }

  @override
  String joinTrainerLead(String name) {
    return '$name invited you. Create your account to book sessions and see your balance.';
  }

  @override
  String get joinWithCode => 'Join with an invite';

  @override
  String get joinWithCodeLead =>
      'Paste the message you got, the link or the code. It works once.';

  @override
  String get keepAccount => 'Keep this account';

  @override
  String get keepBalance => 'Keep the balance';

  @override
  String keepHour(String hour) {
    return 'Keep $hour';
  }

  @override
  String get keepIt => 'Keep it';

  @override
  String get keepMyAccount => 'Keep my account';

  @override
  String get keepRequest => 'Keep the request';

  @override
  String get keepSession => 'Keep this session';

  @override
  String get keepThisPhone => 'Keep this phone';

  @override
  String get keptForAccount => 'Kept for your account';

  @override
  String get language => 'Language';

  @override
  String get languageLead =>
      'Save to change the app\'s language. You stay signed in.';

  @override
  String get lastChecked => 'Last checked';

  @override
  String lastLoad(String load) {
    return 'last $load';
  }

  @override
  String get lastSession => 'Last session';

  @override
  String get lastSessionShared => 'Date, exercises and loads';

  @override
  String lastTime(String load, int reps) {
    return 'Last time: $load kg, $reps reps.';
  }

  @override
  String get lateFreeLead =>
      'It starts soon, but a late cancel uses no session here.';

  @override
  String lateMoveLead(int n, String name) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$name asks for $n hours',
      one: '$name asks for 1 hour',
    );
    return 'This is late: $_temp0. You can still ask, and moving uses no session. After a no, cancelling counts as late.';
  }

  @override
  String get less => 'Less';

  @override
  String get lessLoad => '2.5 kg less';

  @override
  String get library => 'Library';

  @override
  String get libraryLead => 'Loops are short and have no sound.';

  @override
  String get limits => 'Limits';

  @override
  String get limitsAskAgain => 'Limits. Written a while ago, ask again';

  @override
  String limitsChecked(String day) {
    return 'Limits. Checked $day';
  }

  @override
  String get limitsHint => 'Left knee, no deep lunges';

  @override
  String get loadKg => 'Load in kg';

  @override
  String get loading => 'Loading';

  @override
  String get logAfterStart => 'You can write the log after the session starts.';

  @override
  String get logCopied =>
      'Copied from the last session. Change what is different.';

  @override
  String get logEditLead => 'This log is saved. The client sees your changes.';

  @override
  String get logIn => 'Log in';

  @override
  String get logInLead => 'Use the email you registered.';

  @override
  String get logIsEmpty => 'Add an exercise or a note first.';

  @override
  String get logNote => 'Note';

  @override
  String get logNoteHint => 'Hinge slower on the way down';

  @override
  String get logSaved => 'Session log saved.';

  @override
  String get logged => 'Logged';

  @override
  String logsSent(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n session logs were sent.',
      one: '1 session log was sent.',
    );
    return '$_temp0';
  }

  @override
  String get loop => 'Loop';

  @override
  String loopOf(String name) {
    return 'Silent video of $name';
  }

  @override
  String get markNoShow => 'Mark no-show';

  @override
  String get markedNoShow => 'Marked as no-show';

  @override
  String get membershipPaused => 'Membership paused';

  @override
  String membershipPausedLead(String center) {
    return '$center paused your access. Session notes stay with the center.';
  }

  @override
  String get more => 'More';

  @override
  String moreDates(int n, String day) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n more dates, until $day.',
      one: '1 more date, $day.',
    );
    return '$_temp0';
  }

  @override
  String get moreLoad => '2.5 kg more';

  @override
  String moreSessions(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n more sessions',
      one: 'One more session',
    );
    return '$_temp0';
  }

  @override
  String get move => 'Move';

  @override
  String moveConfirmedLead(String name) {
    return '$name said yes. Your old hour is open again.';
  }

  @override
  String moveDeclinedLate(String name) {
    return '$name said no to the new hour. Cancelling now counts as late.';
  }

  @override
  String moveDeclinedLead(String name, String when) {
    return '$name said no to the new hour. You can cancel for free until $when.';
  }

  @override
  String moveFrom(String when) {
    return 'Move from $when';
  }

  @override
  String moveLead(String hour, String name) {
    return 'Your $hour stays booked until $name answers.';
  }

  @override
  String moveNoAnswer(String name) {
    return '$name did not answer in time.';
  }

  @override
  String moveNoAnswerLate(String name) {
    return '$name did not answer in time. Cancelling now counts as late.';
  }

  @override
  String get moveRequestLead =>
      'It is not confirmed yet, so your request moves right away.';

  @override
  String get moveUp => 'Move up';

  @override
  String moveWaitingLead(String hour, String when) {
    return '$hour stays yours. No answer by $when ends the request.';
  }

  @override
  String movements(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n movements',
      one: '1 movement',
    );
    return '$_temp0';
  }

  @override
  String get name => 'Name';

  @override
  String get nameAndEmail => 'Name and email';

  @override
  String get newBalance => 'New balance';

  @override
  String newCount(int n) {
    return '$n new';
  }

  @override
  String get newPassword => 'New password';

  @override
  String newcomerLead(String email) {
    return 'You are signed in as $email. Choose how you use Weekset.';
  }

  @override
  String get newestFirst => 'Newest change first.';

  @override
  String get nextExercise => 'Next exercise';

  @override
  String nextIs(String name) {
    return '$name is next.';
  }

  @override
  String nextOn(String when) {
    return 'Next $when';
  }

  @override
  String nextSessionWith(String name) {
    return 'Next session with $name.';
  }

  @override
  String get nextWeek => 'Next week';

  @override
  String get noAnswerYet => 'No answer yet';

  @override
  String get noCharge => 'Late, but free';

  @override
  String get noClients => 'No clients yet';

  @override
  String get noClientsCenter => 'Your center assigns clients to you.';

  @override
  String get noClientsLead => 'Add your first client and share a link.';

  @override
  String get noConnection => 'No connection';

  @override
  String get noConnectionLead =>
      'You stay signed in. Try again when you have a signal.';

  @override
  String get noDate => 'No date';

  @override
  String get noDatesSaved => 'No dates saved';

  @override
  String get noDatesSavedLead =>
      'Every date is booked or closed. Try another time.';

  @override
  String get noExercises => 'No exercises logged yet';

  @override
  String get noFixedWeek => 'No fixed week';

  @override
  String get noHours => 'No hours';

  @override
  String noHoursOn(String day) {
    return 'No hours on $day.';
  }

  @override
  String get noHoursPublished =>
      'No hours are published yet. They show up here when your trainer opens them.';

  @override
  String get noLogToCopy => 'No earlier log to copy.';

  @override
  String get noLoopYet => 'There is no video for this movement yet.';

  @override
  String get noOneBooked => 'No one booked.';

  @override
  String get noOpenHours => 'Nothing is open right now';

  @override
  String noOpeningBalance(String name) {
    return '$name has not entered a starting balance';
  }

  @override
  String get noSessionToday => 'No session today';

  @override
  String get noSessionsWeek => 'No sessions this week.';

  @override
  String get noShowIsFree =>
      'A log uses 1 session. With your rules, a no-show uses none.';

  @override
  String noSoloLead(String name) {
    return 'Ask $name if you want exercises for a day you train alone.';
  }

  @override
  String get noSoloToday => 'No solo plan today';

  @override
  String get noTemplateLead =>
      'Set your weekly hours. Clients can request them after you publish.';

  @override
  String get noUpdates => 'No updates';

  @override
  String get noUpdatesClient => 'Requests, answers and changes show up here.';

  @override
  String get noUpdatesTrainer =>
      'Requests, cancellations and notes show up here.';

  @override
  String get nobodyWaits => 'Nobody is waiting';

  @override
  String get notCounted => 'Not counted yet';

  @override
  String notCountedLead(String name) {
    return '$name has not entered a starting balance.';
  }

  @override
  String get notDone => 'Not done';

  @override
  String get notNow => 'Not now';

  @override
  String get notOpen => 'Not open';

  @override
  String get notSaved => 'Not saved';

  @override
  String notStartedTrainer(String name) {
    return 'Enter how many sessions $name has left today.';
  }

  @override
  String noteFrom(String name) {
    return 'Note from $name';
  }

  @override
  String get noteRequired => 'Write a short note for the client.';

  @override
  String get noteRequiredLabel => 'Note (required)';

  @override
  String get nothingLogged => 'Nothing logged';

  @override
  String get nothingPlanned => 'Nothing planned';

  @override
  String get nothingShared => 'Nothing shared';

  @override
  String nothingSharedLead(String name) {
    return 'Ask $name about pain or limits before you start.';
  }

  @override
  String get nothingWritten => 'Nothing written yet';

  @override
  String get notice => 'Notice';

  @override
  String get noticeBalanceLow => 'Few sessions left';

  @override
  String get noticeBalanceReport => 'Reported a mistake';

  @override
  String get noticeBalanceUntil => 'The valid date is near';

  @override
  String get noticeCancelled => 'Session cancelled. The hour is open';

  @override
  String get noticeClientAssigned => 'A new client for you';

  @override
  String get noticeConfirmed => 'Session confirmed';

  @override
  String get noticeCoverAnswered => 'Answered about sharing notes';

  @override
  String get noticeCoverArranged => 'Another trainer takes this session';

  @override
  String get noticeCoverAssigned => 'You cover this session';

  @override
  String get noticeCoverEnded => 'You no longer cover this session';

  @override
  String get noticeCoverReturned => 'The usual trainer is back';

  @override
  String get noticeDeclined => 'Request declined. The hour is open';

  @override
  String get noticeLateCancelled => 'Late cancel';

  @override
  String get noticeMoveConfirmed => 'Move confirmed';

  @override
  String get noticeMoveDeclined => 'Move declined. The old hour stays';

  @override
  String get noticeMoveDropped => 'The move request was dropped';

  @override
  String get noticeMoveRequested => 'Wants to move this session';

  @override
  String get noticeMoved => 'The request moved to this hour';

  @override
  String get noticeNoShow => 'Marked as no-show';

  @override
  String get noticeOther => 'Something changed';

  @override
  String get noticeRequested => 'Asks for this hour';

  @override
  String get noticeSeriesCancelled => 'Fixed week cancelled';

  @override
  String get noticeSeriesConfirmed => 'Fixed week confirmed';

  @override
  String get noticeSeriesDeclined => 'Fixed week declined';

  @override
  String get noticeSeriesRequested => 'Asks for a fixed week';

  @override
  String get noticeSoloDone => 'Finished a solo day';

  @override
  String get noticeTrainerAssigned => 'You have a trainer';

  @override
  String get noticeTrainerChanged => 'You have a new trainer';

  @override
  String get noticeTrainerLeft => 'Your trainer left';

  @override
  String get noticeWaived => 'This session does not count anymore';

  @override
  String get olderSessions => 'Older sessions';

  @override
  String get onlyClientJoins => 'Only a client can join a trainer.';

  @override
  String get onlyClientJoinsNext =>
      'Sign out, then open the invite again with a client account.';

  @override
  String get onlyThisDate =>
      'Only this date. The rest of your fixed week stays.';

  @override
  String get open => 'Open';

  @override
  String get openAgain => 'Open again';

  @override
  String get openHour => 'Open hour';

  @override
  String get openHours => 'Open hours';

  @override
  String get openIt => 'Open';

  @override
  String get openLog => 'Open session log';

  @override
  String get openPhoneSettings => 'Open phone settings';

  @override
  String openingLead(String name) {
    return 'How many sessions does $name have left today? Counting starts now.';
  }

  @override
  String partOf(int done, int all) {
    return '$done of $all';
  }

  @override
  String get password => 'Password';

  @override
  String get passwordHint => 'At least 8 characters';

  @override
  String get passwordSaved => 'Password saved';

  @override
  String get passwordTooShort => 'Use at least 8 characters.';

  @override
  String get pasteCode => 'Paste it here';

  @override
  String get pauseLoop => 'Pause';

  @override
  String personsDay(String name) {
    return '$name\'s day';
  }

  @override
  String get pickAnotherHour => 'Pick another hour';

  @override
  String get pickAnotherTime => 'Pick another time';

  @override
  String get pickDays => 'Pick your days';

  @override
  String get pickExerciseLead => 'Pick one, or type its name.';

  @override
  String get playLoop => 'Play';

  @override
  String get previousWeek => 'Previous week';

  @override
  String get privacy => 'Privacy';

  @override
  String get privacyLeadClient =>
      'Your notes are for you and your trainer. A cover trainer needs your yes.';

  @override
  String get privacyLeadTrainer =>
      'Client notes are for you and that client. A cover trainer needs a yes.';

  @override
  String get privacyPhone =>
      'Unsent logs stay on this phone, encrypted, until they are sent or you sign out.';

  @override
  String get privacySignIn =>
      'Firebase, a Google service, keeps your email and password for signing in.';

  @override
  String get profile => 'Profile';

  @override
  String profileLeadCenters(String center) {
    return '$center is open now. Each center has its own week and history.';
  }

  @override
  String profileLeadTrainer(String center) {
    return '$center. You see only your clients.';
  }

  @override
  String get progress => 'Progress';

  @override
  String get publishHint => 'Publish your hours so a client can request one.';

  @override
  String get readOnly => 'You can read this, not change it.';

  @override
  String get reasonAdded => 'Sessions added';

  @override
  String get reasonCorrection => 'Correction';

  @override
  String get reasonOpening => 'Opening balance';

  @override
  String get reasonOther => 'Change';

  @override
  String get reasonWaived => 'Waived';

  @override
  String get recentSessions => 'Recent sessions';

  @override
  String get reminderDay => 'Your session is tomorrow.';

  @override
  String get reminderHours => 'Your session starts in two hours.';

  @override
  String reminderTitle(String day, String hour, String name) {
    return '$day $hour with $name';
  }

  @override
  String get reminders => 'Reminders';

  @override
  String get remindersOff => 'Reminders are off';

  @override
  String get remindersOffLead =>
      'Your phone blocks alerts from Weekset. Booking still works.';

  @override
  String get remindersSub => 'One day and two hours before a session';

  @override
  String get remove => 'Remove';

  @override
  String get removeAnswers => 'Remove my answers';

  @override
  String get removeDate => 'Remove the date';

  @override
  String get removeDay => 'Remove this day';

  @override
  String get removeExercise => 'Remove exercise';

  @override
  String get removeSet => 'Remove set';

  @override
  String reportLead(String name) {
    return '$name gets a notice and can add a correction.';
  }

  @override
  String get reportMistake => 'Report a mistake';

  @override
  String reportedLead(int n, String name) {
    return 'Your balance stays at $n until $name adds a correction.';
  }

  @override
  String reps(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n reps',
      one: '1 rep',
    );
    return '$_temp0';
  }

  @override
  String get repsLabel => 'Reps';

  @override
  String get request => 'Request';

  @override
  String get requestCancelled => 'Request cancelled';

  @override
  String get requestEnded => 'This request ended';

  @override
  String requestEndedLead(String hour) {
    return 'The time to answer has passed. $hour stays booked.';
  }

  @override
  String get requestEveryWeek => 'Ask for this every week';

  @override
  String get requestHour => 'Request this hour';

  @override
  String requestLead(String when) {
    return '$when. Confirming blocks this hour. Declining leaves it open.';
  }

  @override
  String get requestSent => 'Request sent';

  @override
  String get requestSentLead =>
      'Your trainer will confirm or decline. The hour stays open until it is confirmed.';

  @override
  String get resetLead => 'We will email you a link. It works for one hour.';

  @override
  String get resetPassword => 'Reset password';

  @override
  String get resetSentLead =>
      'If this email has an account, a link is on its way. It works once.';

  @override
  String get restLabel => 'Rest';

  @override
  String restSeconds(int n) {
    return '$n sec rest.';
  }

  @override
  String get roleClient => 'Client';

  @override
  String get roleClientDetail => 'Join with your trainer\'s invite';

  @override
  String get roleTrainer => 'Trainer';

  @override
  String get roleTrainerDetail => 'Start alone, then add your clients';

  @override
  String ruleCancelBy(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Cancel at least $n hours before a session.',
      one: 'Cancel at least 1 hour before a session.',
      zero: 'You can cancel until the session starts.',
    );
    return '$_temp0';
  }

  @override
  String get ruleLateCounts => 'A later cancel uses 1 session.';

  @override
  String get ruleLateFree => 'A later cancel uses no session.';

  @override
  String get ruleNoShowCounts => 'A no-show uses 1 session.';

  @override
  String get ruleNoShowFree => 'A no-show uses no session.';

  @override
  String rulesCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n hours, late cancel counts',
      zero: 'Cancel until the start',
    );
    return '$_temp0';
  }

  @override
  String rulesFree(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n hours, late cancel is free',
      zero: 'Cancel until the start',
    );
    return '$_temp0';
  }

  @override
  String get saidComing => 'Said yes';

  @override
  String get save => 'Save';

  @override
  String get saveAndPublish => 'Save and publish';

  @override
  String get saveCorrection => 'Save correction';

  @override
  String get saveExercise => 'Save exercise';

  @override
  String get saveLog => 'Save log';

  @override
  String get saveName => 'Save name';

  @override
  String get savePassword => 'Save password';

  @override
  String get savePlan => 'Save the plan';

  @override
  String get saveRules => 'Save rules';

  @override
  String get saveSet => 'Save set';

  @override
  String get savedNotSent => 'Saved on this phone. Not sent yet.';

  @override
  String get savedOnline => 'Saved online';

  @override
  String scanLead(String name) {
    return '$name scans this with a phone camera. It works once.';
  }

  @override
  String get scanToJoin => 'Scan to join';

  @override
  String seconds(int n) {
    return '$n sec';
  }

  @override
  String get secondsLabel => 'Seconds';

  @override
  String get seeChanges => 'See every change';

  @override
  String get seeOpenHours => 'See open hours';

  @override
  String get seeWhatWasDone => 'See what was done';

  @override
  String get selected => 'Selected';

  @override
  String get sendRequest => 'Send request';

  @override
  String get sendResetLink => 'Send reset link';

  @override
  String sendTo(String name) {
    return 'Send to $name';
  }

  @override
  String get sendsLater => 'It sends when you open the app with a signal.';

  @override
  String get session => 'Session';

  @override
  String get sessionCancelled => 'Session cancelled';

  @override
  String get sessionRules => 'Session rules';

  @override
  String get sessionRulesLead =>
      'Clients see this before they cancel. Changes apply to later sessions only.';

  @override
  String get sessionStarted => 'This session has started.';

  @override
  String get sessions => 'Sessions';

  @override
  String get sessionsAndLogs => 'Sessions and logs';

  @override
  String sessionsCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n sessions',
      one: '1 session',
    );
    return '$_temp0';
  }

  @override
  String sessionsLeft(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n sessions left',
      one: '1 session left',
    );
    return '$_temp0';
  }

  @override
  String get sessionsLeftNow => 'Sessions left today';

  @override
  String sessionsOver(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n sessions over',
      one: '1 session over',
    );
    return '$_temp0';
  }

  @override
  String get sessionsToAdd => 'Sessions to add';

  @override
  String sessionsToday(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n sessions today',
      one: '1 session today',
    );
    return '$_temp0';
  }

  @override
  String get setHours => 'Set hours';

  @override
  String setNumber(int n) {
    return 'Set $n';
  }

  @override
  String get setOpening => 'Set the opening balance';

  @override
  String setText(String load, int reps) {
    return '$load kg, $reps reps';
  }

  @override
  String setsDone(int done, int all) {
    return '$done of $all sets done.';
  }

  @override
  String get setsLabel => 'Sets';

  @override
  String setsOf(int sets, int reps) {
    String _temp0 = intl.Intl.pluralLogic(
      sets,
      locale: localeName,
      other: '$sets sets',
      one: '1 set',
    );
    return '$_temp0 of $reps';
  }

  @override
  String get shareInvite => 'Share the invite';

  @override
  String shareLead(String name) {
    return 'Only for this session. Access for $name ends 24 hours after it.';
  }

  @override
  String get shareLink => 'Share link';

  @override
  String get shareNo => 'Do not share';

  @override
  String shareWith(String name) {
    return 'Share with $name?';
  }

  @override
  String shareYes(String name) {
    return 'Share with $name';
  }

  @override
  String shortLeft(int n) {
    return '$n left';
  }

  @override
  String shortOver(int n) {
    return '$n over';
  }

  @override
  String get showQr => 'Show QR code';

  @override
  String get signOut => 'Sign out';

  @override
  String get signOutAnyway => 'Sign out and delete them';

  @override
  String get silentLoop => 'Short, repeating, without sound.';

  @override
  String get soloAssigned => 'The solo day is saved.';

  @override
  String get soloDay => 'Solo day';

  @override
  String soloFinishedLead(String name) {
    return '$name can see this. You can change it until the end of tomorrow.';
  }

  @override
  String soloItem(int sets, String count, int rest) {
    String _temp0 = intl.Intl.pluralLogic(
      sets,
      locale: localeName,
      other: '$sets sets',
      one: '1 set',
    );
    return '$_temp0, $count, $rest sec rest';
  }

  @override
  String get soloItemLead =>
      'Sets, reps and rest. This is not a booked session.';

  @override
  String soloLead(String name) {
    return 'Separate from your sessions with $name. Tap a row to open it.';
  }

  @override
  String get staffAccount => 'A trainer account';

  @override
  String get start => 'Start';

  @override
  String get startWithClients => 'Start with your clients';

  @override
  String get startWithClientsLead =>
      'No center needed. You can add your first client next.';

  @override
  String startsWith(String name) {
    return '$name is first';
  }

  @override
  String get statusCancelled => 'Cancelled';

  @override
  String get statusCompleted => 'Completed';

  @override
  String get statusConfirmed => 'Confirmed';

  @override
  String get statusDeclined => 'Declined';

  @override
  String get statusLateCancel => 'Late cancel';

  @override
  String get statusNoShow => 'No-show';

  @override
  String get statusRequested => 'Requested';

  @override
  String get statusUpdateApp => 'Update the app';

  @override
  String get staySignedIn => 'Stay signed in';

  @override
  String staysBooked(String hour) {
    return '$hour stays booked';
  }

  @override
  String stepOf(int at, int all) {
    return '$at of $all';
  }

  @override
  String steps(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n steps',
      one: '1 step',
    );
    return '$_temp0';
  }

  @override
  String get stepsLabel => 'Steps';

  @override
  String get systemLanguage => 'System';

  @override
  String get tabClients => 'Clients';

  @override
  String get tabHome => 'Home';

  @override
  String get tabHours => 'Hours';

  @override
  String get tabSchedule => 'Schedule';

  @override
  String get tabToday => 'Today';

  @override
  String get talkAboutNext =>
      'Talk about the next sessions when it suits you both.';

  @override
  String get tapInvite =>
      'A link is shown only once. To share again, tap an invite, cancel it and make a new one.';

  @override
  String get tapSetToType => 'Tap a set to type the load and the reps.';

  @override
  String get tapToRequest => 'Tap to request';

  @override
  String get thisPhone => 'This phone';

  @override
  String get thisUsedNone => 'This used no session.';

  @override
  String get thisUsedOne => 'This used 1 session.';

  @override
  String get thisWeek => 'This week';

  @override
  String get tickSets => 'Tap a set to tick it.';

  @override
  String get time => 'Time';

  @override
  String get timezone => 'Timezone';

  @override
  String get tip => 'Tip';

  @override
  String get to => 'To';

  @override
  String get today => 'Today';

  @override
  String get todaysSolo => 'Today\'s solo plan';

  @override
  String get trainAlone => 'Train on your own';

  @override
  String trainerCancelLead(String name) {
    return '$name gets a notice. No session is used.';
  }

  @override
  String get trainerCancelTitle => 'Cancel this session?';

  @override
  String trainerCancelled(String name) {
    return '$name cancelled. This uses no session.';
  }

  @override
  String trainerKnowsComing(String name) {
    return '$name knows you are coming.';
  }

  @override
  String trainerKnowsToo(String name) {
    return '$name knows too';
  }

  @override
  String get trainerSendsInvite => 'Your trainer sends the invite.';

  @override
  String get trendAfterThree => 'A trend shows after three sessions.';

  @override
  String trendLabel(String first, String last) {
    return 'Load over time, from $first kg to $last kg';
  }

  @override
  String get tryAgain => 'Try again';

  @override
  String get turnOnReminders => 'Turn on reminders';

  @override
  String get unsentLead =>
      'Some session logs on this phone are not sent yet. Signing out deletes them.';

  @override
  String get unsentTitle => 'Not sent yet';

  @override
  String get upcoming => 'Upcoming';

  @override
  String get updates => 'Updates';

  @override
  String get updatesLead => 'Each row opens what it is about.';

  @override
  String get updatesSub => 'Requests and confirmations';

  @override
  String useName(String name) {
    return 'Use \"$name\"';
  }

  @override
  String get useOnline => 'Use the online log';

  @override
  String get usesNone => 'Uses no session';

  @override
  String get usesOne => 'Uses 1 session';

  @override
  String validUntil(String day) {
    return 'Valid until $day';
  }

  @override
  String validUntilDot(String day) {
    return 'Valid until $day.';
  }

  @override
  String validUntilNewest(String day) {
    return 'Valid until $day. Newest change first.';
  }

  @override
  String get validUntilOptional => 'Valid until (optional)';

  @override
  String waitingCount(int n) {
    return 'Waiting to join ($n)';
  }

  @override
  String waitingFor(String name) {
    return 'Waiting for $name';
  }

  @override
  String get waitingForYou => 'Waiting for your answer';

  @override
  String waitingLead(String day, String name) {
    return '$day. $name will confirm or decline.';
  }

  @override
  String get waitingLead2 => 'These people have not opened their invite yet.';

  @override
  String get waitingToJoin => 'Waiting to join';

  @override
  String get waive => 'Waive this session';

  @override
  String wantsToMove(String name) {
    return '$name wants to move';
  }

  @override
  String get weeklyTemplate => 'Weekly hours';

  @override
  String get weeklyTemplateLead =>
      'Clients can request these hours after you save.';

  @override
  String get welcomeLead =>
      'See open hours, keep a fixed week, and read every session after it happens.';

  @override
  String get welcomeTitle => 'Your week, with your trainer.';

  @override
  String get whatIsWrong => 'What is wrong?';

  @override
  String get whatIsWrongHint => 'I did not train that day';

  @override
  String get whereYouTrain => 'Where you train';

  @override
  String get whichLog => 'Which log is right?';

  @override
  String get whichLogLead => 'This log was changed on another phone.';

  @override
  String get whoCancelsWhen => 'When a cancel counts';

  @override
  String get willCount => 'This session will count';

  @override
  String willCountLead(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other:
          'It starts in less than $n hours. If you cancel now, it still uses 1 session.',
      one: 'It starts in less than 1 hour. If you cancel now, it still uses 1 session.',
    );
    return '$_temp0';
  }

  @override
  String get willNotCount => 'This session will not count';

  @override
  String willNotCountLead(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other:
          'It starts in more than $n hours, so you can cancel without using a session.',
      one: 'It starts in more than 1 hour, so you can cancel without using a session.',
      zero: 'You can cancel until it starts without using a session.',
    );
    return '$_temp0';
  }

  @override
  String get workoutNotes => 'Workout notes';

  @override
  String get worksOnce => 'Works once. Expires in 7 days.';

  @override
  String get writeHours => 'Write hours such as 07:00.';

  @override
  String get writeWhatIsWrong => 'Write what is wrong.';

  @override
  String writtenBy(String name) {
    return 'Written by $name. You cannot edit this.';
  }

  @override
  String writtenByAt(String name, String when) {
    return 'Written by $name. Edited $when. You cannot edit this.';
  }

  @override
  String get wrongLogin => 'The email or the password is not right.';

  @override
  String get wrongPassword => 'The current password is not right.';

  @override
  String get youAndTrainer => 'You and your trainer';

  @override
  String get youAreComing => 'You are coming';

  @override
  String get youChooseWhoSees => 'You choose who sees';

  @override
  String get yourAccount => 'Your account';

  @override
  String get yourAccountLead =>
      'Trainer or manager. No menu until your center invites you.';

  @override
  String get yourCenters => 'Your centers';

  @override
  String get yourCentersLead =>
      'Each center has its own week, history and trainer.';

  @override
  String get yourClients => 'Your clients';

  @override
  String get yourName => 'Your name';

  @override
  String get yourTrainer => 'Your trainer';

  @override
  String get yourWork => 'Your work';

  @override
  String get yours => 'Yours';
}
