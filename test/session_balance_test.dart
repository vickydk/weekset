import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:weekset/core/theme/app_theme.dart';
import 'package:weekset/core/widgets/status_chip.dart';
import 'package:weekset/features/auth/auth_api.dart';
import 'package:weekset/features/auth/session_controller.dart';
import 'package:weekset/features/auth/token_store.dart';
import 'package:weekset/features/balance/domain/session_balance.dart';
import 'package:weekset/features/balance/presentation/balance_screen.dart';
import 'package:weekset/features/home/home_card.dart';
import 'package:weekset/features/schedule/availability_screen.dart';
import 'package:weekset/features/schedule/client_week.dart';
import 'package:weekset/features/schedule/session_policy.dart';
import 'package:weekset/features/schedule/session_rules_screen.dart';
import 'package:weekset/features/schedule/trainer_session_actions.dart';

/// Keeps one balance and one booking, and every change it was sent.
class _Server {
  int left = 0;
  final entries = <Map<String, Object?>>[];
  final sent = <String>[];
  String status = 'confirmed';
  String startsAt = '';

  Future<http.Response> handle(http.Request request) async {
    http.Response json(Object body, [int code = 200]) =>
        http.Response(jsonEncode(body), code);
    final path = request.url.path;
    if (request.method != 'GET') sent.add('${request.method} $path');
    if (path.endsWith('/balance/entries')) {
      final body = jsonDecode(request.body) as Map<String, dynamic>;
      left += body['delta'] as int;
      entries.insert(0, {...body, 'id': 'e${entries.length}', 'left': left});
      return json(_balance, 201);
    }
    if (path.endsWith('/report')) return http.Response('', 204);
    if (path.endsWith('/balance')) return json(_balance);
    if (path == '/v1/session-policy') {
      return json({
        'cancel_cutoff_hours': 12,
        'late_cancel_counts': true,
        'no_show_counts': true,
      });
    }
    if (path == '/v1/bookings') {
      return json({
        'bookings': [
          {
            'id': 'b1',
            'client_name': 'Maya',
            'status': status,
            'starts_at': startsAt,
            'counts_session': status == 'no_show',
          },
        ],
      });
    }
    if (path == '/v1/bookings/b1/no-show') {
      status = 'no_show';
      return json(<String, Object>{});
    }
    return json({'windows': <Object>[]});
  }

  Map<String, Object> get _balance => {
    'started': entries.isNotEmpty,
    'left': left,
    'valid_until': '',
    'entries': entries,
  };
}

SessionController _session(_Server server) => SessionController(
  api: AuthApi(baseUrl: 'http://api.test', client: MockClient(server.handle)),
  tokens: MemoryTokenStore(),
)..accessToken = 'access';

Future<void> _phone(WidgetTester tester, Widget home) async {
  tester.view.physicalSize = const Size(390, 1200);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(MaterialApp(theme: AppTheme.dark(), home: home));
  await tester.pumpAndSettle();
}

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

