import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_id.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('id'),
  ];

  /// No description provided for @accountReady.
  ///
  /// In en, this message translates to:
  /// **'Account ready'**
  String get accountReady;

  /// No description provided for @accountReadyLead.
  ///
  /// In en, this message translates to:
  /// **'No center has invited you yet. There is no menu until a trainer, a manager or a center sends you a link or a code.'**
  String get accountReadyLead;

  /// No description provided for @add.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get add;

  /// No description provided for @addBalanceLater.
  ///
  /// In en, this message translates to:
  /// **'You can set the balance after the client joins.'**
  String get addBalanceLater;

  /// No description provided for @addClient.
  ///
  /// In en, this message translates to:
  /// **'Add client'**
  String get addClient;

  /// No description provided for @addClientLead.
  ///
  /// In en, this message translates to:
  /// **'Name the client. You get a link to send to them.'**
  String get addClientLead;

  /// No description provided for @addCount.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{Add 1 session} other{Add {n} sessions}}'**
  String addCount(int n);

  /// No description provided for @addExercise.
  ///
  /// In en, this message translates to:
  /// **'Add exercise'**
  String get addExercise;

  /// No description provided for @addFirstExercise.
  ///
  /// In en, this message translates to:
  /// **'Add first exercise'**
  String get addFirstExercise;

  /// No description provided for @addFromLibrary.
  ///
  /// In en, this message translates to:
  /// **'Add from library'**
  String get addFromLibrary;

  /// No description provided for @addHours.
  ///
  /// In en, this message translates to:
  /// **'Add hours'**
  String get addHours;

  /// No description provided for @addSessions.
  ///
  /// In en, this message translates to:
  /// **'Add sessions'**
  String get addSessions;

  /// No description provided for @addSessionsLead.
  ///
  /// In en, this message translates to:
  /// **'{left} now. {name} sees this in the balance.'**
  String addSessionsLead(String left, String name);

  /// No description provided for @addToDay.
  ///
  /// In en, this message translates to:
  /// **'Add to this day'**
  String get addToDay;

  /// No description provided for @addToLog.
  ///
  /// In en, this message translates to:
  /// **'Add to log'**
  String get addToLog;

  /// No description provided for @alertChanges.
  ///
  /// In en, this message translates to:
  /// **'Changes'**
  String get alertChanges;

  /// No description provided for @alertChangesSub.
  ///
  /// In en, this message translates to:
  /// **'A session is moved, cancelled or covered'**
  String get alertChangesSub;

  /// No description provided for @alertRequests.
  ///
  /// In en, this message translates to:
  /// **'Requests'**
  String get alertRequests;

  /// No description provided for @alertRequestsSub.
  ///
  /// In en, this message translates to:
  /// **'A request, and the answer to it'**
  String get alertRequestsSub;

  /// No description provided for @alerts.
  ///
  /// In en, this message translates to:
  /// **'Alerts'**
  String get alerts;

  /// No description provided for @alertsLead.
  ///
  /// In en, this message translates to:
  /// **'Choose which alerts your phone shows.'**
  String get alertsLead;

  /// No description provided for @alertsLeadShort.
  ///
  /// In en, this message translates to:
  /// **'Requests and changes'**
  String get alertsLeadShort;

  /// No description provided for @allSetsDone.
  ///
  /// In en, this message translates to:
  /// **'All sets done'**
  String get allSetsDone;

  /// No description provided for @alreadyBooked.
  ///
  /// In en, this message translates to:
  /// **'Already booked'**
  String get alreadyBooked;

  /// No description provided for @alreadyLogged.
  ///
  /// In en, this message translates to:
  /// **'{name} already logged it'**
  String alreadyLogged(String name);

  /// No description provided for @alreadyLoggedLead.
  ///
  /// In en, this message translates to:
  /// **'Changing the plan does not change what was logged.'**
  String get alreadyLoggedLead;

  /// No description provided for @answerBy.
  ///
  /// In en, this message translates to:
  /// **'Answer by {when}, or {hour} stays booked.'**
  String answerBy(String when, String hour);

  /// No description provided for @askAboutPain.
  ///
  /// In en, this message translates to:
  /// **'Ask {name} about pain or limits before you start.'**
  String askAboutPain(String name);

  /// No description provided for @askDelete.
  ///
  /// In en, this message translates to:
  /// **'Ask to delete my account'**
  String get askDelete;

  /// No description provided for @askFor.
  ///
  /// In en, this message translates to:
  /// **'Ask for {hour}'**
  String askFor(String hour);

  /// No description provided for @askNewLink.
  ///
  /// In en, this message translates to:
  /// **'Ask for a new link'**
  String get askNewLink;

  /// No description provided for @askedFor.
  ///
  /// In en, this message translates to:
  /// **'Asked for'**
  String get askedFor;

  /// No description provided for @askedLate.
  ///
  /// In en, this message translates to:
  /// **'Asked after your cancel limit. Moving it does not use a session.'**
  String get askedLate;

  /// No description provided for @asksFor.
  ///
  /// In en, this message translates to:
  /// **'You asked for {hour}'**
  String asksFor(String hour);

  /// No description provided for @assignDay.
  ///
  /// In en, this message translates to:
  /// **'Assign this day'**
  String get assignDay;

  /// No description provided for @assignLead.
  ///
  /// In en, this message translates to:
  /// **'Separate from a booked session. {name} trains alone.'**
  String assignLead(String name);

  /// No description provided for @assignSolo.
  ///
  /// In en, this message translates to:
  /// **'Assign a solo day'**
  String get assignSolo;

  /// No description provided for @back.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get back;

  /// No description provided for @backToHours.
  ///
  /// In en, this message translates to:
  /// **'Back to open hours'**
  String get backToHours;

  /// No description provided for @backToLogIn.
  ///
  /// In en, this message translates to:
  /// **'Back to log in'**
  String get backToLogIn;

  /// No description provided for @backToPlan.
  ///
  /// In en, this message translates to:
  /// **'Back to the plan'**
  String get backToPlan;

  /// No description provided for @backToProfile.
  ///
  /// In en, this message translates to:
  /// **'Back to profile'**
  String get backToProfile;

  /// No description provided for @backToSchedule.
  ///
  /// In en, this message translates to:
  /// **'Back to schedule'**
  String get backToSchedule;

  /// No description provided for @backToWeek.
  ///
  /// In en, this message translates to:
  /// **'Back to this week'**
  String get backToWeek;

  /// No description provided for @balance.
  ///
  /// In en, this message translates to:
  /// **'Balance'**
  String get balance;

  /// No description provided for @balanceGoes.
  ///
  /// In en, this message translates to:
  /// **'Balance goes from {from} to {to}'**
  String balanceGoes(int from, int to);

  /// No description provided for @bestLoad.
  ///
  /// In en, this message translates to:
  /// **'Best {load} kg'**
  String bestLoad(String load);

  /// No description provided for @bestOf.
  ///
  /// In en, this message translates to:
  /// **'{name}, best {load} kg'**
  String bestOf(String name, String load);

  /// No description provided for @bookedNow.
  ///
  /// In en, this message translates to:
  /// **'Booked now'**
  String get bookedNow;

  /// No description provided for @bookedSessions.
  ///
  /// In en, this message translates to:
  /// **'Booked sessions'**
  String get bookedSessions;

  /// No description provided for @byPerson.
  ///
  /// In en, this message translates to:
  /// **'{day}, by {name}'**
  String byPerson(String day, String name);

  /// No description provided for @canStillBook.
  ///
  /// In en, this message translates to:
  /// **'You can still book'**
  String get canStillBook;

  /// No description provided for @canWaiveLater.
  ///
  /// In en, this message translates to:
  /// **'You can waive a missed session later.'**
  String get canWaiveLater;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @cancelAndUse.
  ///
  /// In en, this message translates to:
  /// **'Cancel and use 1 session'**
  String get cancelAndUse;

  /// No description provided for @cancelFreeWaiting.
  ///
  /// In en, this message translates to:
  /// **'You asked to move in time, so cancelling is free until {name} answers.'**
  String cancelFreeWaiting(String name);

  /// No description provided for @cancelInvite.
  ///
  /// In en, this message translates to:
  /// **'Cancel this invite'**
  String get cancelInvite;

  /// No description provided for @cancelRequest.
  ///
  /// In en, this message translates to:
  /// **'Cancel request'**
  String get cancelRequest;

  /// No description provided for @cancelRequestLead.
  ///
  /// In en, this message translates to:
  /// **'It is not confirmed yet, so it uses no session.'**
  String get cancelRequestLead;

  /// No description provided for @cancelRequestTitle.
  ///
  /// In en, this message translates to:
  /// **'Cancel this request?'**
  String get cancelRequestTitle;

  /// No description provided for @cancelSession.
  ///
  /// In en, this message translates to:
  /// **'Cancel session'**
  String get cancelSession;

  /// No description provided for @cancelledLead.
  ///
  /// In en, this message translates to:
  /// **'{when} is open again. {name} gets a notice.'**
  String cancelledLead(String when, String name);

  /// No description provided for @centerCodeNeedsLogin.
  ///
  /// In en, this message translates to:
  /// **'A code from a center needs your account. Log in to use it.'**
  String get centerCodeNeedsLogin;

  /// No description provided for @change.
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get change;

  /// No description provided for @changeDate.
  ///
  /// In en, this message translates to:
  /// **'Change date'**
  String get changeDate;

  /// No description provided for @changeIt.
  ///
  /// In en, this message translates to:
  /// **'Change it'**
  String get changeIt;

  /// No description provided for @changePassword.
  ///
  /// In en, this message translates to:
  /// **'Change password'**
  String get changePassword;

  /// No description provided for @changePasswordLead.
  ///
  /// In en, this message translates to:
  /// **'Your other phones are signed out within an hour.'**
  String get changePasswordLead;

  /// No description provided for @changePlan.
  ///
  /// In en, this message translates to:
  /// **'Change the plan'**
  String get changePlan;

  /// No description provided for @checkAgain.
  ///
  /// In en, this message translates to:
  /// **'{day}. Is it still right?'**
  String checkAgain(String day);

  /// No description provided for @checkCount.
  ///
  /// In en, this message translates to:
  /// **'Enter a number of sessions, up to 500.'**
  String get checkCount;

  /// No description provided for @checkEmail.
  ///
  /// In en, this message translates to:
  /// **'Enter your email address.'**
  String get checkEmail;

  /// No description provided for @checkEntry.
  ///
  /// In en, this message translates to:
  /// **'Check the entry. Old entries always stay.'**
  String get checkEntry;

  /// No description provided for @checkLoad.
  ///
  /// In en, this message translates to:
  /// **'Enter a load in kg, such as 52.5.'**
  String get checkLoad;

  /// No description provided for @checkReps.
  ///
  /// In en, this message translates to:
  /// **'Enter reps from 1 to 100.'**
  String get checkReps;

  /// No description provided for @checkYourEmail.
  ///
  /// In en, this message translates to:
  /// **'Check your email'**
  String get checkYourEmail;

  /// No description provided for @chipComing.
  ///
  /// In en, this message translates to:
  /// **'Coming'**
  String get chipComing;

  /// No description provided for @chipCover.
  ///
  /// In en, this message translates to:
  /// **'Cover'**
  String get chipCover;

  /// No description provided for @chooseAnother.
  ///
  /// In en, this message translates to:
  /// **'Choose another movement'**
  String get chooseAnother;

  /// No description provided for @chooseEntry.
  ///
  /// In en, this message translates to:
  /// **'Tap the entry that is wrong'**
  String get chooseEntry;

  /// No description provided for @chooseHour.
  ///
  /// In en, this message translates to:
  /// **'Choose an hour'**
  String get chooseHour;

  /// No description provided for @chooseMovement.
  ///
  /// In en, this message translates to:
  /// **'Choose this movement'**
  String get chooseMovement;

  /// No description provided for @chooseUse.
  ///
  /// In en, this message translates to:
  /// **'Choose how you use Weekset.'**
  String get chooseUse;

  /// No description provided for @clientHas.
  ///
  /// In en, this message translates to:
  /// **'{name}: {left}'**
  String clientHas(String name, String left);

  /// No description provided for @clientName.
  ///
  /// In en, this message translates to:
  /// **'Client name'**
  String get clientName;

  /// No description provided for @clientNowHas.
  ///
  /// In en, this message translates to:
  /// **'{name} now: {left}.'**
  String clientNowHas(String name, String left);

  /// No description provided for @clientSentNote.
  ///
  /// In en, this message translates to:
  /// **'{name} sent a note'**
  String clientSentNote(String name);

  /// No description provided for @clientWrote.
  ///
  /// In en, this message translates to:
  /// **'Client: {note}'**
  String clientWrote(String note);

  /// No description provided for @clients.
  ///
  /// In en, this message translates to:
  /// **'Clients'**
  String get clients;

  /// No description provided for @clientsLead.
  ///
  /// In en, this message translates to:
  /// **'The people you train.'**
  String get clientsLead;

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// No description provided for @closedThisDate.
  ///
  /// In en, this message translates to:
  /// **'Closed this date'**
  String get closedThisDate;

  /// No description provided for @confirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get confirm;

  /// No description provided for @confirmAll.
  ///
  /// In en, this message translates to:
  /// **'Confirm all'**
  String get confirmAll;

  /// No description provided for @confirmMove.
  ///
  /// In en, this message translates to:
  /// **'Confirm move'**
  String get confirmMove;

  /// No description provided for @confirmOrDecline.
  ///
  /// In en, this message translates to:
  /// **'Confirm or decline'**
  String get confirmOrDecline;

  /// No description provided for @continueLabel.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get continueLabel;

  /// No description provided for @continueWithApple.
  ///
  /// In en, this message translates to:
  /// **'Continue with Apple'**
  String get continueWithApple;

  /// No description provided for @continueWithEmail.
  ///
  /// In en, this message translates to:
  /// **'Continue with email'**
  String get continueWithEmail;

  /// No description provided for @continueWithGoogle.
  ///
  /// In en, this message translates to:
  /// **'Continue with Google'**
  String get continueWithGoogle;

  /// No description provided for @copied.
  ///
  /// In en, this message translates to:
  /// **'Copied.'**
  String get copied;

  /// No description provided for @copyMessage.
  ///
  /// In en, this message translates to:
  /// **'Copy the message'**
  String get copyMessage;

  /// No description provided for @correctBalance.
  ///
  /// In en, this message translates to:
  /// **'Correct the balance'**
  String get correctBalance;

  /// No description provided for @correctLead.
  ///
  /// In en, this message translates to:
  /// **'Old entries stay. {name} sees the correction and your note.'**
  String correctLead(String name);

  /// No description provided for @correctionHint.
  ///
  /// In en, this message translates to:
  /// **'Mon 21 Dec was counted by mistake'**
  String get correctionHint;

  /// No description provided for @coverFor.
  ///
  /// In en, this message translates to:
  /// **'Cover for {name}'**
  String coverFor(String name);

  /// No description provided for @coverLead.
  ///
  /// In en, this message translates to:
  /// **'{name} cannot come. Cancelling uses no session.'**
  String coverLead(String name);

  /// No description provided for @coverMayNotRead.
  ///
  /// In en, this message translates to:
  /// **'Cannot read your goal and limits'**
  String get coverMayNotRead;

  /// No description provided for @coverMayRead.
  ///
  /// In en, this message translates to:
  /// **'Can read your goal and limits'**
  String get coverMayRead;

  /// No description provided for @coverOnce.
  ///
  /// In en, this message translates to:
  /// **'You cover this one session'**
  String get coverOnce;

  /// No description provided for @coverSharedLead.
  ///
  /// In en, this message translates to:
  /// **'Cover for {name}. Access ends 24 hours after the session.'**
  String coverSharedLead(String name);

  /// No description provided for @coverTrains.
  ///
  /// In en, this message translates to:
  /// **'{name} trains you'**
  String coverTrains(String name);

  /// No description provided for @createAccount.
  ///
  /// In en, this message translates to:
  /// **'Create account'**
  String get createAccount;

  /// No description provided for @createInvite.
  ///
  /// In en, this message translates to:
  /// **'Create invite'**
  String get createInvite;

  /// No description provided for @currentPassword.
  ///
  /// In en, this message translates to:
  /// **'Current password'**
  String get currentPassword;

  /// No description provided for @dataAndDeletion.
  ///
  /// In en, this message translates to:
  /// **'Data and account deletion'**
  String get dataAndDeletion;

  /// No description provided for @datesLeftOut.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 date was left out. Tap it to pick another hour.} other{{n} dates were left out. Tap one to pick another hour.}}'**
  String datesLeftOut(int n);

  /// No description provided for @datesSent.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 date sent} other{{n} dates sent}}'**
  String datesSent(int n);

  /// No description provided for @dayHoursLead.
  ///
  /// In en, this message translates to:
  /// **'These hours repeat every week.'**
  String get dayHoursLead;

  /// No description provided for @dayOpenCount.
  ///
  /// In en, this message translates to:
  /// **'{day}, {n} open'**
  String dayOpenCount(String day, int n);

  /// No description provided for @dayWith.
  ///
  /// In en, this message translates to:
  /// **'{day} with {name}.'**
  String dayWith(String day, String name);

  /// No description provided for @days.
  ///
  /// In en, this message translates to:
  /// **'Days'**
  String get days;

  /// No description provided for @decline.
  ///
  /// In en, this message translates to:
  /// **'Decline'**
  String get decline;

  /// No description provided for @declineAll.
  ///
  /// In en, this message translates to:
  /// **'Decline all'**
  String get declineAll;

  /// No description provided for @deleteLead.
  ///
  /// In en, this message translates to:
  /// **'We remove your account after we check the request.'**
  String get deleteLead;

  /// No description provided for @deleteSentLead.
  ///
  /// In en, this message translates to:
  /// **'We will check it. Your account stays open until then.'**
  String get deleteSentLead;

  /// No description provided for @deleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete your account?'**
  String get deleteTitle;

  /// No description provided for @didClientTrain.
  ///
  /// In en, this message translates to:
  /// **'Did {name} train?'**
  String didClientTrain(String name);

  /// No description provided for @didClientTrainLead.
  ///
  /// In en, this message translates to:
  /// **'The start time has passed. Fill in the session log, or mark that {name} did not come.'**
  String didClientTrainLead(String name);

  /// No description provided for @didNotLoad.
  ///
  /// In en, this message translates to:
  /// **'This did not load'**
  String get didNotLoad;

  /// No description provided for @didTheyTrain.
  ///
  /// In en, this message translates to:
  /// **'Did they train?'**
  String get didTheyTrain;

  /// No description provided for @done.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get done;

  /// No description provided for @doneBefore.
  ///
  /// In en, this message translates to:
  /// **'Done before'**
  String get doneBefore;

  /// No description provided for @dropRequest.
  ///
  /// In en, this message translates to:
  /// **'Drop the request'**
  String get dropRequest;

  /// No description provided for @duplicateSet.
  ///
  /// In en, this message translates to:
  /// **'Duplicate last set'**
  String get duplicateSet;

  /// No description provided for @earlyCancel.
  ///
  /// In en, this message translates to:
  /// **'Early cancel'**
  String get earlyCancel;

  /// No description provided for @editName.
  ///
  /// In en, this message translates to:
  /// **'Edit name'**
  String get editName;

  /// No description provided for @eitherUsesOne.
  ///
  /// In en, this message translates to:
  /// **'Either choice uses 1 session, so {from} becomes {to}. You can waive a missed session later.'**
  String eitherUsesOne(int from, int to);

  /// No description provided for @email.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get email;

  /// No description provided for @emailStays.
  ///
  /// In en, this message translates to:
  /// **'Email stays {email}.'**
  String emailStays(String email);

  /// No description provided for @endAfterStart.
  ///
  /// In en, this message translates to:
  /// **'The end must be after the start.'**
  String get endAfterStart;

  /// No description provided for @enterClientName.
  ///
  /// In en, this message translates to:
  /// **'Enter the client\'s name.'**
  String get enterClientName;

  /// No description provided for @enterCode.
  ///
  /// In en, this message translates to:
  /// **'Enter your code.'**
  String get enterCode;

  /// No description provided for @enterName.
  ///
  /// In en, this message translates to:
  /// **'Enter your name.'**
  String get enterName;

  /// No description provided for @enterTimezone.
  ///
  /// In en, this message translates to:
  /// **'Enter your timezone, such as Asia/Jakarta.'**
  String get enterTimezone;

  /// No description provided for @enterWorkplace.
  ///
  /// In en, this message translates to:
  /// **'Enter the place where you train.'**
  String get enterWorkplace;

  /// No description provided for @entry.
  ///
  /// In en, this message translates to:
  /// **'Entry'**
  String get entry;

  /// No description provided for @errAlreadyJoined.
  ///
  /// In en, this message translates to:
  /// **'You already joined here.'**
  String get errAlreadyJoined;

  /// No description provided for @errBalanceNotStarted.
  ///
  /// In en, this message translates to:
  /// **'Set the opening balance first.'**
  String get errBalanceNotStarted;

  /// No description provided for @errBalanceStarted.
  ///
  /// In en, this message translates to:
  /// **'This balance has started already. Correct it instead.'**
  String get errBalanceStarted;

  /// No description provided for @errCannotCancel.
  ///
  /// In en, this message translates to:
  /// **'This session cannot be cancelled anymore.'**
  String get errCannotCancel;

  /// No description provided for @errCannotMove.
  ///
  /// In en, this message translates to:
  /// **'This session cannot move. Pick another hour.'**
  String get errCannotMove;

  /// No description provided for @errCannotWaive.
  ///
  /// In en, this message translates to:
  /// **'This session does not count, so there is nothing to waive.'**
  String get errCannotWaive;

  /// No description provided for @errAccountNotWaiting.
  ///
  /// In en, this message translates to:
  /// **'No account with this email can join in this role. Ask the person to register first.'**
  String get errAccountNotWaiting;

  /// No description provided for @errChanged.
  ///
  /// In en, this message translates to:
  /// **'This changed meanwhile. Check it again.'**
  String get errChanged;

  /// No description provided for @errCheckFields.
  ///
  /// In en, this message translates to:
  /// **'Something is not filled in right. Check it and try again.'**
  String get errCheckFields;

  /// No description provided for @errChoiceMissing.
  ///
  /// In en, this message translates to:
  /// **'A client still needs a decision.'**
  String get errChoiceMissing;

  /// No description provided for @errClientOnly.
  ///
  /// In en, this message translates to:
  /// **'Only a client account can join a trainer.'**
  String get errClientOnly;

  /// No description provided for @errEmailInUse.
  ///
  /// In en, this message translates to:
  /// **'This email already has an account. Log in instead.'**
  String get errEmailInUse;

  /// No description provided for @errEmailNeeded.
  ///
  /// In en, this message translates to:
  /// **'This way of signing in shares no email. Use another one.'**
  String get errEmailNeeded;

  /// No description provided for @errHasSessions.
  ///
  /// In en, this message translates to:
  /// **'There are still sessions booked.'**
  String get errHasSessions;

  /// No description provided for @errHourBooked.
  ///
  /// In en, this message translates to:
  /// **'Someone booked this hour. Pick another one.'**
  String get errHourBooked;

  /// No description provided for @errInviteInvalid.
  ///
  /// In en, this message translates to:
  /// **'This invite was used or has expired. Ask for a new one.'**
  String get errInviteInvalid;

  /// No description provided for @errLogChanged.
  ///
  /// In en, this message translates to:
  /// **'This log was changed on another phone.'**
  String get errLogChanged;

  /// No description provided for @errMoveClosed.
  ///
  /// In en, this message translates to:
  /// **'The time to answer has passed.'**
  String get errMoveClosed;

  /// No description provided for @errMoveWaiting.
  ///
  /// In en, this message translates to:
  /// **'A move already waits for an answer.'**
  String get errMoveWaiting;

  /// No description provided for @errNoFreeDates.
  ///
  /// In en, this message translates to:
  /// **'Every date is booked or closed.'**
  String get errNoFreeDates;

  /// No description provided for @errNotAllowed.
  ///
  /// In en, this message translates to:
  /// **'You cannot do this here.'**
  String get errNotAllowed;

  /// No description provided for @errNotCovered.
  ///
  /// In en, this message translates to:
  /// **'This session has no cover trainer anymore.'**
  String get errNotCovered;

  /// No description provided for @errNotFound.
  ///
  /// In en, this message translates to:
  /// **'This is not here anymore.'**
  String get errNotFound;

  /// No description provided for @errOffline.
  ///
  /// In en, this message translates to:
  /// **'No connection. Try again when you have a signal.'**
  String get errOffline;

  /// No description provided for @errOtherSignIn.
  ///
  /// In en, this message translates to:
  /// **'This email signs in another way. Use that one.'**
  String get errOtherSignIn;

  /// No description provided for @errSessionNotStarted.
  ///
  /// In en, this message translates to:
  /// **'This session has not started yet.'**
  String get errSessionNotStarted;

  /// No description provided for @errSessionStarted.
  ///
  /// In en, this message translates to:
  /// **'This session has started already.'**
  String get errSessionStarted;

  /// No description provided for @errSignInAgain.
  ///
  /// In en, this message translates to:
  /// **'Log in again.'**
  String get errSignInAgain;

  /// No description provided for @errSoloClosed.
  ///
  /// In en, this message translates to:
  /// **'This day is closed. It could be changed until the end of the next day.'**
  String get errSoloClosed;

  /// No description provided for @errSoloLogged.
  ///
  /// In en, this message translates to:
  /// **'The client logged this day already.'**
  String get errSoloLogged;

  /// No description provided for @errSuspended.
  ///
  /// In en, this message translates to:
  /// **'Your access here is paused.'**
  String get errSuspended;

  /// No description provided for @errTooMany.
  ///
  /// In en, this message translates to:
  /// **'Too many tries. Wait a few minutes.'**
  String get errTooMany;

  /// No description provided for @errTryAgain.
  ///
  /// In en, this message translates to:
  /// **'That did not work. Try again.'**
  String get errTryAgain;

  /// No description provided for @exerciseName.
  ///
  /// In en, this message translates to:
  /// **'Exercise'**
  String get exerciseName;

  /// No description provided for @exercises.
  ///
  /// In en, this message translates to:
  /// **'Exercises'**
  String get exercises;

  /// No description provided for @exercisesCount.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 exercise} other{{n} exercises}}'**
  String exercisesCount(int n);

  /// No description provided for @exercisesDone.
  ///
  /// In en, this message translates to:
  /// **'{done} of {all} exercises done'**
  String exercisesDone(int done, int all);

  /// No description provided for @exercisesLead.
  ///
  /// In en, this message translates to:
  /// **'The last load and the best load of each exercise.'**
  String get exercisesLead;

  /// No description provided for @expiresIn.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{Expires in 1 day} other{Expires in {n} days}}'**
  String expiresIn(int n);

  /// No description provided for @expiresToday.
  ///
  /// In en, this message translates to:
  /// **'Expires today'**
  String get expiresToday;

  /// No description provided for @expiresTomorrow.
  ///
  /// In en, this message translates to:
  /// **'Expires tomorrow'**
  String get expiresTomorrow;

  /// No description provided for @finishDay.
  ///
  /// In en, this message translates to:
  /// **'Finish this day'**
  String get finishDay;

  /// No description provided for @finishSession.
  ///
  /// In en, this message translates to:
  /// **'Finish session'**
  String get finishSession;

  /// No description provided for @first.
  ///
  /// In en, this message translates to:
  /// **'First'**
  String get first;

  /// No description provided for @fixedWeek.
  ///
  /// In en, this message translates to:
  /// **'Fixed week'**
  String get fixedWeek;

  /// No description provided for @fixedWeekAllSent.
  ///
  /// In en, this message translates to:
  /// **'Your trainer confirms them. You see the answer in your updates.'**
  String get fixedWeekAllSent;

  /// No description provided for @fixedWeekAsked.
  ///
  /// In en, this message translates to:
  /// **'{days} at {hour}. {n, plural, =1{1 date} other{{n} dates}} in 8 weeks.'**
  String fixedWeekAsked(String days, String hour, int n);

  /// No description provided for @fixedWeekDates.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{Fixed week, 1 date} other{Fixed week, {n} dates}}'**
  String fixedWeekDates(int n);

  /// No description provided for @fixedWeekHint.
  ///
  /// In en, this message translates to:
  /// **'You can move or cancel one date. The other dates stay.'**
  String get fixedWeekHint;

  /// No description provided for @fixedWeekLead.
  ///
  /// In en, this message translates to:
  /// **'{hour} for the next 8 weeks. Your trainer confirms.'**
  String fixedWeekLead(String hour);

  /// No description provided for @fixedWeekOn.
  ///
  /// In en, this message translates to:
  /// **'Fixed week: {days} at {hour}.'**
  String fixedWeekOn(String days, String hour);

  /// No description provided for @forgotPassword.
  ///
  /// In en, this message translates to:
  /// **'Forgot password?'**
  String get forgotPassword;

  /// No description provided for @freeUntil.
  ///
  /// In en, this message translates to:
  /// **'Cancel for free until'**
  String get freeUntil;

  /// No description provided for @from.
  ///
  /// In en, this message translates to:
  /// **'From'**
  String get from;

  /// No description provided for @fromTo.
  ///
  /// In en, this message translates to:
  /// **'{first} kg to {last} kg'**
  String fromTo(String first, String last);

  /// No description provided for @getReminder.
  ///
  /// In en, this message translates to:
  /// **'Get a reminder?'**
  String get getReminder;

  /// No description provided for @getReminderLead.
  ///
  /// In en, this message translates to:
  /// **'One day before and two hours before each session. Only the hour and your trainer\'s name are shown.'**
  String get getReminderLead;

  /// No description provided for @goal.
  ///
  /// In en, this message translates to:
  /// **'Goal'**
  String get goal;

  /// No description provided for @goalAndLimits.
  ///
  /// In en, this message translates to:
  /// **'Goal and limits'**
  String get goalAndLimits;

  /// No description provided for @goalHint.
  ///
  /// In en, this message translates to:
  /// **'Squat 60 kg by April'**
  String get goalHint;

  /// No description provided for @goalLeadClient.
  ///
  /// In en, this message translates to:
  /// **'For you and {name}. A cover trainer needs your yes. You can skip it.'**
  String goalLeadClient(String name);

  /// No description provided for @goalLeadTrainer.
  ///
  /// In en, this message translates to:
  /// **'For you and {name}. A cover trainer needs a yes from {name}.'**
  String goalLeadTrainer(String name);

  /// No description provided for @goodAfternoon.
  ///
  /// In en, this message translates to:
  /// **'Good afternoon, {name}'**
  String goodAfternoon(String name);

  /// No description provided for @goodEvening.
  ///
  /// In en, this message translates to:
  /// **'Good evening, {name}'**
  String goodEvening(String name);

  /// No description provided for @goodMorning.
  ///
  /// In en, this message translates to:
  /// **'Good morning, {name}'**
  String goodMorning(String name);

  /// No description provided for @hasToConfirm.
  ///
  /// In en, this message translates to:
  /// **'{name} has to confirm'**
  String hasToConfirm(String name);

  /// No description provided for @hasYourNote.
  ///
  /// In en, this message translates to:
  /// **'{name} has your note'**
  String hasYourNote(String name);

  /// No description provided for @haveAccount.
  ///
  /// In en, this message translates to:
  /// **'I already have an account'**
  String get haveAccount;

  /// No description provided for @haveCode.
  ///
  /// In en, this message translates to:
  /// **'I have a code'**
  String get haveCode;

  /// No description provided for @history.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get history;

  /// No description provided for @historyEmpty.
  ///
  /// In en, this message translates to:
  /// **'Sessions appear after your trainer writes them.'**
  String get historyEmpty;

  /// No description provided for @hourIsOpen.
  ///
  /// In en, this message translates to:
  /// **'This hour is open. Your trainer confirms it.'**
  String get hourIsOpen;

  /// No description provided for @hourIsYours.
  ///
  /// In en, this message translates to:
  /// **'{hour} is yours'**
  String hourIsYours(String hour);

  /// No description provided for @hoursBefore.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =0{Until the session starts} =1{1 hour before the start} other{{n} hours before the start}}'**
  String hoursBefore(int n);

  /// No description provided for @hoursOverlap.
  ///
  /// In en, this message translates to:
  /// **'These hours overlap.'**
  String get hoursOverlap;

  /// No description provided for @hoursPublished.
  ///
  /// In en, this message translates to:
  /// **'Your hours are published.'**
  String get hoursPublished;

  /// No description provided for @hoursShort.
  ///
  /// In en, this message translates to:
  /// **'{n} h'**
  String hoursShort(int n);

  /// No description provided for @imComing.
  ///
  /// In en, this message translates to:
  /// **'I\'m coming'**
  String get imComing;

  /// No description provided for @inOneWeek.
  ///
  /// In en, this message translates to:
  /// **'In less than a week.'**
  String get inOneWeek;

  /// No description provided for @inWeeks.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{In 1 week.} other{In {n} weeks.}}'**
  String inWeeks(int n);

  /// No description provided for @inviteCode.
  ///
  /// In en, this message translates to:
  /// **'Invite link or code'**
  String get inviteCode;

  /// No description provided for @inviteMessage.
  ///
  /// In en, this message translates to:
  /// **'Join me on Weekset to book sessions and see your balance: {link}'**
  String inviteMessage(String link);

  /// No description provided for @inviteMessageCode.
  ///
  /// In en, this message translates to:
  /// **'Join me on Weekset. Open the app, tap Create account, then Client, and paste this whole message: {code}'**
  String inviteMessageCode(String code);

  /// No description provided for @inviteReady.
  ///
  /// In en, this message translates to:
  /// **'Invite ready'**
  String get inviteReady;

  /// No description provided for @inviteReadyLead.
  ///
  /// In en, this message translates to:
  /// **'Send it to {name}. You see it only once.'**
  String inviteReadyLead(String name);

  /// No description provided for @inviteUsed.
  ///
  /// In en, this message translates to:
  /// **'This invite was already used, or it has expired.'**
  String get inviteUsed;

  /// No description provided for @inviteUsedNext.
  ///
  /// In en, this message translates to:
  /// **'Message your trainer and ask for another invite. If you already joined, log in.'**
  String get inviteUsedNext;

  /// No description provided for @isConfirmed.
  ///
  /// In en, this message translates to:
  /// **'Confirmed.'**
  String get isConfirmed;

  /// No description provided for @isDeclined.
  ///
  /// In en, this message translates to:
  /// **'Declined.'**
  String get isDeclined;

  /// No description provided for @isNew.
  ///
  /// In en, this message translates to:
  /// **'New'**
  String get isNew;

  /// No description provided for @isOff.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get isOff;

  /// No description provided for @isOn.
  ///
  /// In en, this message translates to:
  /// **'On'**
  String get isOn;

  /// No description provided for @join.
  ///
  /// In en, this message translates to:
  /// **'Join'**
  String get join;

  /// No description provided for @joinTrainer.
  ///
  /// In en, this message translates to:
  /// **'Join {name}'**
  String joinTrainer(String name);

  /// No description provided for @joinTrainerConfirm.
  ///
  /// In en, this message translates to:
  /// **'{name} invited you. Join to book sessions and see your balance.'**
  String joinTrainerConfirm(String name);

  /// No description provided for @joinTrainerLead.
  ///
  /// In en, this message translates to:
  /// **'{name} invited you. Create your account to book sessions and see your balance.'**
  String joinTrainerLead(String name);

  /// No description provided for @joinWithCode.
  ///
  /// In en, this message translates to:
  /// **'Join with an invite'**
  String get joinWithCode;

  /// No description provided for @joinWithCodeLead.
  ///
  /// In en, this message translates to:
  /// **'Paste the message you got, the link or the code. It works once.'**
  String get joinWithCodeLead;

  /// No description provided for @keepAccount.
  ///
  /// In en, this message translates to:
  /// **'Keep this account'**
  String get keepAccount;

  /// No description provided for @keepBalance.
  ///
  /// In en, this message translates to:
  /// **'Keep the balance'**
  String get keepBalance;

  /// No description provided for @keepHour.
  ///
  /// In en, this message translates to:
  /// **'Keep {hour}'**
  String keepHour(String hour);

  /// No description provided for @keepIt.
  ///
  /// In en, this message translates to:
  /// **'Keep it'**
  String get keepIt;

  /// No description provided for @keepMyAccount.
  ///
  /// In en, this message translates to:
  /// **'Keep my account'**
  String get keepMyAccount;

  /// No description provided for @keepRequest.
  ///
  /// In en, this message translates to:
  /// **'Keep the request'**
  String get keepRequest;

  /// No description provided for @keepSession.
  ///
  /// In en, this message translates to:
  /// **'Keep this session'**
  String get keepSession;

  /// No description provided for @keepThisPhone.
  ///
  /// In en, this message translates to:
  /// **'Keep this phone'**
  String get keepThisPhone;

  /// No description provided for @keptForAccount.
  ///
  /// In en, this message translates to:
  /// **'Kept for your account'**
  String get keptForAccount;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @languageLead.
  ///
  /// In en, this message translates to:
  /// **'Save to change the app\'s language. You stay signed in.'**
  String get languageLead;

  /// No description provided for @lastChecked.
  ///
  /// In en, this message translates to:
  /// **'Last checked'**
  String get lastChecked;

  /// No description provided for @lastLoad.
  ///
  /// In en, this message translates to:
  /// **'last {load}'**
  String lastLoad(String load);

  /// No description provided for @lastSession.
  ///
  /// In en, this message translates to:
  /// **'Last session'**
  String get lastSession;

  /// No description provided for @lastSessionShared.
  ///
  /// In en, this message translates to:
  /// **'Date, exercises and loads'**
  String get lastSessionShared;

  /// No description provided for @lastTime.
  ///
  /// In en, this message translates to:
  /// **'Last time: {load} kg, {reps} reps.'**
  String lastTime(String load, int reps);

  /// No description provided for @lateFreeLead.
  ///
  /// In en, this message translates to:
  /// **'It starts soon, but a late cancel uses no session here.'**
  String get lateFreeLead;

  /// No description provided for @lateMoveLead.
  ///
  /// In en, this message translates to:
  /// **'This is late: {n, plural, =1{{name} asks for 1 hour} other{{name} asks for {n} hours}}. You can still ask, and moving uses no session. After a no, cancelling counts as late.'**
  String lateMoveLead(int n, String name);

  /// No description provided for @less.
  ///
  /// In en, this message translates to:
  /// **'Less'**
  String get less;

  /// No description provided for @lessLoad.
  ///
  /// In en, this message translates to:
  /// **'2.5 kg less'**
  String get lessLoad;

  /// No description provided for @library.
  ///
  /// In en, this message translates to:
  /// **'Library'**
  String get library;

  /// No description provided for @libraryLead.
  ///
  /// In en, this message translates to:
  /// **'Loops are short and have no sound.'**
  String get libraryLead;

  /// No description provided for @limits.
  ///
  /// In en, this message translates to:
  /// **'Limits'**
  String get limits;

  /// No description provided for @limitsAskAgain.
  ///
  /// In en, this message translates to:
  /// **'Limits. Written a while ago, ask again'**
  String get limitsAskAgain;

  /// No description provided for @limitsChecked.
  ///
  /// In en, this message translates to:
  /// **'Limits. Checked {day}'**
  String limitsChecked(String day);

  /// No description provided for @limitsHint.
  ///
  /// In en, this message translates to:
  /// **'Left knee, no deep lunges'**
  String get limitsHint;

  /// No description provided for @loadKg.
  ///
  /// In en, this message translates to:
  /// **'Load in kg'**
  String get loadKg;

  /// No description provided for @loading.
  ///
  /// In en, this message translates to:
  /// **'Loading'**
  String get loading;

  /// No description provided for @logAfterStart.
  ///
  /// In en, this message translates to:
  /// **'You can write the log after the session starts.'**
  String get logAfterStart;

  /// No description provided for @logCopied.
  ///
  /// In en, this message translates to:
  /// **'Copied from the last session. Change what is different.'**
  String get logCopied;

  /// No description provided for @logEditLead.
  ///
  /// In en, this message translates to:
  /// **'This log is saved. The client sees your changes.'**
  String get logEditLead;

  /// No description provided for @logIn.
  ///
  /// In en, this message translates to:
  /// **'Log in'**
  String get logIn;

  /// No description provided for @logInLead.
  ///
  /// In en, this message translates to:
  /// **'Use the email you registered.'**
  String get logInLead;

  /// No description provided for @logIsEmpty.
  ///
  /// In en, this message translates to:
  /// **'Add an exercise or a note first.'**
  String get logIsEmpty;

  /// No description provided for @logNote.
  ///
  /// In en, this message translates to:
  /// **'Note'**
  String get logNote;

  /// No description provided for @logNoteHint.
  ///
  /// In en, this message translates to:
  /// **'Hinge slower on the way down'**
  String get logNoteHint;

  /// No description provided for @logSaved.
  ///
  /// In en, this message translates to:
  /// **'Session log saved.'**
  String get logSaved;

  /// No description provided for @logged.
  ///
  /// In en, this message translates to:
  /// **'Logged'**
  String get logged;

  /// No description provided for @logsSent.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 session log was sent.} other{{n} session logs were sent.}}'**
  String logsSent(int n);

  /// No description provided for @loop.
  ///
  /// In en, this message translates to:
  /// **'Loop'**
  String get loop;

  /// No description provided for @loopOf.
  ///
  /// In en, this message translates to:
  /// **'Silent video of {name}'**
  String loopOf(String name);

  /// No description provided for @markNoShow.
  ///
  /// In en, this message translates to:
  /// **'Mark no-show'**
  String get markNoShow;

  /// No description provided for @markedNoShow.
  ///
  /// In en, this message translates to:
  /// **'Marked as no-show'**
  String get markedNoShow;

  /// No description provided for @membershipPaused.
  ///
  /// In en, this message translates to:
  /// **'Membership paused'**
  String get membershipPaused;

  /// No description provided for @membershipPausedLead.
  ///
  /// In en, this message translates to:
  /// **'{center} paused your access. Session notes stay with the center.'**
  String membershipPausedLead(String center);

  /// No description provided for @more.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get more;

  /// No description provided for @moreDates.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 more date, {day}.} other{{n} more dates, until {day}.}}'**
  String moreDates(int n, String day);

  /// No description provided for @moreLoad.
  ///
  /// In en, this message translates to:
  /// **'2.5 kg more'**
  String get moreLoad;

  /// No description provided for @moreSessions.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{One more session} other{{n} more sessions}}'**
  String moreSessions(int n);

  /// No description provided for @move.
  ///
  /// In en, this message translates to:
  /// **'Move'**
  String get move;

  /// No description provided for @moveConfirmedLead.
  ///
  /// In en, this message translates to:
  /// **'{name} said yes. Your old hour is open again.'**
  String moveConfirmedLead(String name);

  /// No description provided for @moveDeclinedLate.
  ///
  /// In en, this message translates to:
  /// **'{name} said no to the new hour. Cancelling now counts as late.'**
  String moveDeclinedLate(String name);

  /// No description provided for @moveDeclinedLead.
  ///
  /// In en, this message translates to:
  /// **'{name} said no to the new hour. You can cancel for free until {when}.'**
  String moveDeclinedLead(String name, String when);

  /// No description provided for @moveFrom.
  ///
  /// In en, this message translates to:
  /// **'Move from {when}'**
  String moveFrom(String when);

  /// No description provided for @moveLead.
  ///
  /// In en, this message translates to:
  /// **'Your {hour} stays booked until {name} answers.'**
  String moveLead(String hour, String name);

  /// No description provided for @moveNoAnswer.
  ///
  /// In en, this message translates to:
  /// **'{name} did not answer in time.'**
  String moveNoAnswer(String name);

  /// No description provided for @moveNoAnswerLate.
  ///
  /// In en, this message translates to:
  /// **'{name} did not answer in time. Cancelling now counts as late.'**
  String moveNoAnswerLate(String name);

  /// No description provided for @moveRequestLead.
  ///
  /// In en, this message translates to:
  /// **'It is not confirmed yet, so your request moves right away.'**
  String get moveRequestLead;

  /// No description provided for @moveUp.
  ///
  /// In en, this message translates to:
  /// **'Move up'**
  String get moveUp;

  /// No description provided for @moveWaitingLead.
  ///
  /// In en, this message translates to:
  /// **'{hour} stays yours. No answer by {when} ends the request.'**
  String moveWaitingLead(String hour, String when);

  /// No description provided for @movements.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 movement} other{{n} movements}}'**
  String movements(int n);

  /// No description provided for @name.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get name;

  /// No description provided for @nameAndEmail.
  ///
  /// In en, this message translates to:
  /// **'Name and email'**
  String get nameAndEmail;

  /// No description provided for @newBalance.
  ///
  /// In en, this message translates to:
  /// **'New balance'**
  String get newBalance;

  /// No description provided for @newCount.
  ///
  /// In en, this message translates to:
  /// **'{n} new'**
  String newCount(int n);

  /// No description provided for @newPassword.
  ///
  /// In en, this message translates to:
  /// **'New password'**
  String get newPassword;

  /// No description provided for @newcomerLead.
  ///
  /// In en, this message translates to:
  /// **'You are signed in as {email}. Choose how you use Weekset.'**
  String newcomerLead(String email);

  /// No description provided for @newestFirst.
  ///
  /// In en, this message translates to:
  /// **'Newest change first.'**
  String get newestFirst;

  /// No description provided for @nextExercise.
  ///
  /// In en, this message translates to:
  /// **'Next exercise'**
  String get nextExercise;

  /// No description provided for @nextIs.
  ///
  /// In en, this message translates to:
  /// **'{name} is next.'**
  String nextIs(String name);

  /// No description provided for @nextOn.
  ///
  /// In en, this message translates to:
  /// **'Next {when}'**
  String nextOn(String when);

  /// No description provided for @nextSessionWith.
  ///
  /// In en, this message translates to:
  /// **'Next session with {name}.'**
  String nextSessionWith(String name);

  /// No description provided for @nextWeek.
  ///
  /// In en, this message translates to:
  /// **'Next week'**
  String get nextWeek;

  /// No description provided for @noAnswerYet.
  ///
  /// In en, this message translates to:
  /// **'No answer yet'**
  String get noAnswerYet;

  /// No description provided for @noCharge.
  ///
  /// In en, this message translates to:
  /// **'Late, but free'**
  String get noCharge;

  /// No description provided for @noClients.
  ///
  /// In en, this message translates to:
  /// **'No clients yet'**
  String get noClients;

  /// No description provided for @noClientsCenter.
  ///
  /// In en, this message translates to:
  /// **'Your center assigns clients to you.'**
  String get noClientsCenter;

  /// No description provided for @noClientsLead.
  ///
  /// In en, this message translates to:
  /// **'Add your first client and share a link.'**
  String get noClientsLead;

  /// No description provided for @noConnection.
  ///
  /// In en, this message translates to:
  /// **'No connection'**
  String get noConnection;

  /// No description provided for @noConnectionLead.
  ///
  /// In en, this message translates to:
  /// **'You stay signed in. Try again when you have a signal.'**
  String get noConnectionLead;

  /// No description provided for @noDate.
  ///
  /// In en, this message translates to:
  /// **'No date'**
  String get noDate;

  /// No description provided for @noDatesSaved.
  ///
  /// In en, this message translates to:
  /// **'No dates saved'**
  String get noDatesSaved;

  /// No description provided for @noDatesSavedLead.
  ///
  /// In en, this message translates to:
  /// **'Every date is booked or closed. Try another time.'**
  String get noDatesSavedLead;

  /// No description provided for @noExercises.
  ///
  /// In en, this message translates to:
  /// **'No exercises logged yet'**
  String get noExercises;

  /// No description provided for @noFixedWeek.
  ///
  /// In en, this message translates to:
  /// **'No fixed week'**
  String get noFixedWeek;

  /// No description provided for @noHours.
  ///
  /// In en, this message translates to:
  /// **'No hours'**
  String get noHours;

  /// No description provided for @noHoursOn.
  ///
  /// In en, this message translates to:
  /// **'No hours on {day}.'**
  String noHoursOn(String day);

  /// No description provided for @noHoursPublished.
  ///
  /// In en, this message translates to:
  /// **'No hours are published yet. They show up here when your trainer opens them.'**
  String get noHoursPublished;

  /// No description provided for @noLogToCopy.
  ///
  /// In en, this message translates to:
  /// **'No earlier log to copy.'**
  String get noLogToCopy;

  /// No description provided for @noLoopYet.
  ///
  /// In en, this message translates to:
  /// **'There is no video for this movement yet.'**
  String get noLoopYet;

  /// No description provided for @noOneBooked.
  ///
  /// In en, this message translates to:
  /// **'No one booked.'**
  String get noOneBooked;

  /// No description provided for @noOpenHours.
  ///
  /// In en, this message translates to:
  /// **'Nothing is open right now'**
  String get noOpenHours;

  /// No description provided for @noOpeningBalance.
  ///
  /// In en, this message translates to:
  /// **'{name} has not entered a starting balance'**
  String noOpeningBalance(String name);

  /// No description provided for @noSessionToday.
  ///
  /// In en, this message translates to:
  /// **'No session today'**
  String get noSessionToday;

  /// No description provided for @noSessionsWeek.
  ///
  /// In en, this message translates to:
  /// **'No sessions this week.'**
  String get noSessionsWeek;

  /// No description provided for @noShowIsFree.
  ///
  /// In en, this message translates to:
  /// **'A log uses 1 session. With your rules, a no-show uses none.'**
  String get noShowIsFree;

  /// No description provided for @noSoloLead.
  ///
  /// In en, this message translates to:
  /// **'Ask {name} if you want exercises for a day you train alone.'**
  String noSoloLead(String name);

  /// No description provided for @noSoloToday.
  ///
  /// In en, this message translates to:
  /// **'No solo plan today'**
  String get noSoloToday;

  /// No description provided for @noTemplateLead.
  ///
  /// In en, this message translates to:
  /// **'Set your weekly hours. Clients can request them after you publish.'**
  String get noTemplateLead;

  /// No description provided for @noUpdates.
  ///
  /// In en, this message translates to:
  /// **'No updates'**
  String get noUpdates;

  /// No description provided for @noUpdatesClient.
  ///
  /// In en, this message translates to:
  /// **'Requests, answers and changes show up here.'**
  String get noUpdatesClient;

  /// No description provided for @noUpdatesTrainer.
  ///
  /// In en, this message translates to:
  /// **'Requests, cancellations and notes show up here.'**
  String get noUpdatesTrainer;

  /// No description provided for @nobodyWaits.
  ///
  /// In en, this message translates to:
  /// **'Nobody is waiting'**
  String get nobodyWaits;

  /// No description provided for @notCounted.
  ///
  /// In en, this message translates to:
  /// **'Not counted yet'**
  String get notCounted;

  /// No description provided for @notCountedLead.
  ///
  /// In en, this message translates to:
  /// **'{name} has not entered a starting balance.'**
  String notCountedLead(String name);

  /// No description provided for @notDone.
  ///
  /// In en, this message translates to:
  /// **'Not done'**
  String get notDone;

  /// No description provided for @notNow.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get notNow;

  /// No description provided for @notOpen.
  ///
  /// In en, this message translates to:
  /// **'Not open'**
  String get notOpen;

  /// No description provided for @notSaved.
  ///
  /// In en, this message translates to:
  /// **'Not saved'**
  String get notSaved;

  /// No description provided for @notStartedTrainer.
  ///
  /// In en, this message translates to:
  /// **'Enter how many sessions {name} has left today.'**
  String notStartedTrainer(String name);

  /// No description provided for @noteFrom.
  ///
  /// In en, this message translates to:
  /// **'Note from {name}'**
  String noteFrom(String name);

  /// No description provided for @noteRequired.
  ///
  /// In en, this message translates to:
  /// **'Write a short note for the client.'**
  String get noteRequired;

  /// No description provided for @noteRequiredLabel.
  ///
  /// In en, this message translates to:
  /// **'Note (required)'**
  String get noteRequiredLabel;

  /// No description provided for @nothingLogged.
  ///
  /// In en, this message translates to:
  /// **'Nothing logged'**
  String get nothingLogged;

  /// No description provided for @nothingPlanned.
  ///
  /// In en, this message translates to:
  /// **'Nothing planned'**
  String get nothingPlanned;

  /// No description provided for @nothingShared.
  ///
  /// In en, this message translates to:
  /// **'Nothing shared'**
  String get nothingShared;

  /// No description provided for @nothingSharedLead.
  ///
  /// In en, this message translates to:
  /// **'Ask {name} about pain or limits before you start.'**
  String nothingSharedLead(String name);

  /// No description provided for @nothingWritten.
  ///
  /// In en, this message translates to:
  /// **'Nothing written yet'**
  String get nothingWritten;

  /// No description provided for @notice.
  ///
  /// In en, this message translates to:
  /// **'Notice'**
  String get notice;

  /// No description provided for @noticeBalanceLow.
  ///
  /// In en, this message translates to:
  /// **'Few sessions left'**
  String get noticeBalanceLow;

  /// No description provided for @noticeBalanceReport.
  ///
  /// In en, this message translates to:
  /// **'Reported a mistake'**
  String get noticeBalanceReport;

  /// No description provided for @noticeBalanceUntil.
  ///
  /// In en, this message translates to:
  /// **'The valid date is near'**
  String get noticeBalanceUntil;

  /// No description provided for @noticeCancelled.
  ///
  /// In en, this message translates to:
  /// **'Session cancelled. The hour is open'**
  String get noticeCancelled;

  /// No description provided for @noticeClientAssigned.
  ///
  /// In en, this message translates to:
  /// **'A new client for you'**
  String get noticeClientAssigned;

  /// No description provided for @noticeConfirmed.
  ///
  /// In en, this message translates to:
  /// **'Session confirmed'**
  String get noticeConfirmed;

  /// No description provided for @noticeCoverAnswered.
  ///
  /// In en, this message translates to:
  /// **'Answered about sharing notes'**
  String get noticeCoverAnswered;

  /// No description provided for @noticeCoverArranged.
  ///
  /// In en, this message translates to:
  /// **'Another trainer takes this session'**
  String get noticeCoverArranged;

  /// No description provided for @noticeCoverAssigned.
  ///
  /// In en, this message translates to:
  /// **'You cover this session'**
  String get noticeCoverAssigned;

  /// No description provided for @noticeCoverEnded.
  ///
  /// In en, this message translates to:
  /// **'You no longer cover this session'**
  String get noticeCoverEnded;

  /// No description provided for @noticeCoverReturned.
  ///
  /// In en, this message translates to:
  /// **'The usual trainer is back'**
  String get noticeCoverReturned;

  /// No description provided for @noticeDeclined.
  ///
  /// In en, this message translates to:
  /// **'Request declined. The hour is open'**
  String get noticeDeclined;

  /// No description provided for @noticeLateCancelled.
  ///
  /// In en, this message translates to:
  /// **'Late cancel'**
  String get noticeLateCancelled;

  /// No description provided for @noticeMoveConfirmed.
  ///
  /// In en, this message translates to:
  /// **'Move confirmed'**
  String get noticeMoveConfirmed;

  /// No description provided for @noticeMoveDeclined.
  ///
  /// In en, this message translates to:
  /// **'Move declined. The old hour stays'**
  String get noticeMoveDeclined;

  /// No description provided for @noticeMoveDropped.
  ///
  /// In en, this message translates to:
  /// **'The move request was dropped'**
  String get noticeMoveDropped;

  /// No description provided for @noticeMoveRequested.
  ///
  /// In en, this message translates to:
  /// **'Wants to move this session'**
  String get noticeMoveRequested;

  /// No description provided for @noticeMoved.
  ///
  /// In en, this message translates to:
  /// **'The request moved to this hour'**
  String get noticeMoved;

  /// No description provided for @noticeNoShow.
  ///
  /// In en, this message translates to:
  /// **'Marked as no-show'**
  String get noticeNoShow;

  /// No description provided for @noticeOther.
  ///
  /// In en, this message translates to:
  /// **'Something changed'**
  String get noticeOther;

  /// No description provided for @noticeRequested.
  ///
  /// In en, this message translates to:
  /// **'Asks for this hour'**
  String get noticeRequested;

  /// No description provided for @noticeSeriesCancelled.
  ///
  /// In en, this message translates to:
  /// **'Fixed week cancelled'**
  String get noticeSeriesCancelled;

  /// No description provided for @noticeSeriesConfirmed.
  ///
  /// In en, this message translates to:
  /// **'Fixed week confirmed'**
  String get noticeSeriesConfirmed;

  /// No description provided for @noticeSeriesDeclined.
  ///
  /// In en, this message translates to:
  /// **'Fixed week declined'**
  String get noticeSeriesDeclined;

  /// No description provided for @noticeSeriesRequested.
  ///
  /// In en, this message translates to:
  /// **'Asks for a fixed week'**
  String get noticeSeriesRequested;

  /// No description provided for @noticeSoloDone.
  ///
  /// In en, this message translates to:
  /// **'Finished a solo day'**
  String get noticeSoloDone;

  /// No description provided for @noticeTrainerAssigned.
  ///
  /// In en, this message translates to:
  /// **'You have a trainer'**
  String get noticeTrainerAssigned;

  /// No description provided for @noticeTrainerChanged.
  ///
  /// In en, this message translates to:
  /// **'You have a new trainer'**
  String get noticeTrainerChanged;

  /// No description provided for @noticeTrainerLeft.
  ///
  /// In en, this message translates to:
  /// **'Your trainer left'**
  String get noticeTrainerLeft;

  /// No description provided for @noticeWaived.
  ///
  /// In en, this message translates to:
  /// **'This session does not count anymore'**
  String get noticeWaived;

  /// No description provided for @olderSessions.
  ///
  /// In en, this message translates to:
  /// **'Older sessions'**
  String get olderSessions;

  /// No description provided for @onlyClientJoins.
  ///
  /// In en, this message translates to:
  /// **'Only a client can join a trainer.'**
  String get onlyClientJoins;

  /// No description provided for @onlyClientJoinsNext.
  ///
  /// In en, this message translates to:
  /// **'Sign out, then open the invite again with a client account.'**
  String get onlyClientJoinsNext;

  /// No description provided for @onlyThisDate.
  ///
  /// In en, this message translates to:
  /// **'Only this date. The rest of your fixed week stays.'**
  String get onlyThisDate;

  /// No description provided for @open.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get open;

  /// No description provided for @openAgain.
  ///
  /// In en, this message translates to:
  /// **'Open again'**
  String get openAgain;

  /// No description provided for @openHour.
  ///
  /// In en, this message translates to:
  /// **'Open hour'**
  String get openHour;

  /// No description provided for @openHours.
  ///
  /// In en, this message translates to:
  /// **'Open hours'**
  String get openHours;

  /// No description provided for @openIt.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get openIt;

  /// No description provided for @openLog.
  ///
  /// In en, this message translates to:
  /// **'Open session log'**
  String get openLog;

  /// No description provided for @openPhoneSettings.
  ///
  /// In en, this message translates to:
  /// **'Open phone settings'**
  String get openPhoneSettings;

  /// No description provided for @openingLead.
  ///
  /// In en, this message translates to:
  /// **'How many sessions does {name} have left today? Counting starts now.'**
  String openingLead(String name);

  /// No description provided for @partOf.
  ///
  /// In en, this message translates to:
  /// **'{done} of {all}'**
  String partOf(int done, int all);

  /// No description provided for @password.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get password;

  /// No description provided for @passwordHint.
  ///
  /// In en, this message translates to:
  /// **'At least 8 characters'**
  String get passwordHint;

  /// No description provided for @passwordSaved.
  ///
  /// In en, this message translates to:
  /// **'Password saved'**
  String get passwordSaved;

  /// No description provided for @passwordTooShort.
  ///
  /// In en, this message translates to:
  /// **'Use at least 8 characters.'**
  String get passwordTooShort;

  /// No description provided for @pasteCode.
  ///
  /// In en, this message translates to:
  /// **'Paste it here'**
  String get pasteCode;

  /// No description provided for @pauseLoop.
  ///
  /// In en, this message translates to:
  /// **'Pause'**
  String get pauseLoop;

  /// No description provided for @personsDay.
  ///
  /// In en, this message translates to:
  /// **'{name}\'s day'**
  String personsDay(String name);

  /// No description provided for @pickAnotherHour.
  ///
  /// In en, this message translates to:
  /// **'Pick another hour'**
  String get pickAnotherHour;

  /// No description provided for @pickAnotherTime.
  ///
  /// In en, this message translates to:
  /// **'Pick another time'**
  String get pickAnotherTime;

  /// No description provided for @pickDays.
  ///
  /// In en, this message translates to:
  /// **'Pick your days'**
  String get pickDays;

  /// No description provided for @pickExerciseLead.
  ///
  /// In en, this message translates to:
  /// **'Pick one, or type its name.'**
  String get pickExerciseLead;

  /// No description provided for @playLoop.
  ///
  /// In en, this message translates to:
  /// **'Play'**
  String get playLoop;

  /// No description provided for @previousWeek.
  ///
  /// In en, this message translates to:
  /// **'Previous week'**
  String get previousWeek;

  /// No description provided for @privacy.
  ///
  /// In en, this message translates to:
  /// **'Privacy'**
  String get privacy;

  /// No description provided for @privacyLeadClient.
  ///
  /// In en, this message translates to:
  /// **'Your notes are for you and your trainer. A cover trainer needs your yes.'**
  String get privacyLeadClient;

  /// No description provided for @privacyLeadTrainer.
  ///
  /// In en, this message translates to:
  /// **'Client notes are for you and that client. A cover trainer needs a yes.'**
  String get privacyLeadTrainer;

  /// No description provided for @privacyPhone.
  ///
  /// In en, this message translates to:
  /// **'Unsent logs stay on this phone, encrypted, until they are sent or you sign out.'**
  String get privacyPhone;

  /// No description provided for @privacySignIn.
  ///
  /// In en, this message translates to:
  /// **'Firebase, a Google service, keeps your email and password for signing in.'**
  String get privacySignIn;

  /// No description provided for @profile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get profile;

  /// No description provided for @profileLeadCenters.
  ///
  /// In en, this message translates to:
  /// **'{center} is open now. Each center has its own week and history.'**
  String profileLeadCenters(String center);

  /// No description provided for @profileLeadTrainer.
  ///
  /// In en, this message translates to:
  /// **'{center}. You see only your clients.'**
  String profileLeadTrainer(String center);

  /// No description provided for @progress.
  ///
  /// In en, this message translates to:
  /// **'Progress'**
  String get progress;

  /// No description provided for @publishHint.
  ///
  /// In en, this message translates to:
  /// **'Publish your hours so a client can request one.'**
  String get publishHint;

  /// No description provided for @readOnly.
  ///
  /// In en, this message translates to:
  /// **'You can read this, not change it.'**
  String get readOnly;

  /// No description provided for @reasonAdded.
  ///
  /// In en, this message translates to:
  /// **'Sessions added'**
  String get reasonAdded;

  /// No description provided for @reasonCorrection.
  ///
  /// In en, this message translates to:
  /// **'Correction'**
  String get reasonCorrection;

  /// No description provided for @reasonOpening.
  ///
  /// In en, this message translates to:
  /// **'Opening balance'**
  String get reasonOpening;

  /// No description provided for @reasonOther.
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get reasonOther;

  /// No description provided for @reasonWaived.
  ///
  /// In en, this message translates to:
  /// **'Waived'**
  String get reasonWaived;

  /// No description provided for @recentSessions.
  ///
  /// In en, this message translates to:
  /// **'Recent sessions'**
  String get recentSessions;

  /// No description provided for @reminderDay.
  ///
  /// In en, this message translates to:
  /// **'Your session is tomorrow.'**
  String get reminderDay;

  /// No description provided for @reminderHours.
  ///
  /// In en, this message translates to:
  /// **'Your session starts in two hours.'**
  String get reminderHours;

  /// No description provided for @reminderTitle.
  ///
  /// In en, this message translates to:
  /// **'{day} {hour} with {name}'**
  String reminderTitle(String day, String hour, String name);

  /// No description provided for @reminders.
  ///
  /// In en, this message translates to:
  /// **'Reminders'**
  String get reminders;

  /// No description provided for @remindersOff.
  ///
  /// In en, this message translates to:
  /// **'Reminders are off'**
  String get remindersOff;

  /// No description provided for @remindersOffLead.
  ///
  /// In en, this message translates to:
  /// **'Your phone blocks alerts from Weekset. Booking still works.'**
  String get remindersOffLead;

  /// No description provided for @remindersSub.
  ///
  /// In en, this message translates to:
  /// **'One day and two hours before a session'**
  String get remindersSub;

  /// No description provided for @remove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get remove;

  /// No description provided for @removeAnswers.
  ///
  /// In en, this message translates to:
  /// **'Remove my answers'**
  String get removeAnswers;

  /// No description provided for @removeDate.
  ///
  /// In en, this message translates to:
  /// **'Remove the date'**
  String get removeDate;

  /// No description provided for @removeDay.
  ///
  /// In en, this message translates to:
  /// **'Remove this day'**
  String get removeDay;

  /// No description provided for @removeExercise.
  ///
  /// In en, this message translates to:
  /// **'Remove exercise'**
  String get removeExercise;

  /// No description provided for @removeSet.
  ///
  /// In en, this message translates to:
  /// **'Remove set'**
  String get removeSet;

  /// No description provided for @reportLead.
  ///
  /// In en, this message translates to:
  /// **'{name} gets a notice and can add a correction.'**
  String reportLead(String name);

  /// No description provided for @reportMistake.
  ///
  /// In en, this message translates to:
  /// **'Report a mistake'**
  String get reportMistake;

  /// No description provided for @reportedLead.
  ///
  /// In en, this message translates to:
  /// **'Your balance stays at {n} until {name} adds a correction.'**
  String reportedLead(int n, String name);

  /// No description provided for @reps.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 rep} other{{n} reps}}'**
  String reps(int n);

  /// No description provided for @repsLabel.
  ///
  /// In en, this message translates to:
  /// **'Reps'**
  String get repsLabel;

  /// No description provided for @request.
  ///
  /// In en, this message translates to:
  /// **'Request'**
  String get request;

  /// No description provided for @requestCancelled.
  ///
  /// In en, this message translates to:
  /// **'Request cancelled'**
  String get requestCancelled;

  /// No description provided for @requestEnded.
  ///
  /// In en, this message translates to:
  /// **'This request ended'**
  String get requestEnded;

  /// No description provided for @requestEndedLead.
  ///
  /// In en, this message translates to:
  /// **'The time to answer has passed. {hour} stays booked.'**
  String requestEndedLead(String hour);

  /// No description provided for @requestEveryWeek.
  ///
  /// In en, this message translates to:
  /// **'Ask for this every week'**
  String get requestEveryWeek;

  /// No description provided for @requestHour.
  ///
  /// In en, this message translates to:
  /// **'Request this hour'**
  String get requestHour;

  /// No description provided for @requestLead.
  ///
  /// In en, this message translates to:
  /// **'{when}. Confirming blocks this hour. Declining leaves it open.'**
  String requestLead(String when);

  /// No description provided for @requestSent.
  ///
  /// In en, this message translates to:
  /// **'Request sent'**
  String get requestSent;

  /// No description provided for @requestSentLead.
  ///
  /// In en, this message translates to:
  /// **'Your trainer will confirm or decline. The hour stays open until it is confirmed.'**
  String get requestSentLead;

  /// No description provided for @resetLead.
  ///
  /// In en, this message translates to:
  /// **'We will email you a link. It works for one hour.'**
  String get resetLead;

  /// No description provided for @resetPassword.
  ///
  /// In en, this message translates to:
  /// **'Reset password'**
  String get resetPassword;

  /// No description provided for @resetSentLead.
  ///
  /// In en, this message translates to:
  /// **'If this email has an account, a link is on its way. It works once.'**
  String get resetSentLead;

  /// No description provided for @restLabel.
  ///
  /// In en, this message translates to:
  /// **'Rest'**
  String get restLabel;

  /// No description provided for @restSeconds.
  ///
  /// In en, this message translates to:
  /// **'{n} sec rest.'**
  String restSeconds(int n);

  /// No description provided for @roleClient.
  ///
  /// In en, this message translates to:
  /// **'Client'**
  String get roleClient;

  /// No description provided for @roleClientDetail.
  ///
  /// In en, this message translates to:
  /// **'Join with your trainer\'s invite'**
  String get roleClientDetail;

  /// No description provided for @roleTrainer.
  ///
  /// In en, this message translates to:
  /// **'Trainer'**
  String get roleTrainer;

  /// No description provided for @roleTrainerDetail.
  ///
  /// In en, this message translates to:
  /// **'Start alone, then add your clients'**
  String get roleTrainerDetail;

  /// No description provided for @ruleCancelBy.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =0{You can cancel until the session starts.} =1{Cancel at least 1 hour before a session.} other{Cancel at least {n} hours before a session.}}'**
  String ruleCancelBy(int n);

  /// No description provided for @ruleLateCounts.
  ///
  /// In en, this message translates to:
  /// **'A later cancel uses 1 session.'**
  String get ruleLateCounts;

  /// No description provided for @ruleLateFree.
  ///
  /// In en, this message translates to:
  /// **'A later cancel uses no session.'**
  String get ruleLateFree;

  /// No description provided for @ruleNoShowCounts.
  ///
  /// In en, this message translates to:
  /// **'A no-show uses 1 session.'**
  String get ruleNoShowCounts;

  /// No description provided for @ruleNoShowFree.
  ///
  /// In en, this message translates to:
  /// **'A no-show uses no session.'**
  String get ruleNoShowFree;

  /// No description provided for @rulesCount.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =0{Cancel until the start} other{{n} hours, late cancel counts}}'**
  String rulesCount(int n);

  /// No description provided for @rulesFree.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =0{Cancel until the start} other{{n} hours, late cancel is free}}'**
  String rulesFree(int n);

  /// No description provided for @saidComing.
  ///
  /// In en, this message translates to:
  /// **'Said yes'**
  String get saidComing;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @saveAndPublish.
  ///
  /// In en, this message translates to:
  /// **'Save and publish'**
  String get saveAndPublish;

  /// No description provided for @saveCorrection.
  ///
  /// In en, this message translates to:
  /// **'Save correction'**
  String get saveCorrection;

  /// No description provided for @saveExercise.
  ///
  /// In en, this message translates to:
  /// **'Save exercise'**
  String get saveExercise;

  /// No description provided for @saveLog.
  ///
  /// In en, this message translates to:
  /// **'Save log'**
  String get saveLog;

  /// No description provided for @saveName.
  ///
  /// In en, this message translates to:
  /// **'Save name'**
  String get saveName;

  /// No description provided for @savePassword.
  ///
  /// In en, this message translates to:
  /// **'Save password'**
  String get savePassword;

  /// No description provided for @savePlan.
  ///
  /// In en, this message translates to:
  /// **'Save the plan'**
  String get savePlan;

  /// No description provided for @saveRules.
  ///
  /// In en, this message translates to:
  /// **'Save rules'**
  String get saveRules;

  /// No description provided for @saveSet.
  ///
  /// In en, this message translates to:
  /// **'Save set'**
  String get saveSet;

  /// No description provided for @savedNotSent.
  ///
  /// In en, this message translates to:
  /// **'Saved on this phone. Not sent yet.'**
  String get savedNotSent;

  /// No description provided for @savedOnline.
  ///
  /// In en, this message translates to:
  /// **'Saved online'**
  String get savedOnline;

  /// No description provided for @scanLead.
  ///
  /// In en, this message translates to:
  /// **'{name} scans this with a phone camera. It works once.'**
  String scanLead(String name);

  /// No description provided for @scanToJoin.
  ///
  /// In en, this message translates to:
  /// **'Scan to join'**
  String get scanToJoin;

  /// No description provided for @seconds.
  ///
  /// In en, this message translates to:
  /// **'{n} sec'**
  String seconds(int n);

  /// No description provided for @secondsLabel.
  ///
  /// In en, this message translates to:
  /// **'Seconds'**
  String get secondsLabel;

  /// No description provided for @seeChanges.
  ///
  /// In en, this message translates to:
  /// **'See every change'**
  String get seeChanges;

  /// No description provided for @seeOpenHours.
  ///
  /// In en, this message translates to:
  /// **'See open hours'**
  String get seeOpenHours;

  /// No description provided for @seeWhatWasDone.
  ///
  /// In en, this message translates to:
  /// **'See what was done'**
  String get seeWhatWasDone;

  /// No description provided for @selected.
  ///
  /// In en, this message translates to:
  /// **'Selected'**
  String get selected;

  /// No description provided for @sendRequest.
  ///
  /// In en, this message translates to:
  /// **'Send request'**
  String get sendRequest;

  /// No description provided for @sendResetLink.
  ///
  /// In en, this message translates to:
  /// **'Send reset link'**
  String get sendResetLink;

  /// No description provided for @sendTo.
  ///
  /// In en, this message translates to:
  /// **'Send to {name}'**
  String sendTo(String name);

  /// No description provided for @sendsLater.
  ///
  /// In en, this message translates to:
  /// **'It sends when you open the app with a signal.'**
  String get sendsLater;

  /// No description provided for @session.
  ///
  /// In en, this message translates to:
  /// **'Session'**
  String get session;

  /// No description provided for @sessionCancelled.
  ///
  /// In en, this message translates to:
  /// **'Session cancelled'**
  String get sessionCancelled;

  /// No description provided for @sessionRules.
  ///
  /// In en, this message translates to:
  /// **'Session rules'**
  String get sessionRules;

  /// No description provided for @sessionRulesLead.
  ///
  /// In en, this message translates to:
  /// **'Clients see this before they cancel. Changes apply to later sessions only.'**
  String get sessionRulesLead;

  /// No description provided for @sessionStarted.
  ///
  /// In en, this message translates to:
  /// **'This session has started.'**
  String get sessionStarted;

  /// No description provided for @sessions.
  ///
  /// In en, this message translates to:
  /// **'Sessions'**
  String get sessions;

  /// No description provided for @sessionsAndLogs.
  ///
  /// In en, this message translates to:
  /// **'Sessions and logs'**
  String get sessionsAndLogs;

  /// No description provided for @sessionsCount.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 session} other{{n} sessions}}'**
  String sessionsCount(int n);

  /// No description provided for @sessionsLeft.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 session left} other{{n} sessions left}}'**
  String sessionsLeft(int n);

  /// No description provided for @sessionsLeftNow.
  ///
  /// In en, this message translates to:
  /// **'Sessions left today'**
  String get sessionsLeftNow;

  /// No description provided for @sessionsOver.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 session over} other{{n} sessions over}}'**
  String sessionsOver(int n);

  /// No description provided for @sessionsToAdd.
  ///
  /// In en, this message translates to:
  /// **'Sessions to add'**
  String get sessionsToAdd;

  /// No description provided for @sessionsToday.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 session today} other{{n} sessions today}}'**
  String sessionsToday(int n);

  /// No description provided for @setHours.
  ///
  /// In en, this message translates to:
  /// **'Set hours'**
  String get setHours;

  /// No description provided for @setNumber.
  ///
  /// In en, this message translates to:
  /// **'Set {n}'**
  String setNumber(int n);

  /// No description provided for @setOpening.
  ///
  /// In en, this message translates to:
  /// **'Set the opening balance'**
  String get setOpening;

  /// No description provided for @setText.
  ///
  /// In en, this message translates to:
  /// **'{load} kg, {reps} reps'**
  String setText(String load, int reps);

  /// No description provided for @setsDone.
  ///
  /// In en, this message translates to:
  /// **'{done} of {all} sets done.'**
  String setsDone(int done, int all);

  /// No description provided for @setsLabel.
  ///
  /// In en, this message translates to:
  /// **'Sets'**
  String get setsLabel;

  /// No description provided for @setsOf.
  ///
  /// In en, this message translates to:
  /// **'{sets, plural, =1{1 set} other{{sets} sets}} of {reps}'**
  String setsOf(int sets, int reps);

  /// No description provided for @shareInvite.
  ///
  /// In en, this message translates to:
  /// **'Share the invite'**
  String get shareInvite;

  /// No description provided for @shareLead.
  ///
  /// In en, this message translates to:
  /// **'Only for this session. Access for {name} ends 24 hours after it.'**
  String shareLead(String name);

  /// No description provided for @shareLink.
  ///
  /// In en, this message translates to:
  /// **'Share link'**
  String get shareLink;

  /// No description provided for @shareNo.
  ///
  /// In en, this message translates to:
  /// **'Do not share'**
  String get shareNo;

  /// No description provided for @shareWith.
  ///
  /// In en, this message translates to:
  /// **'Share with {name}?'**
  String shareWith(String name);

  /// No description provided for @shareYes.
  ///
  /// In en, this message translates to:
  /// **'Share with {name}'**
  String shareYes(String name);

  /// No description provided for @shortLeft.
  ///
  /// In en, this message translates to:
  /// **'{n} left'**
  String shortLeft(int n);

  /// No description provided for @shortOver.
  ///
  /// In en, this message translates to:
  /// **'{n} over'**
  String shortOver(int n);

  /// No description provided for @showQr.
  ///
  /// In en, this message translates to:
  /// **'Show QR code'**
  String get showQr;

  /// No description provided for @signOut.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get signOut;

  /// No description provided for @signOutAnyway.
  ///
  /// In en, this message translates to:
  /// **'Sign out and delete them'**
  String get signOutAnyway;

  /// No description provided for @silentLoop.
  ///
  /// In en, this message translates to:
  /// **'Short, repeating, without sound.'**
  String get silentLoop;

  /// No description provided for @soloAssigned.
  ///
  /// In en, this message translates to:
  /// **'The solo day is saved.'**
  String get soloAssigned;

  /// No description provided for @soloDay.
  ///
  /// In en, this message translates to:
  /// **'Solo day'**
  String get soloDay;

  /// No description provided for @soloFinishedLead.
  ///
  /// In en, this message translates to:
  /// **'{name} can see this. You can change it until the end of tomorrow.'**
  String soloFinishedLead(String name);

  /// No description provided for @soloItem.
  ///
  /// In en, this message translates to:
  /// **'{sets, plural, =1{1 set} other{{sets} sets}}, {count}, {rest} sec rest'**
  String soloItem(int sets, String count, int rest);

  /// No description provided for @soloItemLead.
  ///
  /// In en, this message translates to:
  /// **'Sets, reps and rest. This is not a booked session.'**
  String get soloItemLead;

  /// No description provided for @soloLead.
  ///
  /// In en, this message translates to:
  /// **'Separate from your sessions with {name}. Tap a row to open it.'**
  String soloLead(String name);

  /// No description provided for @staffAccount.
  ///
  /// In en, this message translates to:
  /// **'A trainer account'**
  String get staffAccount;

  /// No description provided for @start.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get start;

  /// No description provided for @startWithClients.
  ///
  /// In en, this message translates to:
  /// **'Start with your clients'**
  String get startWithClients;

  /// No description provided for @startWithClientsLead.
  ///
  /// In en, this message translates to:
  /// **'No center needed. You can add your first client next.'**
  String get startWithClientsLead;

  /// No description provided for @startsWith.
  ///
  /// In en, this message translates to:
  /// **'{name} is first'**
  String startsWith(String name);

  /// No description provided for @statusCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get statusCancelled;

  /// No description provided for @statusCompleted.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get statusCompleted;

  /// No description provided for @statusConfirmed.
  ///
  /// In en, this message translates to:
  /// **'Confirmed'**
  String get statusConfirmed;

  /// No description provided for @statusDeclined.
  ///
  /// In en, this message translates to:
  /// **'Declined'**
  String get statusDeclined;

  /// No description provided for @statusLateCancel.
  ///
  /// In en, this message translates to:
  /// **'Late cancel'**
  String get statusLateCancel;

  /// No description provided for @statusNoShow.
  ///
  /// In en, this message translates to:
  /// **'No-show'**
  String get statusNoShow;

  /// No description provided for @statusRequested.
  ///
  /// In en, this message translates to:
  /// **'Requested'**
  String get statusRequested;

  /// No description provided for @statusUpdateApp.
  ///
  /// In en, this message translates to:
  /// **'Update the app'**
  String get statusUpdateApp;

  /// No description provided for @staySignedIn.
  ///
  /// In en, this message translates to:
  /// **'Stay signed in'**
  String get staySignedIn;

  /// No description provided for @staysBooked.
  ///
  /// In en, this message translates to:
  /// **'{hour} stays booked'**
  String staysBooked(String hour);

  /// No description provided for @stepOf.
  ///
  /// In en, this message translates to:
  /// **'{at} of {all}'**
  String stepOf(int at, int all);

  /// No description provided for @steps.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 step} other{{n} steps}}'**
  String steps(int n);

  /// No description provided for @stepsLabel.
  ///
  /// In en, this message translates to:
  /// **'Steps'**
  String get stepsLabel;

  /// No description provided for @systemLanguage.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get systemLanguage;

  /// No description provided for @tabClients.
  ///
  /// In en, this message translates to:
  /// **'Clients'**
  String get tabClients;

  /// No description provided for @tabHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get tabHome;

  /// No description provided for @tabHours.
  ///
  /// In en, this message translates to:
  /// **'Hours'**
  String get tabHours;

  /// No description provided for @tabSchedule.
  ///
  /// In en, this message translates to:
  /// **'Schedule'**
  String get tabSchedule;

  /// No description provided for @tabToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get tabToday;

  /// No description provided for @talkAboutNext.
  ///
  /// In en, this message translates to:
  /// **'Talk about the next sessions when it suits you both.'**
  String get talkAboutNext;

  /// No description provided for @tapInvite.
  ///
  /// In en, this message translates to:
  /// **'A link is shown only once. To share again, tap an invite, cancel it and make a new one.'**
  String get tapInvite;

  /// No description provided for @tapSetToType.
  ///
  /// In en, this message translates to:
  /// **'Tap a set to type the load and the reps.'**
  String get tapSetToType;

  /// No description provided for @tapToRequest.
  ///
  /// In en, this message translates to:
  /// **'Tap to request'**
  String get tapToRequest;

  /// No description provided for @thisPhone.
  ///
  /// In en, this message translates to:
  /// **'This phone'**
  String get thisPhone;

  /// No description provided for @thisUsedNone.
  ///
  /// In en, this message translates to:
  /// **'This used no session.'**
  String get thisUsedNone;

  /// No description provided for @thisUsedOne.
  ///
  /// In en, this message translates to:
  /// **'This used 1 session.'**
  String get thisUsedOne;

  /// No description provided for @thisWeek.
  ///
  /// In en, this message translates to:
  /// **'This week'**
  String get thisWeek;

  /// No description provided for @tickSets.
  ///
  /// In en, this message translates to:
  /// **'Tap a set to tick it.'**
  String get tickSets;

  /// No description provided for @time.
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get time;

  /// No description provided for @timezone.
  ///
  /// In en, this message translates to:
  /// **'Timezone'**
  String get timezone;

  /// No description provided for @tip.
  ///
  /// In en, this message translates to:
  /// **'Tip'**
  String get tip;

  /// No description provided for @to.
  ///
  /// In en, this message translates to:
  /// **'To'**
  String get to;

  /// No description provided for @today.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get today;

  /// No description provided for @todaysSolo.
  ///
  /// In en, this message translates to:
  /// **'Today\'s solo plan'**
  String get todaysSolo;

  /// No description provided for @trainAlone.
  ///
  /// In en, this message translates to:
  /// **'Train on your own'**
  String get trainAlone;

  /// No description provided for @trainerCancelLead.
  ///
  /// In en, this message translates to:
  /// **'{name} gets a notice. No session is used.'**
  String trainerCancelLead(String name);

  /// No description provided for @trainerCancelTitle.
  ///
  /// In en, this message translates to:
  /// **'Cancel this session?'**
  String get trainerCancelTitle;

  /// No description provided for @trainerCancelled.
  ///
  /// In en, this message translates to:
  /// **'{name} cancelled. This uses no session.'**
  String trainerCancelled(String name);

  /// No description provided for @trainerKnowsComing.
  ///
  /// In en, this message translates to:
  /// **'{name} knows you are coming.'**
  String trainerKnowsComing(String name);

  /// No description provided for @trainerKnowsToo.
  ///
  /// In en, this message translates to:
  /// **'{name} knows too'**
  String trainerKnowsToo(String name);

  /// No description provided for @trainerSendsInvite.
  ///
  /// In en, this message translates to:
  /// **'Your trainer sends the invite.'**
  String get trainerSendsInvite;

  /// No description provided for @trendAfterThree.
  ///
  /// In en, this message translates to:
  /// **'A trend shows after three sessions.'**
  String get trendAfterThree;

  /// No description provided for @trendLabel.
  ///
  /// In en, this message translates to:
  /// **'Load over time, from {first} kg to {last} kg'**
  String trendLabel(String first, String last);

  /// No description provided for @tryAgain.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get tryAgain;

  /// No description provided for @turnOnReminders.
  ///
  /// In en, this message translates to:
  /// **'Turn on reminders'**
  String get turnOnReminders;

  /// No description provided for @unsentLead.
  ///
  /// In en, this message translates to:
  /// **'Some session logs on this phone are not sent yet. Signing out deletes them.'**
  String get unsentLead;

  /// No description provided for @unsentTitle.
  ///
  /// In en, this message translates to:
  /// **'Not sent yet'**
  String get unsentTitle;

  /// No description provided for @upcoming.
  ///
  /// In en, this message translates to:
  /// **'Upcoming'**
  String get upcoming;

  /// No description provided for @updates.
  ///
  /// In en, this message translates to:
  /// **'Updates'**
  String get updates;

  /// No description provided for @updatesLead.
  ///
  /// In en, this message translates to:
  /// **'Each row opens what it is about.'**
  String get updatesLead;

  /// No description provided for @updatesSub.
  ///
  /// In en, this message translates to:
  /// **'Requests and confirmations'**
  String get updatesSub;

  /// No description provided for @useName.
  ///
  /// In en, this message translates to:
  /// **'Use \"{name}\"'**
  String useName(String name);

  /// No description provided for @useOnline.
  ///
  /// In en, this message translates to:
  /// **'Use the online log'**
  String get useOnline;

  /// No description provided for @usesNone.
  ///
  /// In en, this message translates to:
  /// **'Uses no session'**
  String get usesNone;

  /// No description provided for @usesOne.
  ///
  /// In en, this message translates to:
  /// **'Uses 1 session'**
  String get usesOne;

  /// No description provided for @validUntil.
  ///
  /// In en, this message translates to:
  /// **'Valid until {day}'**
  String validUntil(String day);

  /// No description provided for @validUntilDot.
  ///
  /// In en, this message translates to:
  /// **'Valid until {day}.'**
  String validUntilDot(String day);

  /// No description provided for @validUntilNewest.
  ///
  /// In en, this message translates to:
  /// **'Valid until {day}. Newest change first.'**
  String validUntilNewest(String day);

  /// No description provided for @validUntilOptional.
  ///
  /// In en, this message translates to:
  /// **'Valid until (optional)'**
  String get validUntilOptional;

  /// No description provided for @waitingCount.
  ///
  /// In en, this message translates to:
  /// **'Waiting to join ({n})'**
  String waitingCount(int n);

  /// No description provided for @waitingFor.
  ///
  /// In en, this message translates to:
  /// **'Waiting for {name}'**
  String waitingFor(String name);

  /// No description provided for @waitingForYou.
  ///
  /// In en, this message translates to:
  /// **'Waiting for your answer'**
  String get waitingForYou;

  /// No description provided for @waitingLead.
  ///
  /// In en, this message translates to:
  /// **'{day}. {name} will confirm or decline.'**
  String waitingLead(String day, String name);

  /// No description provided for @waitingLead2.
  ///
  /// In en, this message translates to:
  /// **'These people have not opened their invite yet.'**
  String get waitingLead2;

  /// No description provided for @waitingToJoin.
  ///
  /// In en, this message translates to:
  /// **'Waiting to join'**
  String get waitingToJoin;

  /// No description provided for @waive.
  ///
  /// In en, this message translates to:
  /// **'Waive this session'**
  String get waive;

  /// No description provided for @wantsToMove.
  ///
  /// In en, this message translates to:
  /// **'{name} wants to move'**
  String wantsToMove(String name);

  /// No description provided for @weeklyTemplate.
  ///
  /// In en, this message translates to:
  /// **'Weekly hours'**
  String get weeklyTemplate;

  /// No description provided for @weeklyTemplateLead.
  ///
  /// In en, this message translates to:
  /// **'Clients can request these hours after you save.'**
  String get weeklyTemplateLead;

  /// No description provided for @welcomeLead.
  ///
  /// In en, this message translates to:
  /// **'See open hours, keep a fixed week, and read every session after it happens.'**
  String get welcomeLead;

  /// No description provided for @welcomeTitle.
  ///
  /// In en, this message translates to:
  /// **'Your week, with your trainer.'**
  String get welcomeTitle;

  /// No description provided for @whatIsWrong.
  ///
  /// In en, this message translates to:
  /// **'What is wrong?'**
  String get whatIsWrong;

  /// No description provided for @whatIsWrongHint.
  ///
  /// In en, this message translates to:
  /// **'I did not train that day'**
  String get whatIsWrongHint;

  /// No description provided for @whereYouTrain.
  ///
  /// In en, this message translates to:
  /// **'Where you train'**
  String get whereYouTrain;

  /// No description provided for @whichLog.
  ///
  /// In en, this message translates to:
  /// **'Which log is right?'**
  String get whichLog;

  /// No description provided for @whichLogLead.
  ///
  /// In en, this message translates to:
  /// **'This log was changed on another phone.'**
  String get whichLogLead;

  /// No description provided for @whoCancelsWhen.
  ///
  /// In en, this message translates to:
  /// **'When a cancel counts'**
  String get whoCancelsWhen;

  /// No description provided for @willCount.
  ///
  /// In en, this message translates to:
  /// **'This session will count'**
  String get willCount;

  /// No description provided for @willCountLead.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{It starts in less than 1 hour. If you cancel now, it still uses 1 session.} other{It starts in less than {n} hours. If you cancel now, it still uses 1 session.}}'**
  String willCountLead(int n);

  /// No description provided for @willNotCount.
  ///
  /// In en, this message translates to:
  /// **'This session will not count'**
  String get willNotCount;

  /// No description provided for @willNotCountLead.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =0{You can cancel until it starts without using a session.} =1{It starts in more than 1 hour, so you can cancel without using a session.} other{It starts in more than {n} hours, so you can cancel without using a session.}}'**
  String willNotCountLead(int n);

  /// No description provided for @workoutNotes.
  ///
  /// In en, this message translates to:
  /// **'Workout notes'**
  String get workoutNotes;

  /// No description provided for @worksOnce.
  ///
  /// In en, this message translates to:
  /// **'Works once. Expires in 7 days.'**
  String get worksOnce;

  /// No description provided for @writeHours.
  ///
  /// In en, this message translates to:
  /// **'Write hours such as 07:00.'**
  String get writeHours;

  /// No description provided for @writeWhatIsWrong.
  ///
  /// In en, this message translates to:
  /// **'Write what is wrong.'**
  String get writeWhatIsWrong;

  /// No description provided for @writtenBy.
  ///
  /// In en, this message translates to:
  /// **'Written by {name}. You cannot edit this.'**
  String writtenBy(String name);

  /// No description provided for @writtenByAt.
  ///
  /// In en, this message translates to:
  /// **'Written by {name}. Edited {when}. You cannot edit this.'**
  String writtenByAt(String name, String when);

  /// No description provided for @wrongLogin.
  ///
  /// In en, this message translates to:
  /// **'The email or the password is not right.'**
  String get wrongLogin;

  /// No description provided for @wrongPassword.
  ///
  /// In en, this message translates to:
  /// **'The current password is not right.'**
  String get wrongPassword;

  /// No description provided for @youAndTrainer.
  ///
  /// In en, this message translates to:
  /// **'You and your trainer'**
  String get youAndTrainer;

  /// No description provided for @youAreComing.
  ///
  /// In en, this message translates to:
  /// **'You are coming'**
  String get youAreComing;

  /// No description provided for @youChooseWhoSees.
  ///
  /// In en, this message translates to:
  /// **'You choose who sees'**
  String get youChooseWhoSees;

  /// No description provided for @yourAccount.
  ///
  /// In en, this message translates to:
  /// **'Your account'**
  String get yourAccount;

  /// No description provided for @yourAccountLead.
  ///
  /// In en, this message translates to:
  /// **'Trainer or manager. No menu until your center invites you.'**
  String get yourAccountLead;

  /// No description provided for @yourCenters.
  ///
  /// In en, this message translates to:
  /// **'Your centers'**
  String get yourCenters;

  /// No description provided for @yourCentersLead.
  ///
  /// In en, this message translates to:
  /// **'Each center has its own week, history and trainer.'**
  String get yourCentersLead;

  /// No description provided for @yourClients.
  ///
  /// In en, this message translates to:
  /// **'Your clients'**
  String get yourClients;

  /// No description provided for @yourName.
  ///
  /// In en, this message translates to:
  /// **'Your name'**
  String get yourName;

  /// No description provided for @yourTrainer.
  ///
  /// In en, this message translates to:
  /// **'Your trainer'**
  String get yourTrainer;

  /// No description provided for @yourWork.
  ///
  /// In en, this message translates to:
  /// **'Your work'**
  String get yourWork;

  /// No description provided for @yours.
  ///
  /// In en, this message translates to:
  /// **'Yours'**
  String get yours;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'id'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'id':
      return AppLocalizationsId();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
