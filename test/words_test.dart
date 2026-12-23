import 'dart:convert';
import 'dart:io';
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:weekset/core/config/app_config.dart';
import 'package:weekset/core/config/crash.dart';
import 'package:weekset/core/firebase/firebase_settings.dart';
import 'package:weekset/core/l10n/l10n.dart';
import 'package:weekset/core/routing/deep_link.dart';
import 'package:weekset/core/widgets/status_chip.dart';
import 'package:weekset/features/reminders/reminder_words.dart';
import 'package:weekset/features/reminders/reminders.dart';
import 'package:weekset/features/trainer/domain/timezone_guess.dart';
import 'package:weekset/widgetbook/sample_club.dart';

const _token = '0123456789abcdef0123456789abcdef';

Map<String, dynamic> _arb(String language) =>
    jsonDecode(File('lib/l10n/app_$language.arb').readAsStringSync())
        as Map<String, dynamic>;

void main() {
  final en = _arb('en');
  final id = _arb('id');
  final keys = [
    for (final key in en.keys)
      if (!key.startsWith('@')) key,
  ];

  test('both languages have every word and every value in it', () {
    expect({
      for (final key in id.keys)
        if (!key.startsWith('@')) key,
    }, keys.toSet());
    final names = RegExp(r'\{(\w+)[},]');
    Set<String?> values(Object? text) => {
      for (final match in names.allMatches('$text')) match.group(1),
    };
    for (final key in keys) {
      expect('${id[key]}'.trim(), isNotEmpty, reason: key);
      final own = values(en[key]);
      expect(values(id[key]).containsAll(own), isTrue, reason: key);
    }
  });

  test('the words follow the product language', () {
    for (final arb in [en, id]) {
      for (final key in keys) {
        final text = '${arb[key]}';
        expect(RegExp(r'\bPTs?\b').hasMatch(text), isFalse, reason: key);
        expect(text.contains('!'), isFalse, reason: key);
      }
    }
  });

  test('dates and loads follow the language', () {
    final day = DateTime(2026, 12, 25);
    expect(const Dates('en').day(day), 'Fri 25 Dec');
    expect(const Dates('id').day(day), 'Jum 25 Des');
    expect(const Dates('id').number('47.5'), '47,5');
    expect(localDate(DateTime(2026, 1, 5, 6)), '2026-01-05');
  });

  test('a status from a newer API does not break the app', () {
    expect(SessionStatus.fromApi('no_show'), SessionStatus.noShow);
    expect(SessionStatus.fromApi('something_new'), SessionStatus.unknown);
  });

  test('reminders come one day and two hours before', () {
    final planned = planReminders([
      sampleBooking('friday', day: 25),
      sampleBooking('today', day: 23, hour: 12),
      sampleBooking('asked', day: 25, status: 'requested'),
      sampleBooking('far', day: 31, hour: 7),
    ], sampleNow.subtract(const Duration(days: 9)));
    // "far" is more than 14 days ahead.
    expect(planned.map((row) => row.booking.id).toSet(), {'friday', 'today'});
    expect(planned.map((row) => row.id).toSet(), hasLength(planned.length));
    final late = planReminders([
      sampleBooking('today', day: 23, hour: 12),
    ], sampleNow);
    expect(late.single.at, DateTime(2026, 12, 23, 10));
  });

  test('a locked phone shows the hour and the trainer only', () {
    final alert = planReminders([
      sampleBooking('friday', day: 25),
    ], sampleNow).first;
    final words = reminderWords(
      lookupAppLocalizations(const Locale('en')),
      alert,
    );
    expect(words.title, 'Friday 07:00 with Alex Rivera');
    expect('${words.title}${words.body}', isNot(contains('Maya')));
  });

  test('a link opens an invite and nothing else', () {
    for (final link in [
      'weekset://join?token=$_token',
      'https://links.example/join?token=$_token',
      '/join?token=$_token',
    ]) {
      expect((DeepLink.parse(link)! as JoinLink).token, _token, reason: link);
    }
    for (final link in [
      '/',
      '',
      'weekset://join',
      'weekset://join?token=short',
      'weekset://profile?token=$_token',
      'weekset://reset?token=$_token',
      'com.googleusercontent.apps.1:/oauth2redirect?code=$_token',
    ]) {
      expect(DeepLink.parse(link), isNull, reason: link);
    }
  });

  test('a build for people needs a safe API address', () {
    String? problem(String url) =>
        AppConfig.problemWith(apiUrl: url, strict: true);
    expect(problem(''), isNotNull);
    expect(problem('http://api.weekset.test'), isNotNull);
    expect(problem('https://api.weekset.test'), isNull);
    expect(AppConfig.problemWith(apiUrl: '', strict: false), isNull);
  });

  test('a build that nobody can sign in to says what is missing', () {
    String? problem({
      String key = 'key',
      String app = 'app',
      String emulator = '',
      bool strict = true,
    }) => FirebaseSettings.problemWith(
      values: {'FIREBASE_API_KEY': key, 'FIREBASE_PROJECT_ID': 'weekset'},
      appId: MapEntry('FIREBASE_IOS_APP_ID', app),
      emulator: emulator,
      strict: strict,
    );
    expect(problem(), isNull);
    expect(problem(key: '', strict: false), contains('FIREBASE_API_KEY'));
    expect(problem(app: ''), contains('FIREBASE_IOS_APP_ID'));
    expect(problem(key: '', emulator: 'localhost:9099', strict: false), isNull);
    expect(problem(emulator: 'localhost:9099'), isNotNull);
  });

  test('a crash report holds the place and never the message', () {
    final report = CrashReport.from(
      StateError('maya@harbor.club has knee pain'),
      StackTrace.fromString(
        '#0 _Page.build (package:weekset/app.dart:12:3)\n'
        '#1 run (file:///Users/somebody/main.dart:4:1)',
      ),
    );
    expect(report.type, 'StateError');
    expect(report.frames, ['package:weekset/app.dart 12:3']);
  });

  test('Indonesia has three timezones', () {
    expect(timezoneFor(const Duration(hours: 7)), 'Asia/Jakarta');
    expect(timezoneFor(const Duration(hours: 8)), 'Asia/Makassar');
    expect(timezoneFor(const Duration(hours: 9)), 'Asia/Jayapura');
    expect(timezoneFor(const Duration(hours: 1)), '');
  });
}
