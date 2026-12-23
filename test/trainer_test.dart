import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:weekset/features/auth/auth_api.dart';
import 'package:weekset/features/balance/balance.dart';
import 'package:weekset/features/balance/trainer_balance.dart';
import 'package:weekset/features/client/domain/invite_text.dart';
import 'package:weekset/features/clients/add_client.dart';
import 'package:weekset/features/clients/clients_tab.dart';
import 'package:weekset/features/home/home.dart';
import 'package:weekset/features/schedule/cancel_page.dart';
import 'package:weekset/features/home/trainer_today.dart';
import 'package:weekset/features/schedule/domain/hours.dart';
import 'package:weekset/features/schedule/domain/log.dart';
import 'package:weekset/features/schedule/trainer/hours_tab.dart';
import 'package:weekset/features/schedule/trainer/requests.dart';
import 'package:weekset/features/schedule/trainer/trainer_session.dart';
import 'package:weekset/features/session_log/drafts.dart';
import 'package:weekset/features/session_log/presentation/session_log_page.dart';
import 'package:weekset/features/solo/assign_solo.dart';
import 'package:weekset/widgetbook/sample_club.dart';

import 'support/phone.dart';

void main() {
  final now = sampleBooking('now', day: 23);

  test('a clock is read as hours and minutes', () {
    expect(parseClock('7:00'), '07:00');
    expect(parseClock(' 19.30 '), '19:30');
    for (final wrong in ['', '7', '24:00', '07:60', 'seven']) {
      expect(parseClock(wrong), isNull, reason: wrong);
    }
  });

  test('a comma and a dot are the same load', () {
    expect(parseLoad('47,5'), '47.5');
    expect(parseLoad(' 47.5 '), '47.5');
    expect(parseLoad('0'), '0');
    for (final wrong in ['', 'abc', '-5', '1000', '47.555', '4 7']) {
      expect(parseLoad(wrong), isNull, reason: wrong);
    }
    expect(stepLoad('50', 2.5), '52.5');
    expect(stepLoad('0', -2.5), '0');
  });

  testWidgets('a fixed week is one decision', (tester) async {
    final club = SampleClub();
    await openPage(
      tester,
      FixedWeekRequestPage(
        desk: sampleDesk('trainer', club: club),
        request: HomeRequest(
          id: 'b1',
          seriesId: 'week',
          clientName: 'Maya Chen',
          kind: 'series',
          dates: [for (var i = 0; i < 8; i++) DateTime(2027, 1, 4 + 7 * i, 7)],
        ),
      ),
    );
    expect(find.textContaining('8 dates'), findsOneWidget);
    await tester.tapText('Confirm all');
    expect(club.writes, ['POST /v1/booking-series/week/confirm']);
  });

  testWidgets('requests for other days stay apart from today', (tester) async {
    final club = SampleClub(
      answers: {
        'GET /v1/home': {
          'sessions': [
            bookingJson('gone', day: 23, status: 'cancelled', client: 'Nia'),
          ],
          'requests': [
            {
              'id': 'b1',
              'client_name': 'Maya Chen',
              'dates': [
                {'starts_at': bookingJson('b1', day: 28)['starts_at']},
              ],
            },
          ],
        },
      },
    );
    await openPage(
      tester,
      tabPage(
        TrainerToday(
          desk: sampleDesk('trainer', club: club),
          onHours: () {},
        ),
      ),
    );
    expect(find.text('Nia'), findsNothing);
    expect(find.text('No one booked.'), findsOneWidget);
    final heading = tester.getTopLeft(find.text('Waiting for your answer')).dy;
    expect(tester.getTopLeft(find.text('Maya Chen')).dy, greaterThan(heading));
    expect(find.text('Mon 28 Dec'), findsOneWidget);
  });

  testWidgets('Hours lists a session between the open hours', (tester) async {
    final club = SampleClub(
      answers: {
        'GET /v1/bookings': {
          'bookings': [
            bookingJson('maya', day: 23, hour: 17),
            bookingJson(
              'gone',
              day: 23,
              hour: 16,
              status: 'cancelled',
              client: 'Nia',
            ),
          ],
        },
      },
    );
    await openPage(
      tester,
      tabPage(HoursTab(desk: sampleDesk('trainer', club: club))),
    );
    double top(String text) => tester.getTopLeft(find.text(text)).dy;
    expect(top('Maya Chen'), greaterThan(top('10:00')));
    expect(top('Maya Chen'), lessThan(top('18:00')));
    expect(find.text('Nia'), findsNothing);
  });

  testWidgets('a no-show can be waived', (tester) async {
    Map<String, Object?> missed(bool counts) => bookingJson(
      'now',
      day: 23,
      status: 'no_show',
      more: {'counts_session': counts},
    );
    final club = SampleClub(
      answers: {
        'POST /v1/bookings/now/no-show': missed(true),
        'POST /v1/bookings/now/waive': missed(false),
      },
    );
    await openPage(
      tester,
      TrainerSessionPage(
        desk: sampleDesk('trainer', club: club),
        booking: now,
      ),
    );
    expect(find.text('Did Maya train?'), findsOneWidget);
    await tester.tapText('Mark no-show');
    expect(find.textContaining('This used 1 session.'), findsOneWidget);
    await tester.tapText('Waive this session');
    expect(find.textContaining('This used no session.'), findsOneWidget);
    expect(find.text('Waive this session'), findsNothing);
  });

  testWidgets('a started session can be cancelled, and the rule is right', (
    tester,
  ) async {
    await openPage(
      tester,
      TrainerSessionPage(
        desk: sampleDesk(
          'trainer',
          club: SampleClub(
            answers: {
              'GET /v1/session-policy': {
                'cancel_cutoff_hours': 0,
                'late_cancel_counts': true,
                'no_show_counts': false,
              },
            },
          ),
        ),
        booking: now,
      ),
    );
    expect(find.textContaining('a no-show uses none'), findsOneWidget);
    expect(find.textContaining('Either choice'), findsNothing);
    await tester.tapText('Cancel session');
    expect(find.byType(CancelPage), findsOneWidget);
  });

  group('the session log', () {
    testWidgets('starts from the last session and saves in two taps', (
      tester,
    ) async {
      final club = SampleClub();
      final desk = sampleDesk('trainer', club: club);
      await openPage(tester, SessionLogPage(desk: desk, booking: now));
      expect(find.textContaining('Copied from the last'), findsOneWidget);
      expect(find.text('Balance goes from 6 to 5'), findsOneWidget);
      await tester.tapText('Finish session');
      final body = club.bodyOf('PUT /v1/bookings/now/log')! as Map;
      expect((body['exercises'] as List), hasLength(2));
      expect(body.containsKey('expected_updated_at'), isFalse);
      expect(await desk.store.all('draft.'), isEmpty);
      expect(find.text('page before'), findsOneWidget);
    });

    testWidgets('takes a load with a comma and keeps a draft at once', (
      tester,
    ) async {
      final desk = sampleDesk('trainer');
      await openPage(tester, SessionLogPage(desk: desk, booking: now));
      await tester.tapText('Back squat');
      await tester.tapOn(find.text('+2.5').first);
      expect(find.text('55 kg, 6 reps'), findsOneWidget);
      await tester.tapText('55 kg, 6 reps');
      final fields = find.byType(TextField);
      await tester.enterText(fields.first, 'heavy');
      await tester.tapText('Save set');
      expect(find.textContaining('Enter a load'), findsOneWidget);
      await tester.enterText(fields.first, '57,5');
      await tester.tapText('Save set');
      await tester.tapText('Save exercise');
      final draft = await LogDrafts(desk.store, 'alex').read('now');
      expect(draft!.log.exercises.first.sets.first.load, '57.5');
      expect(draft.waiting, isFalse);
    });

    testWidgets('waits on the phone without a signal and is sent later', (
      tester,
    ) async {
      final desk = sampleDesk(
        'trainer',
        club: SampleClub(
          answers: {
            'PUT /v1/bookings/now/log': const AuthException('no signal'),
          },
        ),
      );
      await openPage(tester, SessionLogPage(desk: desk, booking: now));
      await tester.tapText('Finish session');
      expect(find.text('Saved on this phone. Not sent yet.'), findsOneWidget);
      expect(find.text('Try again'), findsOneWidget);

      final online = SampleClub();
      expect(await LogDrafts(desk.store, 'alex').sendWaiting(online), 1);
      expect(online.writes, ['PUT /v1/bookings/now/log']);
      expect(await desk.store.all('draft.'), isEmpty);
    });

    testWidgets('asks which one is right after a change elsewhere', (
      tester,
    ) async {
      final club = _ChangedLog();
      await openPage(
        tester,
        SessionLogPage(
          desk: sampleDesk('trainer', club: club),
          booking: now,
        ),
      );
      await tester.tapText('Finish session');
      expect(find.text('Which log is right?'), findsOneWidget);
      await tester.tapText('Keep this phone');
      final body = club.bodyOf('PUT')! as Map;
      expect(body['expected_updated_at'], sampleLog['updated_at']);
      expect(find.text('page before'), findsOneWidget);
    });

    testWidgets('cannot replace a log that did not load', (tester) async {
      final club = SampleClub(
        answers: {
          'GET /v1/bookings/now/log-draft': const AuthException(
            'unexpected',
            status: 500,
          ),
        },
      );
      await openPage(
        tester,
        SessionLogPage(
          desk: sampleDesk('trainer', club: club),
          booking: now,
        ),
      );
      expect(find.text('Try again'), findsOneWidget);
      expect(find.text('Finish session'), findsNothing);
    });
  });

  testWidgets('one date closes and the weekly hours stay', (tester) async {
    final club = SampleClub();
    await openPage(
      tester,
      tabPage(HoursTab(desk: sampleDesk('trainer', club: club))),
    );
    expect(find.text('Closed this date'), findsOneWidget);
    await tester.tapText('18:00');
    expect(club.writes, isEmpty, reason: 'only the button closes an hour');
    await tester.tapText('Close');
    expect(club.writes, ['POST /v1/availability/exceptions']);
    await tester.tapText('Open again');
    expect(club.writes.last, 'DELETE /v1/availability/exceptions/c1');
  });

  testWidgets('weekly hours are split into sessions and cannot overlap', (
    tester,
  ) async {
    final club = SampleClub();
    await openPage(
      tester,
      SetHoursPage(
        desk: sampleDesk('trainer', club: club),
        template: splitHours(1, '09:00', '10:00'),
      ),
    );
    await tester.tapText('Monday');
    await tester.enterText(find.byType(TextField).at(0), '09:30');
    await tester.enterText(find.byType(TextField).at(1), '10:30');
    await tester.tapText('Add hours');
    expect(find.text('These hours overlap.'), findsOneWidget);
    await tester.enterText(find.byType(TextField).at(0), '7:00');
    await tester.enterText(find.byType(TextField).at(1), '9:00');
    await tester.tapText('Add hours');
    await tester.tapText('Done');
    await tester.tapText('Save and publish');
    final body = club.bodyOf('PUT /v1/availability/template')! as Map;
    expect([
      for (final row in body['windows'] as List) (row as Map)['local_start'],
    ], unorderedEquals(['09:00', '07:00', '08:00']));
  });

  testWidgets('sessions are added once, also when the date fails', (
    tester,
  ) async {
    final club = SampleClub(
      answers: {
        'PUT /v1/clients/maya/balance/valid-until': const AuthException(
          'no signal',
        ),
      },
    );
    await openPage(
      tester,
      AddSessionsPage(
        desk: sampleDesk('trainer', club: club),
        clientId: 'maya',
        clientName: 'Maya Chen',
        balance: Balance.fromJson(balanceJson(6)),
      ),
    );
    await tester.type('10', '10');
    expect(find.text('16 sessions left'), findsOneWidget);
    await tester.tapText('Remove the date');
    await tester.tapText('Add 10 sessions');
    await tester.tapText('Add 10 sessions');
    expect(
      club.writes.where((call) => call.endsWith('/entries')),
      hasLength(1),
    );
  });

  testWidgets('a correction needs a note', (tester) async {
    final club = SampleClub();
    await openPage(
      tester,
      CorrectBalancePage(
        desk: sampleDesk('trainer', club: club),
        clientId: 'maya',
        clientName: 'Maya Chen',
        balance: Balance.fromJson(balanceJson(6)),
      ),
    );
    await tester.tapText('Save correction');
    expect(find.text('Write a short note for the client.'), findsOneWidget);
    await tester.tapOn(find.byTooltip('Less'));
    await tester.enterText(find.byType(TextField), 'Counted twice');
    await tester.tapText('Save correction');
    expect(club.bodyOf('POST'), {
      'reason': 'correction',
      'delta': -1,
      'note': 'Counted twice',
    });
  });

  testWidgets('an invite is a message the client can paste', (tester) async {
    String? copied;
    final messenger = tester.binding.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
      if (call.method == 'Clipboard.setData') {
        copied = (call.arguments as Map<Object?, Object?>)['text'] as String?;
      }
      return null;
    });
    addTearDown(
      () => messenger.setMockMethodCallHandler(SystemChannels.platform, null),
    );
    String? shared;
    await openPage(
      tester,
      AddClientPage(
        desk: sampleDesk('trainer'),
        share: (text) async => shared = text,
      ),
    );
    await tester.tapText('Create invite');
    expect(find.text("Enter the client's name."), findsOneWidget);
    await tester.type('Nina Hart', 'Nina');
    await tester.tapText('Create invite');
    await tester.tapText('Copy the message');
    await tester.tapText('Share link');
    expect(copied, shared);
    expect(trainerInviteIn(shared!), '0123456789abcdef0123456789abcdef');
  });

  testWidgets('a trainer at a center cannot invite', (tester) async {
    await openPage(
      tester,
      tabPage(
        ClientsTab(
          desk: sampleDesk(
            'trainer',
            club: SampleClub(
              answers: {
                'GET /v1/client-invites': const AuthException('', status: 404),
              },
            ),
          ),
        ),
      ),
    );
    expect(find.text('Maya Chen'), findsOneWidget);
    expect(find.text('Nothing planned'), findsOneWidget);
    expect(find.text('Add client'), findsNothing);
  });

  testWidgets('a move that was asked late says so to the trainer', (
    tester,
  ) async {
    const late =
        'Asked after your cancel limit. Moving it does not use a session.';
    final desk = sampleDesk('trainer');
    await openPage(
      tester,
      TrainerSessionPage(
        desk: desk,
        booking: sampleBooking('now', day: 23, hour: 18, more: sampleLateMove),
      ),
    );
    expect(find.text(late), findsOneWidget);
    expect(find.text('Confirm move'), findsOneWidget);
    await openPage(
      tester,
      TrainerSessionPage(
        desk: desk,
        booking: sampleBooking('friday', day: 25, more: sampleMove),
      ),
    );
    expect(find.text(late), findsNothing);
  });

  testWidgets('a logged solo day changes only after a yes', (tester) async {
    final club = SampleClub(
      answers: {'GET /v1/solo-plans': soloJson(logged: true)},
    );
    await openPage(
      tester,
      AssignSoloPage(
        desk: sampleDesk('trainer', club: club),
        clientId: 'maya',
        clientName: 'Maya Chen',
      ),
    );
    expect(find.text('3 sets, 40 sec, 45 sec rest'), findsOneWidget);
    await tester.tapText('Save the plan');
    expect(find.text('Maya already logged it'), findsOneWidget);
    await tester.tapText('Keep it');
    expect(club.writes, isEmpty);
    await tester.tapText('Save the plan');
    await tester.tapText('Change the plan');
    final body = club.bodyOf('POST /v1/solo-plans')! as Map;
    expect(body['replace_logged'], isTrue);
    expect(body['plan_date'], '2026-12-24');
  });
}

/// The first save meets a newer log. The second one names its version.
class _ChangedLog extends SampleClub {
  @override
  Future<Map<String, dynamic>> send(
    String method,
    String path, [
    Object? body,
  ]) async {
    final answer = await super.send(method, path, body);
    if (method == 'PUT' && (body! as Map)['expected_updated_at'] == null) {
      throw const AuthException('changed', status: 409, code: 'log_exists');
    }
    return answer;
  }
}
