import 'package:flutter_test/flutter_test.dart';
import 'package:weekset/core/format/dates.dart';
import 'package:weekset/features/auth/auth_api.dart';
import 'package:weekset/features/balance/balance.dart';
import 'package:weekset/features/balance/client_balance.dart';
import 'package:weekset/features/home/client_home.dart';
import 'package:weekset/features/profile/profile_tab.dart';
import 'package:weekset/features/progress/history_page.dart';
import 'package:weekset/features/schedule/cancel_page.dart';
import 'package:weekset/features/schedule/client/client_week.dart';
import 'package:weekset/features/schedule/client/fixed_week.dart';
import 'package:weekset/features/schedule/client/move_page.dart';
import 'package:weekset/features/schedule/client/session_page.dart';
import 'package:weekset/features/schedule/domain/hours.dart';
import 'package:weekset/features/solo/solo_day.dart';
import 'package:weekset/features/reminders/reminders.dart';
import 'package:weekset/widgetbook/sample_club.dart';

import 'support/phone.dart';

void main() {
  final friday = sampleBooking('friday', day: 25);

  test('an hour that already runs is not open', () async {
    final at = DateTime(2026, 12, 23, 18, 30);
    final page = await loadHours(
      SampleClub(),
      at,
      at.add(const Duration(days: 14)),
    );
    expect(page.open.first.startsAt, DateTime(2026, 12, 24, 7));
  });

  testWidgets('a client asks for an open hour', (tester) async {
    final club = SampleClub();
    await openPage(
      tester,
      tabPage(ClientWeekPage(desk: sampleDesk('client', club: club))),
    );
    await tester.tapOn(find.text('18:00').first);
    expect(club.writes, isEmpty);
    await tester.tapText('Request this hour');
    expect(club.writes, ['POST /v1/bookings']);
    expect(club.bodyOf('POST'), {
      'starts_at': stamp(DateTime(2026, 12, 23, 18)),
      'ends_at': stamp(DateTime(2026, 12, 23, 19)),
    });
    expect(find.text('Requested'), findsOneWidget);
  });

  testWidgets('only a session the trainer cancelled stays in the week', (
    tester,
  ) async {
    Map<String, Object?> gone(int hour, bool byTrainer) => bookingJson(
      'gone$hour',
      day: 23,
      hour: hour,
      status: 'cancelled',
      more: {'cancelled_by_trainer': byTrainer},
    );
    await openPage(
      tester,
      tabPage(
        ClientWeekPage(
          desk: sampleDesk(
            'client',
            club: SampleClub(
              answers: {
                'GET /v1/bookings': {
                  'bookings': [gone(15, false), gone(16, true)],
                },
              },
            ),
          ),
        ),
      ),
    );
    expect(find.text('15:00'), findsNothing);
    expect(find.text('16:00'), findsOneWidget);
    expect(find.textContaining('Alex cancelled.'), findsOneWidget);
  });

  testWidgets('Home says when the trainer cancelled today', (tester) async {
    Map<String, Object?> gone(int hour, bool byTrainer) => bookingJson(
      'gone$hour',
      day: 23,
      hour: hour,
      status: 'cancelled',
      more: {'cancelled_by_trainer': byTrainer},
    );
    await openPage(
      tester,
      tabPage(
        ClientHome(
          desk: sampleDesk(
            'client',
            club: SampleClub(
              answers: {
                'GET /v1/bookings': {
                  'bookings': [gone(15, false), gone(16, true)],
                },
              },
            ),
          ),
          onSchedule: () {},
        ),
      ),
    );
    expect(find.text('15:00'), findsNothing);
    expect(find.text('16:00'), findsOneWidget);
    expect(find.textContaining('Alex cancelled.'), findsOneWidget);
  });

  testWidgets('a client reads the rule with the balance', (tester) async {
    await openPage(
      tester,
      ClientBalancePage(desk: sampleDesk('client'), trainerName: 'Alex'),
    );
    expect(
      find.text(
        'Cancel at least 12 hours before a session. '
        'A later cancel uses 1 session. A no-show uses 1 session.',
      ),
      findsOneWidget,
    );
  });

  testWidgets('the balance opens when the rule does not load', (tester) async {
    await openPage(
      tester,
      ClientBalancePage(
        desk: sampleDesk(
          'client',
          club: SampleClub(
            answers: {'GET /v1/session-policy': const AuthException('offline')},
          ),
        ),
        trainerName: 'Alex',
      ),
    );
    expect(find.text('6 sessions left'), findsOneWidget);
  });

  testWidgets('a fixed week shows every date that was left out', (
    tester,
  ) async {
    final club = SampleClub();
    final hour = OpenHour(
      startsAt: DateTime(2026, 12, 24, 7),
      endsAt: DateTime(2026, 12, 24, 8),
    );
    await openPage(
      tester,
      FixedWeekPage(
        desk: sampleDesk('client', club: club),
        hours: [hour],
        start: hour,
      ),
    );
    await tester.tapText('Send request');
    expect(club.writes, ['POST /v1/booking-series']);
    expect(find.text('22 dates sent'), findsOneWidget);
    expect(find.text('Wed 6 Jan'), findsOneWidget);
    expect(find.text('Already booked'), findsOneWidget);
    expect(find.text('Not open'), findsOneWidget);
  });

  testWidgets('a cancel says first that it does not count', (tester) async {
    final club = SampleClub();
    await openPage(
      tester,
      CancelPage(
        desk: sampleDesk('client', club: club),
        booking: friday,
      ),
    );
    expect(find.text('This session will not count'), findsOneWidget);
    expect(find.text('Uses no session'), findsOneWidget);
    expect(club.writes, isEmpty);
    await tester.tapText('Cancel session');
    expect(club.writes, ['POST /v1/bookings/friday/cancel']);
    expect(find.text('Session cancelled'), findsOneWidget);
  });

  testWidgets('a late cancel says that it uses a session', (tester) async {
    final club = SampleClub(
      answers: {
        'GET /v1/bookings/friday/cancel-preview': {
          'late': true,
          'counts': true,
          'cancel_cutoff_hours': 12,
        },
      },
    );
    await openPage(
      tester,
      CancelPage(
        desk: sampleDesk('client', club: club),
        booking: friday,
      ),
    );
    expect(find.text('This session will count'), findsOneWidget);
    expect(find.text('5 left'), findsOneWidget);
    await tester.tapText('Keep this session');
    expect(club.writes, isEmpty);
  });

  testWidgets('a session that changed meanwhile is explained', (tester) async {
    final club = SampleClub(
      answers: {
        'POST /v1/bookings/friday/cancel': const AuthException(
          'conflict',
          status: 409,
          code: 'conflict',
        ),
      },
    );
    await openPage(
      tester,
      CancelPage(
        desk: sampleDesk('client', club: club),
        booking: friday,
      ),
    );
    await tester.tapText('Cancel session');
    expect(
      find.text('This changed meanwhile. Check it again.'),
      findsOneWidget,
    );
  });

  testWidgets('a move keeps the old hour until the trainer answers', (
    tester,
  ) async {
    final club = SampleClub();
    await openPage(
      tester,
      MovePage(
        desk: sampleDesk('client', club: club),
        booking: friday,
      ),
    );
    expect(
      find.text('Your 07:00 stays booked until Alex answers.'),
      findsOneWidget,
    );
    await tester.tapText('Sat 26 Dec');
    await tester.tapText('Ask for 08:00');
    expect(club.writes, ['POST /v1/bookings/friday/move']);
  });

  testWidgets('a late move can be asked, and says what a no means', (
    tester,
  ) async {
    final club = SampleClub();
    await openPage(
      tester,
      MovePage(
        desk: sampleDesk('client', club: club),
        booking: sampleBooking('now', day: 23, hour: 18),
      ),
    );
    expect(
      find.text(
        'This is late: Alex asks for 12 hours. You can still ask, and moving '
        'uses no session. After a no, cancelling counts as late.',
      ),
      findsOneWidget,
    );
    await tester.tapText('Sat 26 Dec');
    await tester.tapText('Ask for 08:00');
    expect(club.writes, ['POST /v1/bookings/now/move']);
  });

  testWidgets('cancelling is free while a move that was in time waits', (
    tester,
  ) async {
    const free =
        'You asked to move in time, so cancelling is free until Alex answers.';
    final club = SampleClub();
    await openPage(
      tester,
      SessionPage(
        desk: sampleDesk('client', club: club),
        booking: sampleBooking('friday', day: 25, more: sampleMove),
      ),
    );
    expect(find.text(free), findsOneWidget);
    await tester.tapText('Cancel session');
    expect(find.text(free), findsOneWidget);
    await tester.tapText('Cancel session');
    expect(club.writes, ['POST /v1/bookings/friday/cancel']);
  });

  testWidgets('a late move does not promise a free cancel', (tester) async {
    await openPage(
      tester,
      SessionPage(
        desk: sampleDesk('client'),
        booking: sampleBooking('now', day: 23, hour: 18, more: sampleLateMove),
      ),
    );
    expect(find.textContaining('cancelling is free'), findsNothing);
    expect(find.text('Cancel session'), findsOneWidget);
  });

  testWidgets('"I am coming" on a reminder tells the trainer', (tester) async {
    final club = SampleClub(
      answers: {
        'POST /v1/bookings/friday/coming': bookingJson(
          'friday',
          day: 25,
          more: {'client_confirmed_at': '2026-12-23T02:00:00Z'},
        ),
      },
    );
    await openPage(
      tester,
      SessionPage(
        desk: sampleDesk('client', club: club),
        booking: friday,
        answer: ReminderAnswer.coming,
      ),
    );
    expect(club.writes, ['POST /v1/bookings/friday/coming']);
    expect(find.text('You are coming'), findsOneWidget);
  });

  testWidgets('a cover trainer reads the limits only after a yes', (
    tester,
  ) async {
    final cover = {
      'trainer': 'Sam Lee',
      'answered': bookingJson(
        'friday',
        day: 25,
        trainer: 'Sam Lee',
        more: {...sampleCover, 'cover_consent': false},
      ),
    };
    final club = SampleClub(
      answers: {'PUT /v1/bookings/friday/cover-consent': cover['answered']!},
    );
    await openPage(
      tester,
      SessionPage(
        desk: sampleDesk('client', club: club),
        booking: sampleBooking(
          'friday',
          day: 25,
          trainer: 'Sam Lee',
          more: sampleCover,
        ),
      ),
    );
    await tester.tapText('Continue');
    expect(find.text('Share with Sam Lee?'), findsOneWidget);
    expect(club.writes, isEmpty);
    await tester.tapText('Do not share');
    expect(club.bodyOf('PUT'), {'share': false});
    expect(find.text('Cannot read your goal and limits'), findsOneWidget);
  });

  testWidgets('a wrong entry is reported with a reason', (tester) async {
    final club = SampleClub();
    final balance = Balance.fromJson(balanceJson(6));
    await openPage(
      tester,
      ReportMistakePage(
        desk: sampleDesk('client', club: club),
        balance: balance,
        entry: balance.entries.first,
        trainerName: 'Alex',
      ),
    );
    await tester.tapText('Send to Alex');
    expect(club.writes, isEmpty);
    await tester.type('I did not train that day', 'I was ill');
    await tester.tapText('Send to Alex');
    expect(club.bodyOf('POST /v1/balance/entries/e3/report'), {
      'note': 'I was ill',
    });
    expect(find.textContaining('stays at 6'), findsOneWidget);
  });

  testWidgets('a solo day without a signal waits on the phone', (tester) async {
    final club = SampleClub(
      answers: {
        'GET /v1/solo-plans/solo/log': const AuthException('', status: 404),
        'PUT /v1/solo-plans/solo/log': const AuthException('offline'),
      },
    );
    final desk = sampleDesk('client', club: club);
    await openPage(tester, SoloDayPage(desk: desk, trainerName: 'Alex'));
    await tester.tapText('Start');
    await tester.tapText('Next exercise');
    await tester.tapText('Next exercise');
    await tester.tapText('Finish this day');
    expect(find.textContaining('Not sent yet'), findsOneWidget);
    expect(await desk.store.all('draft.solo.maya.'), hasLength(1));
  });

  testWidgets('history pages back and opens one session', (tester) async {
    final club = _TwoPages();
    await openPage(
      tester,
      tabPage(HistoryTab(desk: sampleDesk('client', club: club))),
    );
    expect(find.text('Mon 21 Dec'), findsOneWidget);
    await tester.tapText('Older sessions');
    expect(find.text('Mon 21 Dec'), findsOneWidget);
    expect(find.text('Sat 5 Dec'), findsOneWidget);
    expect(find.text('Older sessions'), findsNothing);
    await tester.tapText('Sat 5 Dec');
    expect(find.text('Hinge slower on the way down.'), findsOneWidget);
    expect(find.textContaining('You cannot edit this.'), findsOneWidget);
  });

  testWidgets('the app speaks Bahasa Indonesia', (tester) async {
    await openPage(
      tester,
      tabPage(ProfileTab(desk: sampleDesk('client'))),
      language: 'id',
    );
    expect(find.text('Bahasa'), findsOneWidget);
    expect(find.text('Keluar'), findsOneWidget);
    expect(find.text('Sign out'), findsNothing);
  });
}

class _TwoPages extends SampleClub {
  @override
  Future<Map<String, dynamic>> send(
    String method,
    String path, [
    Object? body,
  ]) async {
    if (!path.startsWith('/v1/history')) return super.send(method, path, body);
    final older = path.contains('before=');
    return {
      'bookings': [
        bookingJson(
          older ? 'old' : 'done',
          day: older ? 5 : 21,
          status: 'completed',
          more: {'has_log': true},
        ),
      ],
      'next_before': older ? '' : '2026-12-21T00:00:00Z',
    };
  }
}
