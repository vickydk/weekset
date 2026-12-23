import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:package_info_plus/package_info_plus.dart';

import 'app.dart';
import 'core/config/app_config.dart';
import 'core/config/crash.dart';
import 'core/firebase/firebase_settings.dart';
import 'core/l10n/l10n.dart';
import 'core/network/backend.dart';
import 'core/storage/app_settings.dart';
import 'core/storage/local_store.dart';
import 'core/theme/app_theme.dart';
import 'core/widgets/page_frame.dart';
import 'features/reminders/phone_reminders.dart';
import 'features/reminders/push.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final problem =
      AppConfig.problem ??
      FirebaseSettings.problem(strict: AppConfig.strict) ??
      await _firebaseProblem();
  if (problem != null) {
    runApp(BrokenBuild(problem: problem));
    return;
  }
  Backend? Function() signedIn = () => null;
  final version = await _version();
  watchCrashes((report) => unawaited(_send(signedIn(), report, version)));

  const store = SecureLocalStore();
  final settings = AppSettings(store);
  final reminders = PhoneReminders();
  Push push = const NoPush();
  try {
    await settings.load();
    final l10n = lookupAppLocalizations(Locale(settings.spoken));
    await reminders.start(coming: l10n.imComing, move: l10n.move);
    push = FirebasePush.start();
  } on PlatformException {
    // Alerts are extra. The app opens without them.
  }
  runApp(
    WeeksetApp(
      store: store,
      settings: settings,
      reminders: reminders,
      push: push,
      onReady: (next) => signedIn = next,
    ),
  );
}

/// Nobody can sign in without Firebase, so the page says what is wrong.
Future<String?> _firebaseProblem() async {
  try {
    await FirebaseSettings.start();
    return null;
  } on Object catch (err) {
    return 'Firebase did not start. Check its values. (${err.runtimeType})';
  }
}

Future<String> _version() async {
  try {
    final info = await PackageInfo.fromPlatform();
    return '${info.version}+${info.buildNumber}';
  } on Object {
    return '';
  }
}

int _reports = 0;

/// At most ten in one run, so a loop does not flood the API.
Future<void> _send(Backend? api, CrashReport report, String version) async {
  if (api == null || _reports >= 10) return;
  _reports++;
  try {
    await api.post('/v1/crash-reports', {
      'type': report.type,
      'frames': report.frames,
      'version': version,
      'platform': Platform.isIOS ? 'ios' : 'android',
    });
  } on Object {
    // A report about a report helps nobody.
  }
}

/// A build without its API or Firebase project must not reach a person.
class BrokenBuild extends StatelessWidget {
  const BrokenBuild({required this.problem, super.key});

  final String problem;

  @override
  Widget build(BuildContext context) => MaterialApp(
    theme: AppTheme.dark(),
    home: PageFrame(title: 'This build is not ready', lead: problem),
  );
}