void main() {
  test('the balance reads in words', () {
    String label(int left) => SessionBalance(started: true, left: left).leftLabel;
    expect(label(6), '6 sessions left');
    expect(label(1), '1 session left');
    expect(label(0), '0 sessions left');
    expect(label(-1), '1 session owed');
    expect(label(-2), '2 sessions owed');
  });

  test('the rule reads in words', () {
    const strict = SessionPolicy(
      cutoffHours: 12,
      lateCancelCounts: true,
      noShowCounts: true,
    );
    expect(strict.summary, contains('at least 12 hours'));
    expect(strict.summary, contains('A later cancel counts.'));
    const open = SessionPolicy(
      cutoffHours: 0,
      lateCancelCounts: true,
      noShowCounts: false,
    );
    expect(
      open.summary,
      'You can cancel until the session starts. A no-show does not count.',
    );
  });

  test('a no-show waits for the start', () {
    List<SessionAction> actions(SessionStatus status, int hour, bool counts) =>
        actionsFor(
          status: status,
          startsAt: '2026-12-28T07:00:00Z',
          counts: counts,
          now: DateTime.utc(2026, 12, 28, hour),
        );
    expect(actions(SessionStatus.confirmed, 6, false), [SessionAction.cancel]);
    expect(actions(SessionStatus.confirmed, 7, false), [
      SessionAction.noShow,
      SessionAction.cancel,
    ]);
    expect(actions(SessionStatus.noShow, 8, true), [SessionAction.waive]);
    expect(actions(SessionStatus.noShow, 8, false), isEmpty);
    expect(actions(SessionStatus.completed, 8, true), isEmpty);
    expect(actions(SessionStatus.requested, 6, false), isEmpty);
  });

  testWidgets('a PT starts, adds, and corrects a balance', (tester) async {
    final server = _Server();
    await _phone(
      tester,
      BalanceScreen(
        session: _session(server),
        clientId: 'maya',
        clientName: 'Maya',
      ),
    );
    final number = find.byType(TextField).first;
    await _tap(tester, find.text('Start the balance'));
    await _tap(tester, find.text('Save'));
    expect(find.text('Enter a number from 0 to 200.'), findsOneWidget);
    await tester.enterText(number, '6');
    await _tap(tester, find.text('Save'));
    expect(find.text('6 sessions left'), findsOneWidget);

    await _tap(tester, find.text('Add sessions'));
    await tester.enterText(number, '4');
    await _tap(tester, find.text('Save'));
    expect(find.text('10 sessions left'), findsOneWidget);

    await _tap(tester, find.text('Correct a mistake'));
    await _tap(tester, find.text('Give back'));
    await _tap(tester, find.text('Take away').last);
    await tester.enterText(number, '1');
    await _tap(tester, find.text('Save'));
    expect(find.text('Say why. The client reads it.'), findsOneWidget);
    await tester.enterText(find.byType(TextField).last, 'Counted twice');
    await _tap(tester, find.text('Save'));
    expect(find.text('9 sessions left'), findsOneWidget);
    expect(find.text('-1'), findsOneWidget);
    expect(find.textContaining('Counted twice'), findsOneWidget);
    expect(server.entries.length, 3);
  });

  testWidgets('a client reads the balance and reports a line', (tester) async {
    final server = _Server()
      ..left = 5
      ..entries.add({'id': 'e0', 'delta': 5, 'reason': 'opening', 'left': 5});
    await _phone(tester, BalanceScreen(session: _session(server)));
    expect(find.text('5 sessions left'), findsOneWidget);
    expect(find.textContaining('at least 12 hours'), findsOneWidget);
    expect(find.text('Add sessions'), findsNothing);
    expect(find.text('Correct a mistake'), findsNothing);
    await _tap(tester, find.text('Starting balance'));
    await _tap(tester, find.text('Tell my PT'));
    expect(server.sent, ['POST /v1/balance/entries/e0/report']);
    expect(find.text('Your PT was told.'), findsOneWidget);
  });

  testWidgets('a PT marks a no-show from the week', (tester) async {
    final server = _Server()
      ..startsAt = '${DateTime.now().toUtc().toIso8601String().split('.').first}Z';
    await _phone(
      tester,
      Scaffold(body: AvailabilityScreen(session: _session(server))),
    );
    await _tap(tester, find.text('No-show'));
    expect(find.text('Maya did not come?'), findsOneWidget);
    expect(find.text('With your rules, this session counts.'), findsOneWidget);
    expect(server.sent, isEmpty);
    await _tap(tester, find.widgetWithText(FilledButton, 'No-show'));
    expect(server.sent, ['POST /v1/bookings/b1/no-show']);
    expect(find.text('Do not count it'), findsOneWidget);
  });

  testWidgets('a PT changes the rules', (tester) async {
    SessionPolicy? saved;
    await _phone(
      tester,
      SessionRulesScreen(
        onLoad: () async => const SessionPolicy(
          cutoffHours: 12,
          lateCancelCounts: true,
          noShowCounts: true,
        ),
        onSave: (policy) async => saved = policy,
      ),
    );
    await _tap(tester, find.text('Less than 12 hours before'));
    await _tap(tester, find.text('Less than 24 hours before').last);
    await _tap(tester, find.text('A no-show counts'));
    await _tap(tester, find.text('Save rules'));
    expect(saved!.cutoffHours, 24);
    expect(saved!.noShowCounts, isFalse);
    expect(saved!.lateCancelCounts, isTrue);
    expect(find.text('Saved.'), findsOneWidget);
  });

  testWidgets('a client sees when the PT cancelled', (tester) async {
    WeekBooking cancelled(String id, {required bool byTrainer}) => WeekBooking(
      id: id,
      time: '07:00',
      title: id,
      status: SessionStatus.cancelled,
      startsAt: '',
      endsAt: '',
      cancelledByTrainer: byTrainer,
    );
    await _phone(
      tester,
      Scaffold(
        body: ClientWeek(
          open: const [],
          bookings: [
            cancelled('by the PT', byTrainer: true),
            cancelled('by the client', byTrainer: false),
          ],
        ),
      ),
    );
    expect(find.text('Your PT cancelled this session.'), findsOneWidget);
    expect(find.text('by the PT'), findsOneWidget);
    expect(find.text('by the client'), findsNothing);
  });

  testWidgets('home shows the sessions left', (tester) async {
    var opened = false;
    await _phone(
      tester,
      Scaffold(
        body: HomeDashboard(
          card: HomeCard.emptyFor('client'),
          onPrimary: () {},
          balance: const SessionBalance(started: true, left: 2),
          onBalance: () => opened = true,
        ),
      ),
    );
    await _tap(tester, find.text('2 sessions left'));
    expect(opened, isTrue);
  });
}
